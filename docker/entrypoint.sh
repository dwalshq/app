#!/bin/bash
set -e

if [ -n "$KDB_LICENSE_B64" ]; then
  echo "$KDB_LICENSE_B64" | base64 -d > "${QHOME}/kc.lic"
elif [ ! -f "${QHOME}/kc.lic" ]; then
  echo "WARNING: No KDB license found. Set KDB_LICENSE_B64 or mount a kc.lic to ${QHOME}/kc.lic"
fi

# qmamba initialises a root prefix at /opt/root on first use;
# its managed libs must be on LD_LIBRARY_PATH so kdb-x modules link correctly
export LD_LIBRARY_PATH="/opt/root/lib${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"

# Install kdb-x modules from Anaconda on first run (requires a valid license).
# YES=1 QUIET=1 suppress the interactive confirmation prompt.
# Add packages to the SPECS list as needed (pattern: "q-kx-<module>").
MODULES_FLAG="/opt/root/.app_modules_installed"
if [ ! -f "$MODULES_FLAG" ]; then
  echo "Installing kdb-x modules via qmamba..."
  q -q << 'EOF'
qmamba:use `kx.qmamba;
qmamba.install (`SPECS`CHANNEL`YES`QUIET)!(("q-kx-log";"q-kx-printf");("kx";"conda-forge");1;1);
exit 0
EOF
  touch "$MODULES_FLAG"
  echo "Modules installed."
fi

exec "$@"
