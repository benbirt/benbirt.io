# benbirt.io

The source of [benbirt.io](https://benbirt.io): a one-page static site, built
by [Zola](https://www.getzola.org/) under Bazel and served by GitHub Pages.

## Editing

The copy is Markdown, in [`site/content/_index.md`](site/content/_index.md).
The HTML around it is in [`site/templates/`](site/templates/)
and its styling is [`site/static/style.css`](site/static/style.css).

Under each project heading, the list is its line of links: each item is one
link, and the items are laid out on a single line.

## Writing a post

A post is a Markdown file in [`site/content/blog/`](site/content/blog/);
its file name is its address, so `on-witnesses.md` is published at
`/blog/on-witnesses/`. It starts with:

```toml
+++
title = "On witnesses"
date = 2026-11-20
description = "One sentence, shown in lists of posts, the feed and link previews."
draft = true
+++
```

- **Drafts**: a post with `draft = true` is left out of the site. `bazel run
//site:public -- --drafts` previews it; delete the line to publish.
- **Where posts appear**: on `/blog/`, in the Atom feed at `/atom.xml`, and
  on the front page, where its Markdown has the comment `<!-- blog -->`
  (the five newest). The front page shows no "Blog" heading until there is
  a post.
- **Markdown**: fenced code blocks are highlighted when they name their
  language, and footnotes and tables work. Posts are plain Markdown, with no
  template syntax, so braces need no escaping.
- **Images**: put the file beside the post, in a directory of the post's own:
  `blog/on-witnesses/index.md` with `diagram.png`, referred to as
  `![A diagram](diagram.png)`.

## Building

```sh
bazel build //site:public   # the site, in bazel-bin/site/public
bazel run //site:public     # a live preview of the source tree
```

Both need only Bazel (or Bazelisk), on Linux x86_64 or macOS arm64: Bazel
downloads the pinned Zola release. A weekly workflow
([`update-zola.yml`](.github/workflows/update-zola.yml)) opens a pull request
when Zola has a new release.

## Formatting

```sh
bazel run //tools:format    # formats every file
bazel run //tools:lint      # lints the Bazel files with buildifier
```

CI runs `bazel run //tools:format.check` and `bazel run //tools:lint`. The
formatters and their settings come from
[benbirt/bazel-style](https://github.com/benbirt/bazel-style), a dev
dependency.

## Deploying

Every push to `main` builds the site and deploys it to GitHub Pages
([`ci.yml`](.github/workflows/ci.yml), which calls
[github-infra](https://github.com/benbirt/github-infra)'s `bazel-ci` action).

## Analytics

Every page loads [`site/static/analytics.js`](site/static/analytics.js), which
sends one `$pageview` event per load to [PostHog](https://posthog.com/) in its
EU cloud (`eu.i.posthog.com`). Everything automatic in PostHog's SDK is turned
off. It uses cookieless mode, storing nothing in the browser. PostHog's servers
count daily visitors from a hash of IP address and user agent with a salt
discarded each day. Person profiles are off. Events go to a project shared with
`eavesbard.com` and `tlog.benbirt.io`, told apart by host. The project token in
`analytics.js` is public and can only send events. The site's PostHog dashboard
is managed in [`infra/`](#infrastructure).

A visit is not counted when the host is not `benbirt.io`, the browser is
automated (`navigator.webdriver`), Do Not Track is `"1"`, or Global Privacy
Control is on. In those cases PostHog's SDK is not fetched.

`posthog-js` is an npm dependency in [`package.json`](package.json) and
[`pnpm-lock.yaml`](pnpm-lock.yaml), fetched by Bazel through `aspect_rules_js`.
Install scripts are disabled in [`pnpm-workspace.yaml`](pnpm-workspace.yaml).
[`site/BUILD.bazel`](site/BUILD.bazel) copies `dist/module.no-external.js` to
`/posthog.js` with its licence at `/posthog-LICENSE.txt`. That file is about
440 kB. It is the one file in the package that needs no others and loads
nothing from PostHog's servers. The site needs no Node at run time and has no
other JavaScript build step. `bazel run //site:public` serves the source tree
without `/posthog.js`, which does not matter because previews are never
counted.

Dependabot ([`dependabot.yml`](.github/dependabot.yml)) opens weekly pull
requests for `posthog-js`, which merge themselves once CI passes
([`dependabot-auto-merge.yml`](https://github.com/benbirt/github-infra) in
benbirt/github-infra). To change the version by hand, use the `pnpm` command in [`MODULE.bazel`](MODULE.bazel).

## Infrastructure

The domain's DNS records and email routing (`ben@benbirt.io`) are OpenTofu
configuration in [`infra/`](infra/), run through
[rules_tofu](https://github.com/benbirt/rules_tofu). The same configuration and
state also manage the site's PostHog dashboard (`benbirt.io visits`) and the
Cloudflare R2 buckets that hold OpenTofu state:

```sh
bazel build //infra          # validates the configuration; needs no credentials
infra/run.sh plan            # plans from termina, with credentials from KDE Wallet
infra/run.sh check-queries   # runs each dashboard query through PostHog's API
```

The dashboard's insights are in [`infra/insights.ts`](infra/insights.ts),
written as `insights.json` by `//infra:insights` for
[`infra/posthog.tf`](infra/posthog.tf). Its query builders
(`@benbirt/posthog-dashboard`), the `posthog_insights` macro and the OpenTofu
dashboard module come from [benbirt/posthog](https://github.com/benbirt/posthog),
pinned by commit in [`MODULE.bazel`](MODULE.bazel). The builders are typed
against the site's own events, so a chart can only use an event the site sends
and a property that event has. Every insight counts only events whose `$host`
is `benbirt.io`; the other sites in project 306168 keep their dashboards in
`benbirt/eavesbard` and `benbirt/tlog-viewer`. `tofu plan` does not check
PostHog queries, so `//infra:insights.check` runs each one through PostHog's
query API. Any change made in PostHog's UI is put back by the next apply.

CI plans on pull requests that change `infra/`, applies on pushes to `main` and
checks daily that Cloudflare and PostHog still match, opening an issue when
they do not ([`infra.yml`](.github/workflows/infra.yml), which calls
[github-infra](https://github.com/benbirt/github-infra)'s `tofu.yml`). It also
runs `//infra:insights.check`.

[`infra/state.tf`](infra/state.tf) declares one Cloudflare R2 bucket in the EU
jurisdiction for each `benbirt` repository, named `<repository>-tofu-state`,
including this repository's own state bucket (`benbirt-io-tofu-state`). The
buckets have `prevent_destroy`. To give another repository a bucket, add its
name to `state_bucket_repositories`. That creates only the bucket; each other
repository still needs its own account API token with Object Read & Write on
its bucket alone, made by hand in Cloudflare.

Cloudflare and the state bucket use one account-owned API token,
`benbirt-io-tofu` (Manage account > Account API tokens), with two policies:

| Scope                 | Permissions                                                                                                                                                        |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| The `benbirt.io` zone | Zone: Read, Zone Settings: Edit (switching Email Routing on), DNS: Edit (records and DNSSEC), Email Routing Rules: Edit, Dynamic URL Redirects: Edit (redirect.tf) |
| The account           | Email Routing Addresses: Edit, Workers R2 Storage: Edit (state.tf)                                                                                                 |

Workers R2 Storage: Edit at account scope is needed to manage the buckets in
`state.tf`; without it, `tofu plan` fails with 403 on the R2 API. That
permission covers every R2 bucket in the account, so `benbirt-io-tofu-state`
needs no separate policy, and this token can read and write every repository's
state.

The `cloudflare` provider uses the token as it is. For the state bucket,
R2's S3 keys come from it by Cloudflare's rule (the access key ID is the
token's ID, the secret the SHA-256 of the token), so there are no separate R2
keys to keep. The token's ID is in [`infra.yml`](.github/workflows/infra.yml)
and [`infra/run.sh`](infra/run.sh), and changes if the token is replaced. The
token is the repository secret `CLOUDFLARE_API_TOKEN`, set for Actions and
again for Dependabot (for provider updates).

PostHog uses a personal API key (`POSTHOG_API_KEY`), labelled
`eavesbard-config` in PostHog and limited to project 306168. It has write
access to dashboards and insights and read access to queries. Like
`CLOUDFLARE_API_TOKEN`, it is a repository secret for Actions and again for
Dependabot.

`infra/run.sh` reads both from KDE Wallet, where these store them:

```sh
nix shell nixpkgs#libsecret --command secret-tool store --label="Cloudflare benbirt-io-tofu" service cloudflare token benbirt-io-tofu
nix shell nixpkgs#libsecret --command secret-tool store --label="PostHog eavesbard-config" service posthog project 306168
```
