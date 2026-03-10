#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TARGET_DIR="${ROOT_DIR}/production/manifests"

if ! command -v puppet >/dev/null 2>&1; then
  echo "[ERROR] 'puppet' no esta instalado o no esta en PATH." >&2
  exit 127
fi

if [ ! -d "${TARGET_DIR}" ]; then
  echo "[ERROR] No existe el directorio: ${TARGET_DIR}" >&2
  exit 1
fi

mapfile -t manifests < <(find "${TARGET_DIR}" -type f -name '*.pp' | sort)

if [ "${#manifests[@]}" -eq 0 ]; then
  echo "[INFO] No hay manifests .pp en ${TARGET_DIR}."
  exit 0
fi

echo "[INFO] Validando sintaxis Puppet (${#manifests[@]} archivos)..."
for file in "${manifests[@]}"; do
  echo "  - ${file#${ROOT_DIR}/}"
  puppet parser validate "${file}"
done

echo "[OK] Sintaxis Puppet valida."

