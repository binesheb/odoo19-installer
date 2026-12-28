#!/usr/bin/env bash
# Pure installer preflight; do not print configuration values.
validate_deployment_config() {
  local variable
  for variable in ODOO_VERSION ODOO_PORT POSTGRES_VERSION POSTGRES_DB POSTGRES_USER; do
    if [[ -z "${!variable:-}" ]]; then
      echo "ERROR: Required configuration value is missing: $variable" >&2
      return 1
    fi
  done

  # Canonical decimal only; bounded length avoids octal parsing and integer wraparound.
  if [[ ! "$ODOO_PORT" =~ ^[1-9][0-9]{0,4}$ ]] || (( 10#$ODOO_PORT > 65535 )); then
    echo "ERROR: ODOO_PORT must be a decimal TCP port between 1 and 65535 (no leading zeroes)." >&2
    return 1
  fi
}
