#!/usr/bin/env bash
# Plans or applies the domain's configuration from termina, with the
# Cloudflare token from KDE Wallet (stored with secret-tool; README.md says
# how). CI normally applies it, on pushes to main; this is for trying a change
# first.
#   infra/run.sh plan|apply
set -o errexit -o nounset -o pipefail

secret() { nix shell nixpkgs#libsecret --command secret-tool lookup "$@"; }

case "${1:-}" in
  plan | apply)
    CLOUDFLARE_API_TOKEN=$(secret service cloudflare token benbirt-io-tofu)
    export CLOUDFLARE_API_TOKEN
    # The state bucket's S3 keys: the token's ID, and the token's SHA-256.
    AWS_ACCESS_KEY_ID=41fa45362ef015856b11f3af57d8747f
    AWS_SECRET_ACCESS_KEY=$(printf '%s' "$CLOUDFLARE_API_TOKEN" | sha256sum | cut -d ' ' -f 1)
    export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY
    exec bazel run "//infra:infra.$1"
    ;;
  *)
    echo "usage: $0 plan|apply" >&2
    exit 2
    ;;
esac
