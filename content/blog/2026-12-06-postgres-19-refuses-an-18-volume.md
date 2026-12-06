---
title: "The Postgres 19 image refuses to start on an 18 volume, and pinning PGDATA hides why"
date: 2026-12-06
tags: ["postgresql", "docker", "upgrade", "devops"]
description: "The official image's version-specific PGDATA turns a tag bump into a deliberate crash loop; overriding PGDATA to a stable path skips the readable error and gets you a version-mismatch FATAL instead."
---

Bumping `postgres:18-alpine` to `postgres:19-alpine` against the same volume does not start. It also does not corrupt anything: the entrypoint finds the 18 cluster, prints which directory it found, and exits 1. That error is the design working.

The usual fix — pin `PGDATA` to a stable path so the image stops looking — is worse than the problem. The `OLD_DATABASES` scan that produces the readable error is gated on `PGDATA` being *exactly* the image default, so an override does not silence a check, it deletes one. What you get instead is either a fresh empty cluster beside your orphaned data, or a `database files are incompatible with server` FATAL further down, with no mention of what to do about it.

The shape that keeps the guard and a fast upgrade is one mount at `/var/lib/postgresql`, and no `PGDATA` at all.

All measurements below were run 2026-12-06 on Docker 29.9.2 with `postgres:18-alpine` (18.7) and `postgres:19-alpine` (19.0).

## The problem as it actually presents

A compose file that has worked for a year, one line changed:

```yaml
services:
  db:
    image: postgres:19-alpine   # was postgres:18-alpine
    environment:
      POSTGRES_PASSWORD: example
    volumes:
      - pgdata:/var/lib/postgresql
```

The container restarts forever, and the log ends with:

```
Error: in 18+, these Docker images are configured to store database data in a
       format which is compatible with "pg_ctlcluster" (specifically, using
       major-version-specific directory names).  ...

       Counter to that, there appears to be PostgreSQL data in:
         /var/lib/postgresql/18/docker
```

Two readings are tempting and both are wrong. The first is that the image damaged or refused the volume — it did neither; `18/docker` is intact and still readable by an 18 image. The second is that the guard is an obstacle to be configured around, which is where `PGDATA` enters and where the actual damage happens.

## What is really happening

### The layout changed in 18, and the volume moved up a level

The 19 Dockerfile is explicit:

```dockerfile
# NOTE: in 18+, PGDATA has changed to match the pg_ctlcluster standard directory structure, and the VOLUME has moved from /var/lib/postgresql/data to /var/lib/postgresql
ENV PGDATA /var/lib/postgresql/19/docker
VOLUME /var/lib/postgresql
```

[(`19/alpine3.24/Dockerfile` L205–208, commit d01214e)](https://github.com/docker-library/postgres/blob/d01214e73b32f5c9795c54fc70ee169fbb9ea03d/19/alpine3.24/Dockerfile#L205-L208). For contrast, 17 still declares `ENV PGDATA /var/lib/postgresql/data` and `VOLUME /var/lib/postgresql/data` [(`17/alpine3.25/Dockerfile` L196–199)](https://github.com/docker-library/postgres/blob/d01214e73b32f5c9795c54fc70ee169fbb9ea03d/17/alpine3.25/Dockerfile#L196-L199).

The reason for both halves is in [#1259](https://github.com/docker-library/postgres/pull/1259), which made the change for 18: the version-specific directory matches what `pg_ctlcluster`/`postgresql-common` already do, and a single `VOLUME` at the parent makes the upgrade constraint obvious rather than hidden. The container-level consequence is what this post is about: **the same volume now contains a different path per major version**, so `18/docker` and `19/docker` can coexist inside one mount, which is the precondition for upgrading in place.

### The guard is one `if`, and it compares a string

`docker_setup_env` decides whether a database exists, and only then decides whether to look for foreign ones:

```bash
	if [ -s "$PGDATA/PG_VERSION" ]; then
		DATABASE_ALREADY_EXISTS='true'
	elif [ "$PGDATA" = "/var/lib/postgresql/$PG_MAJOR/docker" ]; then
		# https://github.com/docker-library/postgres/pull/1259
		for d in /var/lib/postgresql /var/lib/postgresql/data /var/lib/postgresql/*/docker; do
			if [ -s "$d/PG_VERSION" ]; then
				OLD_DATABASES+=( "$d" )
			fi
		done
```

[(`docker-entrypoint.sh` L246–254, commit a451329)](https://github.com/docker-library/postgres/blob/a4513295fc441ad260cf8b605f059ffe4fd4dd6c/19/alpine3.24/docker-entrypoint.sh#L246-L254)

The `elif` is the whole mechanism. The scan of `/var/lib/postgresql`, `/var/lib/postgresql/data` and `/var/lib/postgresql/*/docker` — which is exactly broad enough to catch a 17 volume, an 18 volume, or a pre-18 layout — runs **only when `$PGDATA` equals `/var/lib/postgresql/$PG_MAJOR/docker`**. Set `PGDATA` to any other string, and the `elif` is false, `OLD_DATABASES` stays empty, and the container proceeds to initialise as if the volume were brand new.

A related branch sits just below, adding a path that has no `PG_VERSION` but is a mount anyway:

```bash
		if [ "${#OLD_DATABASES[@]}" -eq 0 ] && [ "$PG_MAJOR" -ge 18 ] && {
			mountpoint -q /var/lib/postgresql/data \
			|| awk '$5 == "/var/lib/postgresql/data" { found = 1 } END { exit !found }' /proc/self/mountinfo
		}; then
			OLD_DATABASES+=( '/var/lib/postgresql/data (unused mount/volume)' )
```

[L255–262](https://github.com/docker-library/postgres/blob/a4513295fc441ad260cf8b605f059ffe4fd4dd6c/19/alpine3.24/docker-entrypoint.sh#L255-L262). This is what catches the *other* mistake — a stale volume still mounted at the pre-18 path — and the comment above it explains why it needs two probes: BusyBox's `mountpoint` compares device and inode only, so it misses bind mounts, and `/proc/self/mountinfo` is the fallback.

Non-empty `OLD_DATABASES` then prints the error quoted at the top and `exit 1` [L140–166](https://github.com/docker-library/postgres/blob/a4513295fc441ad260cf8b605f059ffe4fd4dd6c/19/alpine3.24/docker-entrypoint.sh#L140-L166).

Worth being precise about what "pinning `PGDATA`" means, because the three cases behave differently:

- Pinning to the *current* version's default — `PGDATA=/var/lib/postgresql/19/docker` on the 19 image — is a no-op. It equals the default string, so the guard still runs. Measured: the same error, pointing at `18/docker`.
- Pinning to the *old* version's path — `PGDATA=/var/lib/postgresql/18/docker` — makes the cluster "exist", so `DATABASE_ALREADY_EXISTS` is true, the guard is never reached, and the server starts against a foreign data directory. Measured: `FATAL: database files are incompatible with server`, `initialized by PostgreSQL version 18 ... not compatible with this version 19.0`, exit 1.
- Pinning to a neutral path — `/var/lib/postgresql/data`, or anything of your own — means no cluster exists at that path, so the entrypoint initialises one and never looks around. Measured: a clean start on an empty database, with the old cluster still sitting beside it.

Only the first is harmless, and only because it is not really an override. The other two trade a message that names the problem for a failure that does not.

### Why the guard does not just run the upgrade

Because `pg_upgrade` needs both binaries and, ideally, `--link`. The 19 `pg_upgrade` docs define `-k` as "use hard links instead of copying files to the new cluster", and hard links cannot cross a filesystem. In a container a mount is a filesystem boundary, so if the old and new clusters sit under separate mounts, `--link` must degrade to a copy — or fail. Measured, with `PGDATAOLD` and `PGDATANEW` on two different volumes:

```
could not create hard link between old and new data directories: Invalid cross-device link
In link mode the old and new data directories must be on the same file system.
Failure, exiting
```

That is the whole argument for `VOLUME /var/lib/postgresql`: one mount, both clusters inside it, `--link` stays available. The guard exists so that you cannot skip to the last step without noticing you skipped the middle one.

## How to tell it apart

Four outcomes, and only the first is the system working as intended.

| Observation on start | What it means |
|---|---|
| Exit 1, `there appears to be PostgreSQL data in: /var/lib/postgresql/18/docker` | Correct configuration, image tag ahead of the data. Run the upgrade. |
| `Database directory appears to contain a database; Skipping initialization`, then `FATAL: database files are incompatible with server` | `PGDATA` overridden to point at the old cluster. The guard was skipped, and the server is now the backstop. |
| `initdb` output, then `database system is ready to accept connections`, no error | `PGDATA` overridden to a path with no cluster. **A new empty cluster was created**; the old data is still on disk, next to it, unused. This is the failure that looks like success. |
| Exit 1, `there appears to be PostgreSQL data in: /var/lib/postgresql/data (unused mount/volume)` | An empty volume still mounted at the pre-18 path. The old path is a mount, not data. |

The third row is the one to fear, because nothing fails. Measured on an 18 volume with a table in it, `-e PGDATA=/var/lib/postgresql/data` let the 19 image initialise cleanly and reach `ready to accept connections` — the volume afterwards held `18/` (version 18) and `data/` (version 19), and the original table was not in the new cluster. A monitoring check that only asks "is the database up" is green while the application is talking to an empty database.

The same shape appears with a custom path: `-e PGDATA=/var/lib/postgresql/pgdata` on an 18 volume also skipped the guard and initialised fresh, with the 18 cluster untouched at `18/docker`.

## What to do

### The upgrade, with no `PGDATA` and no layout change

Given the volume already holds `18/docker`, the tag bump is two steps, not a migration:

```sh
# 1. stop the 18 container — the upgrade needs the old cluster quiescent
docker stop <container>

# 2. upgrade in place; both clusters live inside the one volume
docker run --rm -e PGUSER=postgres \
  -v pgdata:/var/lib/postgresql \
  tianon/postgres-upgrade:18-to-19
```

Then change the tag to `postgres:19-alpine` and start. Run as shown above against an 18 volume holding a 1,000-row table, the upgrade image printed `Upgrade Complete` and exited 0; the 19 image then served the same volume, 19.0, table intact. The upgrade image's own environment sets `PGDATAOLD=/var/lib/postgresql/18/docker` and `PGDATANEW=/var/lib/postgresql/19/docker`, so with the parent mount there is nothing version-specific to pass by hand, and the `18-to-19` tag exists among the 77 in [tianon/postgres-upgrade](https://hub.docker.com/r/tianon/postgres-upgrade/tags).

Two things from the same run worth knowing before it is a surprise:

- It leaves `18/` and `19/` side by side in the volume, plus a `delete_old_cluster.sh`. Until that script runs, the old cluster is still there and rolling back is a tag change back to 18. After it runs, it is not.
- The first 19 connection printed `WARNING: database "postgres" has no actual collation version, but a version was recorded`. I did not chase it and the table was readable; treat it as a thing to look at, not a thing I verified away.

If you would rather not run a third-party image, `pg_upgrade` is on the `PATH` in the official images — but the 19 one refuses to run without the old cluster's binaries (`-b` / `PGBINOLD`), which is why the upgrade image carries both 18 and 19 under `/usr/lib/postgresql/`. The single-mount rule is what keeps `--link` available either way. I did not run the hand-driven path.

### The other path: purge and re-initdb

The alternative is to accept the crash loop as a stop sign, delete the volume, and let 19 initialise empty. Two consequences, and both are load-bearing:

1. **It is one-way.** There is no `18/` to roll back to once the volume is gone.
2. **It is only safe when the application owns schema creation.** That is not something the image, the volume or the docs can tell you: it lives in the app's bootstrap — migrations, an `initdb.d` script, an ORM that runs `create table` on boot. Check that code before you delete, because the failure mode otherwise is an application that starts cleanly against an empty database and quietly inserts into it.

### Grep for these before the bump

19's own compatibility changes bite a self-hosted container in ways the path change does not, from [the 19.0 release notes, E.1.2](https://www.postgresql.org/docs/release/19.0/#RELEASE-19-MIGRATION):

- `standard_conforming_strings` is forced on. Dumps made by a pre-19 `pg_dump` *with it set to `off`* will not load into 19; re-dump with the 19 client, or with the setting on.
- The `btree_gist` opclasses for `inet` and `cidr` are broken — they can exclude rows that should be returned — and `pg_upgrade` refuses a cluster that indexes with them. The release note is careful here: the default opclass for those types moved to GiST, the opclasses were not removed.
- `io_workers` is removed as a server variable, replaced by four new ones, so a `postgresql.conf` carrying it will not start.
- `max_locks_per_transaction` default goes 64 → 128 because lock allocation changed; a config that *pinned* 64 now holds half the capacity it used to.

The first is a dump problem, not an `pg_upgrade` problem; the second blocks the upgrade outright. Both are cheap to check and expensive to discover mid-cutover.

## Where this does not hold

- **Tags move, digests do not.** Everything here was measured against `postgres:19-alpine` as pulled 2026-12-06 (19.0, 18.7 for 18). The entrypoint I read is the one from commit a451329; a later commit can change the gate.
- **17 and below invert the advice.** The single mount at `/var/lib/postgresql` is correct for 18+ and silently wrong for 17: the README's "Important Note" says mounts at the parent will not persist data because the image declares a volume at `/var/lib/postgresql/data` and the runtime creates an anonymous volume there [([postgres README, L220](https://github.com/docker-library/docs/blob/dbbd9bb8f0477afe0776c85cf0d270c10d1b39c1/postgres/README.md#L220))]. Measured: a 17 container with a named volume at the parent ended up with **two** mounts — the named one at `/var/lib/postgresql` and an anonymous one at `/var/lib/postgresql/data` — with the named volume's `data/` empty and the data elsewhere. If you are still on 17 and copy this compose file, you lose the data on recreation, exactly as the README warns.
- **The unused-mount warning is environment-dependent.** It fires via `mountpoint` or a `/proc/self/mountinfo` scan; a runtime that hides mountinfo from the container, or presents the mount differently, may not trip it. I saw it fire for both a named volume and a bind mount on Docker 29.9.2, and tested nothing else.
- **Docker only.** Not tried on Kubernetes, Swarm, rootless Docker or a CSI-backed volume; "filesystem boundary" is a claim about mount topology, and those environments define it for you.
- **Only `-alpine` was run.** The entrypoint file is byte-identical in `19/trixie` and `19/alpine3.24` (same SHA-256), so the guard logic is the same code, but the runs above are Alpine.
- **No claim about anyone's data being disposable.** Which of the two paths is right depends on whether the app owns schema creation, and that is a property of the app, not of Postgres.
- **Not a `pg_upgrade` internals piece.** Why `--link` is fast, what it does to the old cluster's files, and when `--clone` (reflink) is available are all upstream's to explain.

## Sources

- [`19/alpine3.24/Dockerfile` at d01214e, L205–208](https://github.com/docker-library/postgres/blob/d01214e73b32f5c9795c54fc70ee169fbb9ea03d/19/alpine3.24/Dockerfile#L205-L208) — `ENV PGDATA /var/lib/postgresql/19/docker`, `VOLUME /var/lib/postgresql`, and the note that both changed in 18+.
- [`17/alpine3.25/Dockerfile` at d01214e, L196–199](https://github.com/docker-library/postgres/blob/d01214e73b32f5c9795c54fc70ee169fbb9ea03d/17/alpine3.25/Dockerfile#L196-L199) — the pre-18 `PGDATA` and `VOLUME` at `/var/lib/postgresql/data`.
- [`19/alpine3.24/docker-entrypoint.sh` at a451329](https://github.com/docker-library/postgres/blob/a4513295fc441ad260cf8b605f059ffe4fd4dd6c/19/alpine3.24/docker-entrypoint.sh#L246-L254) — L246–254 the `PGDATA` equality gate and the three-directory scan; [L255–262](https://github.com/docker-library/postgres/blob/a4513295fc441ad260cf8b605f059ffe4fd4dd6c/19/alpine3.24/docker-entrypoint.sh#L255-L262) the unused-mount probe and its `mountpoint`-vs-`mountinfo` comment; [L140–166](https://github.com/docker-library/postgres/blob/a4513295fc441ad260cf8b605f059ffe4fd4dd6c/19/alpine3.24/docker-entrypoint.sh#L140-L166) the error text and `exit 1`.
- [docker-library/postgres#1259](https://github.com/docker-library/postgres/pull/1259) — why `PGDATA` became version-specific and `VOLUME` moved to the parent, merged 2025-06-06.
- [docker-library/docs `postgres/README.md` at dbbd9bb](https://github.com/docker-library/docs/blob/dbbd9bb8f0477afe0776c85cf0d270c10d1b39c1/postgres/README.md#L214) — the `PGDATA` "Important Change" (L214–218) and the 17-and-below "Important Note" about mounts at the parent not persisting (L220).
- [PostgreSQL 19 `pg_upgrade` docs](https://www.postgresql.org/docs/19/pgupgrade.html) — `-k/--link` "use hard links instead of copying files to the new cluster"; `--clone`/reflink support.
- [PostgreSQL 19.0 release notes](https://www.postgresql.org/docs/release/19.0/) — E.1.2 for `standard_conforming_strings`, `btree_gist` inet/cidr and the GiST default; E.1.3 for `io_workers` removal and `max_locks_per_transaction` 64 → 128. Released 2026-11-19.
- [tianon/postgres-upgrade tags](https://hub.docker.com/r/tianon/postgres-upgrade/tags) — `18-to-19` present, 77 tags total.
