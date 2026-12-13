# The R2 buckets that hold OpenTofu state, one per repository, named
# <repository>-tofu-state. To give a repository a bucket, add it to
# state_bucket_repositories.
#
# This creates only the bucket. Each other repository still needs its own
# account API token with Object Read & Write on that bucket alone (README.md).
locals {
  state_bucket_repositories = toset([
    "benbirt-io", # this configuration's own state
    "eavesbard",
    "flip7-scorecard",
    "github-infra",
    "skyjo",
    "tlog-viewer",
  ])

  # Buckets made by hand before this file existed.
  state_buckets_to_import = toset([
    "benbirt-io",
    "eavesbard",
    "github-infra",
    "tlog-viewer",
  ])
}

resource "cloudflare_r2_bucket" "state" {
  for_each = local.state_bucket_repositories

  account_id   = local.account_id
  name         = "${each.key}-tofu-state"
  jurisdiction = "eu"

  lifecycle {
    # Losing a bucket loses the state in it.
    prevent_destroy = true
    # Cloudflare only honours location when a bucket is first created, and the
    # imported buckets already have one set by hand.
    ignore_changes = [location]
  }
}

import {
  for_each = local.state_buckets_to_import

  to = cloudflare_r2_bucket.state[each.key]
  id = "${local.account_id}/${each.key}-tofu-state/eu"
}
