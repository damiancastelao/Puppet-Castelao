#!/usr/bin/env sh
set -eu

ROOT_DIR="/etc/puppet/code/environments"
TARGET_DIR="${ROOT_DIR}/production/manifests"

if ! command -v puppet >/dev/null 2>&1; then
  echo "[ERROR] 'puppet' no esta instalado o no esta en PATH." >&2
  exit 127
fi

if [ ! -d "${TARGET_DIR}" ]; then
  echo "[ERROR] No existe el directorio: ${TARGET_DIR}" >&2
  exit 1
fi

manifests_list="$(find "${TARGET_DIR}" -type f -name '*.pp' | sort)"

if [ -z "${manifests_list}" ]; then
  echo "[INFO] No hay manifests .pp en ${TARGET_DIR}."
  exit 0
fi

manifest_count="$(printf '%s\n' "${manifests_list}" | wc -l | tr -d ' ')"

echo "[INFO] Validando sintaxis Puppet (${manifest_count} archivos)..."
printf '%s\n' "${manifests_list}" | while IFS= read -r file; do
  echo "  - ${file#${ROOT_DIR}/}"
  puppet parser validate "${file}"
done

echo "[OK] Sintaxis Puppet valida."

