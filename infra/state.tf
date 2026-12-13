# The R2 state buckets are managed in benbirt/github-infra (github/state.tf).
# This makes OpenTofu forget them here without deleting them; remove this file
# once it has been applied.
removed {
  from = cloudflare_r2_bucket.state

  lifecycle {
    destroy = false
  }
}
