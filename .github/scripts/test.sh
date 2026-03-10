#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SCRIPTS_DIR="${ROOT_DIR}/.github/scripts"

echo "[INFO] Iniciando validaciones Puppet..."

bash "${SCRIPTS_DIR}/validate-syntax.sh"
bash "${SCRIPTS_DIR}/lint-puppet.sh"

echo "[OK] Todas las validaciones han finalizado correctamente."
