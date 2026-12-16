# myapp

A kdb-x real-time engine with a synthetic data feed.

## Running with Docker

### Prerequisites

- Docker
- A valid kdb+ licence at `~/.kx/kc.lic`

### Build the image

> **Note:** Below assumes you've installed kdb-x from the KX developer centre. This installs kdb-x plus kdb-x modules to a default location of `~/.kx`.

A number of kdb-x modules are downloaded as part of the base image. These include qmamba, logging and printf

Run from the `docker/` directory:

```bash
cd docker
docker build -t kdb-base .
```

### Start the containers

```bash
export KDB_LICENSE_B64=$(base64 -w0 ~/.kx/kc.lic)
docker compose -f docker/compose.yaml up
```

This starts two containers on the `kx` bridge network:

| Container  | Process | Port |
|------------|---------|------|
| `q-rte-0`  | RTE     | 5003 |
| `q-feed-0` | Feed    | 5000 |

The RTE serves Prometheus metrics on its q port (`/metrics`). `updTrade` and `updQuote` call counts are exposed as `rte_updtrade_total` and `rte_updquote_total`.

| Metric | Type | Labels | Meaning |
|--------|------|--------|---------|
| `rte_updtrade_total`, `rte_updquote_total` | counter | | calls to `updTrade` / `updQuote` |
| `rte_updates_errors_total` | counter | `table` | updates whose callback raised an error |
| `rte_unhandled_total` | counter | `table` | updates for a table with no callback |
| `rte_position` | gauge | `sym` | current position |
| `rte_trade_size` | histogram | | trade size distribution |
| `kdb_*`, `memory_*` | various | | process health from `kx.prom` defaults |

### Start Prometheus and Grafana

Start the containers first, then the monitoring stack from the same `kx` network:

```bash
docker compose -f docker/monitoring.yaml up
```

| Service    | URL                     | Notes                                      |
|------------|-------------------------|--------------------------------------------|
| Prometheus | http://localhost:9090   | scrapes `q-rte-0:5003/metrics` every 5 s   |
| Grafana    | http://localhost:3000   | `admin` / `$GRAFANA_ADMIN_PASSWORD` (default `pass`); the "RTE callbacks" dashboard is provisioned |

The `kx-prom` module is loaded from `vendor/kx-prom/modules/`, a git-ignored local copy of `~/kdbx/modules/kx-prom/public/modules/`. Copy it there before building or starting the containers.

On first run the entrypoint uses `qmamba` to install `kx.log` and `kx.printf` from the kx Anaconda channel. Subsequent starts skip the install.

## Running Tests

Tests require `q`, `~/.kx/mod` installed locally, and the `vendor/kx-prom/modules/` copy described above.

```bash
QPATH=~/.kx/mod/:vendor/kx-prom/modules/:src/ q test.q
```

Test files live in `tests/`. The runner prints a result table and JUnit XML output.
