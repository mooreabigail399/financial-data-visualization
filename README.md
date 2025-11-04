# Financial Data Visualization

Smart contract system that enables financial services firms to register and manage their data visualization dashboards on-chain. Handles dashboard configurations, chart specifications, and custom analytics queries with immutable audit trails.

The dashboard registry stores client-specific visualization setups including data sources, refresh schedules, and visualization types. Chart configs are tracked separately with composite keys (dashboard ID + chart ID) to support multiple visualizations per dashboard. Custom analytics queries link calculation logic to specific dashboards for reproducible reporting.

Implementation details: Uses data-var counters for sequential ID generation, separate maps for dashboards/charts/queries to optimize storage patterns. Refresh intervals stored as uint blocks allow for flexible update scheduling.
