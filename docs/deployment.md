# Deployment

Instructions for deploying the feed, RTE, Prometheus and Grafana with Docker Compose. Written for a person or an agent doing the deployment.

## Prerequisites

- Docker Engine with the compose v2 plugin (`docker compose version`). The user running commands must be in the `docker` group. A shell opened before that change does not have the permission: check with `docker ps`, or run commands via `sg docker -c '...'`.
- A kdb-x licence file, normally `~/.kx/kc.lic`. Compose receives it as an environment variable, not a file mount.
- The kx-prom module at `vendor/kx-prom/modules/`. This directory is git-ignored, so a fresh clone does not contain it. Copy it from the kx-prom checkout: `cp -r <kx-prom>/public/modules vendor/kx-prom/`.
- Network access on the first container start. `docker/entrypoint.sh` installs `q-kx-log` and `q-kx-printf` with qmamba.

## Secrets and configuration

| Name | Where | Notes |
|------|-------|-------|
| `KDB_LICENSE_B64` | environment | `base64 -w0 ~/.kx/kc.lic`. Required; without it the q processes cannot run. |
| `GRAFANA_ADMIN_PASSWORD` | environment | Defaults to `pass` in `docker/monitoring.yaml`. Set it for any shared deployment. |

Do not commit the licence, the password, or the vendored module.

## Steps

1. Build the base image (from `docker/`):

   ```bash
   cd docker
   export KDB_LICENSE_B64=$(base64 -w0 ~/.kx/kc.lic)
   docker build -t kdb-base .
   ```

2. Start the feed and RTE. This also creates the `kx` network:

   ```bash
   docker compose -f docker/compose.yaml up -d
   ```

3. Start Prometheus and Grafana. The network must exist first, so do this after step 2:

   ```bash
   docker compose -f docker/monitoring.yaml up -d
   ```

Stop everything with `docker compose -f docker/monitoring.yaml down` and then `docker compose -f docker/compose.yaml down`.

## Ports

| Port | Service | Notes |
|------|---------|-------|
| 5000 | feed (q IPC) | publishes trades and quotes to the RTE |
| 5003 | RTE (q IPC and `/metrics`) | the same port serves HTTP metrics |
| 9090 | Prometheus | scrapes `q-rte-0:5003` every 5 s |
| 3000 | Grafana | RTE callbacks dashboard is provisioned |

All ports are published on the host. None has authentication or TLS.

## Verification

- `curl localhost:5003/metrics` lists `rte_updtrade_total`, `rte_updquote_total`, and the other `rte_*` series.
- `http://localhost:9090/targets` shows the `rte` target as `UP`. Prometheus reaches the RTE by container name, so it only works on the `kx` network.
- `http://localhost:3000` (user `admin`) shows the RTE callbacks dashboard with data after the feed has run for about a minute.

## Startup behaviour

- The feed sleeps for 10 seconds and then connects to the hardcoded host `q-rte-0:5003`. If the RTE is slow to start, the feed's connection fails and the feed does not retry.
- The first container start runs qmamba. The completion flag is stored in the `docker/kdb-root/` volume. Deleting that directory forces a reinstall on the next start.

## Known gaps

- **CI fails for the RTE tests.** `rte.q` loads `kx.prom`, which is not available in the GitHub Actions job. The test job will fail until the module is published or committed.
- **Tests need the vendored module.** Run them with `QPATH=~/.kx/mod/:vendor/kx-prom/modules/:src/ q test.q`.
- **Synthetic data only.** The feed generates fake AAPL trades and quotes. The P&L calculation in `updQuote` is a TODO.
- **Vendored module is temporary.** Replace `vendor/kx-prom/` with the published module once it is available.
