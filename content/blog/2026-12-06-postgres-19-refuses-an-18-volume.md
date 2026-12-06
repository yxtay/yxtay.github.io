---
title: "The Postgres 19 image refuses to start on an 18 volume, and pinning PGDATA hides why"
date: 2026-12-06
tags: ["postgresql", "docker", "upgrade", "devops"]
description: "The official image's version-specific PGDATA turns a tag bump into a deliberate crash loop; overriding PGDATA to a stable path skips the readable error and gets you a version-mismatch FATAL instead."
---

Bumping `postgres:18-alpine` to `postgres:19-alpine` against the same volume does not start, and it does not corrupt anything either: the entrypoint finds the 18 cluster, prints which directory it found, and exits 1. That error is the design working. The usual fix — pin `PGDATA` to a stable path — removes the error and replaces it with a later, worse one, because the guard is gated on `PGDATA` being exactly the image default. The shape that keeps both the guard and a fast upgrade is one mount at `/var/lib/postgresql` and no `PGDATA` at all.

## The problem as it actually presents

The container exits 1 on start, logs `there appears to be PostgreSQL data in: /var/lib/postgresql/18/docker`, and the volume still holds the 18 cluster intact. The tempting reading is that the image broke the volume; the tempting fix is to point `PGDATA` somewhere the image will stop complaining about.

## What is really happening

Since 18, `PGDATA` is major-version specific and `VOLUME` moved up one level to `/var/lib/postgresql`. The `OLD_DATABASES` scan that produces the readable error runs only when `$PGDATA` equals `/var/lib/postgresql/$PG_MAJOR/docker`, so any `PGDATA` override skips it. A mount boundary inside `/var/lib/postgresql` is also a filesystem boundary, which is what makes `pg_upgrade --link` fail across it — the reason the parent-level mount exists.

## How to tell it apart

Three distinct outcomes — guard message, initdb on a fresh empty directory, `database files are incompatible with server` — map to three different mistakes, and only the first is the intended one.

## What to do

One mount at `/var/lib/postgresql`, no `PGDATA`, and a three-step upgrade through `tianon/postgres-upgrade:18-to-19`. The alternative is to purge and re-initdb, which is one-way and only safe when the app owns schema creation.

## Where this does not hold

Tags move and digests do not; 17 and below invert the mount advice; the unused-mount warning depends on how the runtime exposes the mount; nothing here is tested on Kubernetes or Swarm.

## Sources

- [docker-library/postgres `19/alpine3.24/docker-entrypoint.sh` at a451329](https://github.com/docker-library/postgres/blob/a4513295fc441ad260cf8b605f059ffe4fd4dd6c/19/alpine3.24/docker-entrypoint.sh#L246-L263) — the `PGDATA` equality gate on the `OLD_DATABASES` scan, the unused-mount probe, and the `exit 1`.
- [docker-library/postgres `19/alpine3.24/Dockerfile` at d01214e](https://github.com/docker-library/postgres/blob/d01214e73b32f5c9795c54fc70ee169fbb9ea03d/19/alpine3.24/Dockerfile#L205-L208) — `ENV PGDATA /var/lib/postgresql/19/docker`, `VOLUME /var/lib/postgresql`.
- [docker-library/postgres `17/alpine3.25/Dockerfile` at d01214e](https://github.com/docker-library/postgres/blob/d01214e73b32f5c9795c54fc70ee169fbb9ea03d/17/alpine3.25/Dockerfile#L196-L199) — the old `PGDATA /var/lib/postgresql/data` and `VOLUME /var/lib/postgresql/data`, for contrast.
- [docker-library/docs `postgres/README.md` at dbbd9bb](https://github.com/docker-library/docs/blob/dbbd9bb8f0477afe0776c85cf0d270c10d1b39c1/postgres/README.md#L214) — the `PGDATA` "Important Change" note.
- [docker-library/postgres#1259](https://github.com/docker-library/postgres/pull/1259) — rationale for the path change and the parent-level `VOLUME`.
- [PostgreSQL 19.0 release notes, E.1.2 Migration to Version 19](https://www.postgresql.org/docs/release/19.0/) — `standard_conforming_strings` forced on, `io_workers` removed, `max_locks_per_transaction` 64 → 128, `btree_gist` inet/cidr opclasses rejected by `pg_upgrade`.
- [PostgreSQL 19 `pg_upgrade` docs](https://www.postgresql.org/docs/19/pgupgrade.html) — `--link` uses hard links; cross-device failure mode.
- [tianon/postgres-upgrade tags](https://hub.docker.com/r/tianon/postgres-upgrade/tags) — `18-to-19` exists.
