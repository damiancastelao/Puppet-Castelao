#!/usr/bin/env sh
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
TARGET_DIR="${ROOT_DIR}/production/manifests"

if ! command -v puppet-lint >/dev/null 2>&1; then
  echo "[ERROR] 'puppet-lint' no esta instalado o no esta en PATH." >&2
  exit 127
fi

if [ ! -d "${TARGET_DIR}" ]; then
  echo "[ERROR] No existe el directorio: ${TARGET_DIR}" >&2
  exit 1
fi

tmp_file="$(mktemp)"
trap 'rm -f "${tmp_file}"' EXIT HUP INT TERM
find "${TARGET_DIR}" -type f -name '*.pp' | sort > "${tmp_file}"

if [ ! -s "${tmp_file}" ]; then
  echo "[INFO] No hay manifests .pp en ${TARGET_DIR}."
  exit 0
fi

manifest_count="$(wc -l < "${tmp_file}" | tr -d ' ')"

echo "[INFO] Ejecutando puppet-lint (${manifest_count} archivos)..."
while IFS= read -r file; do
  puppet-lint --no-autoloader_layout-check "${file}"
done < "${tmp_file}"

echo "[OK] Lint de Puppet completado sin errores."

