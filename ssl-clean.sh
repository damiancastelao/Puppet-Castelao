#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 || $# -gt 3 ]]; then
	echo "Uso: $0 <puppet_server_target> <clientes_target> [certname]"
	echo "Ejemplo equipo único: $0 10.0.7.253 10.0.7.1 a07eq01"
	echo "Ejemplo grupo completo: $0 10.0.7.253 aula07"
	exit 1
fi

PUPPET_SERVER="$1"
CLIENT_TARGETS="$2"
CERTNAME="${3:-}"
LOG_FILE="logs/ssl-clean.txt"

mkdir -p logs

clean_ca_cert() {
	local cert="$1"
	echo "[CA] Eliminando certificado y CSR para $cert..."
	if bolt command run "puppetserver ca clean --certname $cert" -t "$PUPPET_SERVER"; then
		echo "[CA] OK clean para $cert"
		return 0
	fi

	echo "[CA] WARN clean falló en $cert, intentando revoke + clean..."
	if bolt command run "puppetserver ca revoke --certname $cert || true; puppetserver ca clean --certname $cert" -t "$PUPPET_SERVER"; then
		echo "[CA] OK revoke+clean para $cert"
		return 0
	fi

	echo "[CA] WARN revoke+clean falló en $cert, aplicando limpieza manual de ficheros CA..."
	bolt command run '
		set -e
		CERTNAME="'"$cert"'"
		CADIR=$(puppet config print cadir --section master 2>/dev/null || puppet config print cadir 2>/dev/null || true)
		if [ -z "$CADIR" ]; then
			echo "No se pudo determinar cadir"
			exit 1
		fi

		SIGNED1="$CADIR/signed/$CERTNAME.pem"
		REQ1="$CADIR/requests/$CERTNAME.pem"
		INV1="$CADIR/inventory.txt"

		SIGNED2="/etc/puppetlabs/puppet/ssl/ca/signed/$CERTNAME.pem"
		REQ2="/etc/puppetlabs/puppet/ssl/ca/requests/$CERTNAME.pem"
		INV2="/etc/puppetlabs/puppet/ssl/ca/inventory.txt"

		rm -f "$SIGNED1" "$REQ1" "$SIGNED2" "$REQ2"

		if [ -f "$INV1" ]; then
			sed -i "/[[:space:]]$CERTNAME$/d" "$INV1"
		fi
		if [ -f "$INV2" ] && [ "$INV2" != "$INV1" ]; then
			sed -i "/[[:space:]]$CERTNAME$/d" "$INV2"
		fi

		echo "Limpieza manual CA completada para $CERTNAME"
	' -t "$PUPPET_SERVER"
}

echo "[INFO] Puppet Server: $PUPPET_SERVER"
echo "[INFO] Clientes:      $CLIENT_TARGETS"
echo "[INFO] Log de equipos no conectables: $LOG_FILE"

if [[ -n "$CERTNAME" ]]; then
	echo "[INFO] Certname:      $CERTNAME"
fi

confirm_or_abort() {
	local reply
	read -r -p "¿Continuar con la limpieza SSL y borrado en CA? [s/N]: " reply
	case "${reply,,}" in
		s|si|sí|y|yes)
			return 0
			;;
		*)
			echo "Operación cancelada por usuario"
			exit 0
			;;
	esac
}

declare -a CERTNAMES=()
declare -a REACHABLE_TARGETS=()
declare -a FAILED_TARGETS=()
if [[ -n "$CERTNAME" ]]; then
	CERTNAMES+=("$CERTNAME")
else
	echo "[0/2] Descubriendo certname en clientes..."
	MAP_OUTPUT="$(bolt command run 'puppet config print certname --section agent' -t "$CLIENT_TARGETS" --format json || true)"

	while IFS=$'\t' read -r target cert; do
		[[ -n "$target" && -n "$cert" ]] || continue
		REACHABLE_TARGETS+=("$target")
		CERTNAMES+=("$cert")
	done < <(printf '%s' "$MAP_OUTPUT" | python3 -c 'import json, sys
raw = sys.stdin.read().strip()
if not raw:
    sys.exit(0)
doc = json.loads(raw)
items = doc.get("items", []) if isinstance(doc, dict) else doc
for item in items:
    if item.get("status") != "success":
        continue
    target = (item.get("target") or "").strip()
    value = item.get("value") or {}
    stdout = (value.get("stdout") or "").strip()
    if target and stdout:
        print(f"{target}\t{stdout}")
')

	while IFS= read -r target; do
		[[ -n "$target" ]] && FAILED_TARGETS+=("$target")
	done < <(printf '%s' "$MAP_OUTPUT" | python3 -c 'import json, sys
raw = sys.stdin.read().strip()
if not raw:
    sys.exit(0)
doc = json.loads(raw)
items = doc.get("items", []) if isinstance(doc, dict) else doc
for item in items:
    if item.get("status") == "failure":
        target = (item.get("target") or "").strip()
        if target:
            print(target)
')

	if [[ ${#CERTNAMES[@]} -eq 0 ]]; then
		echo "[ERROR] No se pudo obtener ningún certname de los clientes (posible problema de conectividad)"
		exit 1
	fi
fi

echo "[INFO] Certnames a limpiar: ${#CERTNAMES[@]}"
if [[ ${#FAILED_TARGETS[@]} -gt 0 ]]; then
	echo "[WARN] Targets no accesibles (${#FAILED_TARGETS[@]}): ${FAILED_TARGETS[*]}"
	echo "$(date '+%Y-%m-%d %H:%M:%S') - Equipos no conectables para: $CLIENT_TARGETS" >> "$LOG_FILE"
	for target in "${FAILED_TARGETS[@]}"; do
		echo "  - $target" >> "$LOG_FILE"
	done
fi
confirm_or_abort

echo "[1/2] Limpiando SSL en el agente remoto..."
if [[ ${#REACHABLE_TARGETS[@]} -gt 0 ]]; then
	for target in "${REACHABLE_TARGETS[@]}"; do
		if ! bolt command run '
			set -e
			systemctl stop puppet || true
			puppet ssl clean || true
			SSLDIR=$(puppet config print ssldir --section agent 2>/dev/null || true)
			if [ -n "$SSLDIR" ]; then
				rm -rf "$SSLDIR"
			fi
			rm -rf /var/lib/puppet/ssl /etc/puppetlabs/puppet/ssl
			echo "SSL del agente eliminado"
		' -t "$target"; then
			echo "[WARN] No se pudo limpiar SSL en $target, continuo con el resto"
			echo "$(date '+%Y-%m-%d %H:%M:%S') - Error al limpiar SSL en: $target" >> "$LOG_FILE"
		fi
	done
else
	if ! bolt command run '
		set -e
		systemctl stop puppet || true
		puppet ssl clean || true
		SSLDIR=$(puppet config print ssldir --section agent 2>/dev/null || true)
		if [ -n "$SSLDIR" ]; then
			rm -rf "$SSLDIR"
		fi
		rm -rf /var/lib/puppet/ssl /etc/puppetlabs/puppet/ssl
		echo "SSL del agente eliminado"
	' -t "$CLIENT_TARGETS"; then
		echo "[WARN] Hubo errores limpiando algunos clientes, continuo con limpieza CA"
	fi
fi

echo "[2/2] Eliminando certificados y CSR en Puppet Server..."
for cert in "${CERTNAMES[@]}"; do
	clean_ca_cert "$cert"
done

echo
echo "OK. Clientes limpiados para alta en otro Puppet Server."
if [[ -f "$LOG_FILE" ]]; then
	echo "Equipos con problemas guardados en: $LOG_FILE"
fi
echo "Siguientes pasos en cada equipo:"
echo "  1) Configura el nuevo server en puppet.conf"
echo "  2) Ejecuta: puppet agent -t"
