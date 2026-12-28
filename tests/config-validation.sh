#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
# shellcheck source=scripts/config-validation.sh
source scripts/config-validation.sh
export ODOO_VERSION=19.0
export POSTGRES_VERSION=15
export POSTGRES_DB=postgres
export POSTGRES_USER=odoo
export ODOO_PORT

for ODOO_PORT in 1 8069 65535; do
  validate_deployment_config
done

for ODOO_PORT in '' 0 00080 08 -1 65536 99999999999999999999 '8+1' ' 8069'; do
  if validate_deployment_config >/dev/null 2>&1; then
    echo "Unexpected accepted port" >&2
    exit 1
  fi
done

ODOO_PORT=8069
for variable in ODOO_VERSION POSTGRES_VERSION POSTGRES_DB POSTGRES_USER; do
  original="${!variable}"
  printf -v "$variable" '%s' ''
  if validate_deployment_config >/dev/null 2>&1; then
    echo "Unexpected accepted empty required variable: $variable" >&2
    exit 1
  fi
  printf -v "$variable" '%s' "$original"
done

echo "PASS: 16 preflight validation cases"
