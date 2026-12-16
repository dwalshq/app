# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

Tests need `q`, the kdb-x modules (`kx.log`, `kx.test`), and the vendored kx-prom module:

```bash
QPATH=~/.kx/mod/:vendor/kx-prom/modules/:src/ q test.q
```

`vendor/kx-prom/` is git-ignored. Copy the `modules/` directory from the kx-prom checkout into `vendor/kx-prom/` first. `test.q` exits 1 if any test fails. Test files live in `tests/`, and `test.q` runs `tests/rte.q` via `t.runFile`. To stop on first failure, uncomment the `t.setDefaults ([breakOnError:1b;breakOnFail:1b])` line in `test.q`.

CI runs the suite with `QPATH=/opt/root/lib/q/mod/:src/ q test.q`. That path does not include `vendor/kx-prom/modules/`, so the RTE test job fails until `kx.prom` is available to CI.

Run the processes locally from `src/`, with `QPATH` including `src/` and the kx-prom path for `rte.q`:

```bash
cd src && q rte.q -name rte    # listens on 5003
cd src && q feed.q -name feed  # listens on 5000, connects to rte at q-rte-0:5003
```

Run via Docker, from `docker/`. Build the base image first, then start the feed and RTE, then the monitoring stack. `monitoring.yaml` needs the `kx` network that `compose.yaml` creates:

```bash
cd docker && docker build -t kdb-base .
export KDB_LICENSE_B64=$(base64 -w0 ~/.kx/kc.lic)
docker compose -f docker/compose.yaml up -d
docker compose -f docker/monitoring.yaml up -d   # Prometheus :9090, Grafana :3000
```

The full deployment steps, verification and known gaps are in `docs/deployment.md`. The conda package build is described in `build.md`.

## Architecture

Two q processes communicate over IPC:

- **`src/feed.q`** (`feed`, port 5000) generates synthetic AAPL trades and quotes. Its timer (`.z.ts`, every 11 s) calls `.h.rte` with `` `upd; table; row `` on a handle to the RTE. It sleeps 10 s at startup to let the RTE come up, and the RTE host `q-rte-0` is hardcoded.
- **`src/rte.q`** (`rte`, port 5003) receives those updates through `upd`. `upd` dispatches on the table name via `getCallback`: `trade` goes to `updTrade`, `quote` goes to `updQuote`, and anything else goes to `updNull`. Errors from a callback are trapped by `errHdlr`, which counts them and logs them. `updTrade` upserts into `trade`, then updates `position` by signing the size (`buy` is +1, `sell` is −1) and adding it to the existing position. `updQuote` upserts into `quote`. The P&L calculation is still a TODO, and the `pnl` table is defined but never populated.

Tables are keyed by `sym`: `trade` by `sym`/`exch`, `position` and `quote` by `sym`. Each process takes its role from the `-name` command-line argument, read through `.Q.opt .z.x`, and the `init` functions use it to set the port. `rte.q` loads `schema` always and `discovery` only when `-name` is given. `feed.q` loads both. The `discovery.endpoints` table is hardcoded, and `src/discovery.q` is mostly scaffolding. `src/schema.q` duplicates the table definitions in `rte.q`.

### Metrics

`rte.q` loads `kx.prom` and serves `/metrics` on the RTE's q port. The module is not on GitHub yet, so the copy in `vendor/kx-prom/` is a temporary stopgap. Metrics:

- `rte_updtrade_total`, `rte_updquote_total`: calls to each callback.
- `rte_updates_errors_total{table}`: updates whose callback raised an error.
- `rte_unhandled_total{table}`: updates for a table with no callback.
- `rte_position{sym}`: gauge set at the end of each `updTrade`.
- `rte_trade_size`: histogram of trade sizes.
- `kdb_*` and `memory_*`: process health from kx-prom's default instrumentation (`enableInstHdlr` for `po pc pg ps ph`).

`docs/metrics.md` describes each panel in the Grafana dashboard. `docker/grafana/provisioning/dashboards/rte.json` is the dashboard, and `docker/prometheus/prometheus.yml` is the scrape config.

### Docker

`docker/compose.yaml` runs `q-rte-0` and `q-feed-0` from one `kdb-base` image. It mounts `src/` at `/app/src`, mounts `vendor/kx-prom/modules` for the RTE, and sets `QPATH` for both. `docker/entrypoint.sh` writes the licence from `KDB_LICENSE_B64` and, on first start, installs `q-kx-log` and `q-kx-printf` via qmamba. It records completion with a flag file under `/opt/root`, kept in the git-ignored `docker/kdb-root/` volume. Deleting that volume forces a reinstall.

## Dependencies and gaps

- `kx.log` is used by both processes, `kx.prom` by `rte.q`, and `kx.test` by the tests.
- `rte.q` does not install modules itself; the container entrypoint does.
- The vendored kx-prom copy will be replaced once the module is published.
- `P&L` in `updQuote` is still a TODO.
- `docs/TODO.md` lists the planned work.
