# RTE callbacks dashboard: metrics

The **RTE callbacks** dashboard in Grafana (`docker/grafana/provisioning/dashboards/rte.json`) plots metrics served by the RTE process on port 5003 (`/metrics`) and scraped by Prometheus every 5 s. Each panel is described below with its PromQL query and what it tells you.

Counters reset to zero when the RTE restarts. `rate()` handles that, but raw totals start again from zero after a restart.

## Calls per second

**Query:** `rate(rte_updtrade_total[1m])` (legend `updTrade`), `rate(rte_updquote_total[1m])` (legend `updQuote`)

**Metrics:** `rte_updtrade_total`, `rte_updquote_total`

Counters of how many times `updTrade` and `updQuote` have been called. The panel shows the average calls per second over the last minute. It is a measure of the feed's message rate as the RTE receives it.

These counters increment on every call, including calls that then fail, so they count attempts rather than successful updates. The errors panel below shows the failures.

## updTrade total

**Query:** `rte_updtrade_total`

Running total of `updTrade` calls since the RTE started. Use it to confirm the RTE has received trades.

## updQuote total

**Query:** `rte_updquote_total`

Running total of `updQuote` calls since the RTE started. Same meaning as the `updTrade` total, for quotes.

## Update errors and unhandled per second

**Queries:**
- `sum by (table) (rate(rte_updates_errors_total[1m]))` (legend `errors {{table}}`)
- `sum by (table) (rate(rte_unhandled_total[1m]))` (legend `unhandled {{table}}`)

**Metrics:** `rte_updates_errors_total{table}`, `rte_unhandled_total{table}`

- **Errors:** updates whose callback raised an error. The RTE catches the error, counts it under the update's table name, and logs "Error". The update is dropped.
- **Unhandled:** updates for a table that has no callback (for example, a table other than `trade` or `quote`). These are logged as "No callback defined" and otherwise ignored.

Any non-zero line on this panel needs a look at the RTE logs. A steady unhandled rate usually means the feed is sending a table the RTE does not process.

## Position per symbol

**Query:** `rte_position` (legend `{{sym}}`)

**Metric:** `rte_position{sym}`, a gauge

The current net position for each symbol: buys add the trade size, sells subtract it. It is set at the end of each `updTrade`, so it reflects every trade processed. A trade that fails before that point leaves it unchanged.

Positions are computed from the trade stream only. They are not reconciled against any external record.

## Trade size quantiles

**Queries:**
- `histogram_quantile(0.5, sum by (le) (rate(rte_trade_size_bucket[5m])))` (legend `p50`)
- `histogram_quantile(0.95, sum by (le) (rate(rte_trade_size_bucket[5m])))` (legend `p95`)

**Metric:** `rte_trade_size`, a histogram with buckets at 1, 10, 100, 1000 and 10000

Trade sizes observed in `updTrade`, shown as the median and 95th percentile over the last five minutes. Quantiles are estimates from the bucket boundaries, so they are coarse. Trades larger than 10000 all fall into the top bucket and read as 10000.

Trades that fail before the observation is recorded are not counted.

## Process memory and handles

**Queries:**
- `memory_usage_bytes` (legend `usage bytes`)
- `memory_heap_bytes` (legend `heap bytes`)
- `kdb_handles_total` (legend `handles`)

**Metrics (from `kx.prom` defaults):** `memory_usage_bytes`, `memory_heap_bytes` (gauges), `kdb_handles_total` (gauge)

- **Usage bytes:** memory allocated by the q process.
- **Heap bytes:** memory available in the heap.
- **Handles:** open handles (IPC and websocket) on the RTE, which includes the feed's connection.

Use these to spot memory growth as the in-memory `trade`, `quote` and `position` tables grow, and to check that connections are not accumulating.
