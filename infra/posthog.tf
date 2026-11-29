# The PostHog dashboard for benbirt.io's visits. Changes made in PostHog's UI
# are put back by the next apply. //infra:insights writes insights.json from
# insights.ts.

# Project 306168 is shared with eavesbard.com and tlog.benbirt.io; their
# dashboards are in benbirt/eavesbard and benbirt/tlog-viewer.
provider "posthog" {
  host       = "https://eu.posthog.com"
  project_id = "306168"
}

# rules_tofu supplies this module from @posthog (deps in BUILD.bazel):
# tofu init fetches nothing from git.
module "visits" {
  source = "git::https://github.com/benbirt/posthog.git//dashboard"

  name        = "benbirt.io visits"
  description = "Visits to benbirt.io. Managed in github.com/benbirt/benbirt.io (infra/): change it there, not here."
  insights    = jsondecode(file("${path.module}/insights.json"))
}
