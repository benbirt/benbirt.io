+++
title = "Terraforming GitHub"
date = 2026-11-29
description = "Declarative configuration-as-code for GitHub repositories"
+++

Recently - now that I have meaningful time for personal coding projects, almost entirely because Claude is helping me - I've been creating new GitHub repositories like crazy.

Keeping each of them in roughly the right state (rules, configuration settings, common workflows) was becoming a real pain, so I asked Claude for help, and it started to synchronise their configurations.

However - I own [rules_tofu](https://registry.bazel.build/modules/rules_tofu/) - I'm clearly a big believer in declarative configuration. (If you don't declare it, don't complain when it drifts!)

So I asked Claude to create me a new repository to contain GitHub repository configuration (and more: common workflows, etc): [github-infra](https://github.com/benbirt/github-infra). So far I'm definitely appreciating being able to configure the state of all of the repositories in one place - and perhaps more importantly seeing where they diverge, and either noting why or fixing it.
