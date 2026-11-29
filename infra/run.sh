#!/usr/bin/env bash
# Plans or applies infra/, or checks PostHog dashboard queries, from termina.
# The Cloudflare token and PostHog API key are read from KDE Wallet (stored
# with secret-tool; README.md says how). CI normally applies on pushes to main;
# this is for trying a change first.
#   infra/run.sh plan|apply|check-queries
set -o errexit -o nounset -o pipefail

secret() { nix shell nixpkgs#libsecret --command secret-tool lookup "$@"; }

case "${1:-}" in
  plan | apply)
    CLOUDFLARE_API_TOKEN=$(secret service cloudflare token benbirt-io-tofu)
    POSTHOG_API_KEY=$(secret service posthog project 306168)
    export CLOUDFLARE_API_TOKEN POSTHOG_API_KEY
    # The state bucket's S3 keys: the Cloudflare token's ID and its SHA-256.
    AWS_ACCESS_KEY_ID=41fa45362ef015856b11f3af57d8747f
    AWS_SECRET_ACCESS_KEY=$(printf '%s' "$CLOUDFLARE_API_TOKEN" | sha256sum | cut -d ' ' -f 1)
    export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY
    exec bazel run "//infra:infra.$1"
    ;;
  check-queries)
    POSTHOG_API_KEY=$(secret service posthog project 306168)
    export POSTHOG_API_KEY
    exec bazel run //infra:insights.check
    ;;
  *)
    echo "usage: $0 plan|apply|check-queries" >&2
    exit 2
    ;;
esac
