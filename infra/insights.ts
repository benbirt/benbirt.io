// Insights for PostHog's "benbirt.io visits" dashboard. The query builders
// come from benbirt/posthog and are typed against Event, so a chart can only
// use an event the site sends and a property that event has. //infra:insights
// writes INSIGHTS as insights.json for posthog.tf. //infra:insights.check runs
// each query through PostHog's query API, because tofu plan does not check
// queries.

import { dashboard, type Insight } from "@benbirt/posthog-dashboard";

/** Every event the site sends (site/static/analytics.js): a page view, with no properties of its own. */
type Event = { name: "$pageview" };

// Filters every query to $host = benbirt.io; the project is shared with other sites.
const { trend } = dashboard<Event>("benbirt.io");

/** The dashboard, row by row. The keys name the resources in OpenTofu, so renaming one replaces its insight. */
export const INSIGHTS: Record<string, Insight> = {
  visitors: {
    name: "Visitors per day",
    description:
      "Unique visitors each day. Cookieless, so visitors can't be told apart across days: don't add days up.",
    tile: { x: 0, y: 0, w: 12, h: 5 },
    query: trend("$pageview", { math: "dau", interval: "day" }),
  },
  pages: {
    name: "Page views, by page",
    description: "Page views in the last 90 days, by path.",
    tile: { x: 0, y: 5, w: 6, h: 6 },
    query: trend("$pageview", { math: "total", interval: "day", breakdown: "$pathname", asBars: true }),
  },
  referrers: {
    name: "Page views, by referrer",
    description: "Page views in the last 90 days, by the site that linked here ($direct: none).",
    tile: { x: 6, y: 5, w: 6, h: 6 },
    query: trend("$pageview", { math: "total", interval: "day", breakdown: "$referring_domain", asBars: true }),
  },
};
