#!/usr/bin/env bash
set -euo pipefail

cd /opt/airx-model-gate/deploy
/usr/bin/docker compose --env-file .env -f compose.yml down

echo "AIRX Model Gate stopped. Restore the previously approved client configuration if required."
