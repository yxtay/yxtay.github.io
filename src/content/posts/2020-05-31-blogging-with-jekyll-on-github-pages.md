---
author: YuXuan Tay
pubDatetime: 2020-05-31T00:00:00.000Z
draft: false
title: "Blogging with Jekyll on GitHub Pages"
tags: ["jekyll", "github-pages"]
description: "What I did to create a static blog with Jekyll on GitHub Pages."
---

Finally, managed to create a blog with [Jekyll][jekyll] on [Github pages][gh-pages].
Have been thinking of writing a blog for a while,
but had put it off as I imagined the effort required
to create and maintain it will be beyond me.
However, this circuit breaker has given me some time and opportunity
to finally figure this out and get to work.

## [About me](/about/)

My name is YuXuan Tay, I am a data scientist from Singapore.
The primary purpose of this blog will be as an outlet for me
to share my technical learnings and thoughts.
Given my background, the content will likely to be on
data science applications with Python.

## What it took

Part of the reason it had taken me so long to set up this blog
was due to setting up and understanding [Jekyll][jekyll] on [Github pages][gh-pages].
Jekyll is written in Ruby which was intimidating
as I imagined I would have to familiarise myself with another
programming language and its ecosystem.
Turned out, it did take a bit of effort, but was not as scary as I imagined.

Other reasons were that I have a few specific feature requirements
on setting up a blog as follows.

- **Free**: free forever, assuming manageable viewership
- **Little fuss**: as few components as required for blog preview, deployment and hosting
- **Ownership**: content wholly owned and controlled by myself
- **Search**: article search feature
- **Comments**: readers are able to leave comments on articles
- **Analytics**: Google Analytics for tracking

The first 3 points are clearly fulfilled by [Github pages][gh-pages].
They are part of the reasons why I did not consider using [Medium][medium] or [Wordpress][wordpress].
However, [Jekyll][jekyll] can get a bit complicated if I want to make specific customisations.
Fortunately, there are many [Jekyll themes][jekyll-themes] available
with good layout and features,
hence I do not really have to get my hands dirty with HTML, CSS and JavaScript,
as long as my needs are common.

The last 3 points are fulfilled by the Jekyll theme I am using:
[Minimal Mistakes][minimal-mistakees] by [Michael Rose][michael-rose].
It is quite a rich theme including features such as responsive layout, feed and sitemap.
A few additional features that I really liked are search engine optimisation
and social sharing.

Other than configuring those features, I have also taken the effort to create
proper [about me](/about/) and [404](/404.html) pages.
Please take a look!

## What is next

Given the amount of effort I have spent figuring out Jekyll on GitHub Pages,
I thought it will be a good idea to share my understanding over a couple of posts.
Rather ironic given my original purpose of sharing on data science applications.
However, I am not going to let those content go to waste.

Thank you for reading!

Update: below are my completed posts on Jekyll and GitHub Pages.

- [Understanding Jekyll and GitHub Pages][jekyll-gh-pages]
- [Setting Jekyll Themes on GitHub Pages][jekyll-theme]

[jekyll]: https://jekyllrb.com
[gh-pages]: https://pages.github.com
[medium]: https://medium.com
[wordpress]: https://wordpress.org
[jekyll-themes]: https://jekyllthemes.io
[minimal-mistakees]: https://mmistakes.github.io/minimal-mistakes
[michael-rose]: https://mademistakes.com
[jekyll-gh-pages]: /blog/understanding-jekyll-and-github-pages/
[jekyll-theme]: /blog/setting-jekyll-themes-on-github-pages/
