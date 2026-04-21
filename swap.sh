#!/usr/bin/env bash
# Prefer bash; usar pipefail sólo si estamos en bash
if [ -n "${BASH_VERSION-}" ]; then
    set -euo pipefail
else
    set -eu
fi

# Ruta del fichero de swap y fstab
SWAPFILE=/swapfile
FSTAB=/etc/fstab

# Elimina cualquier línea existente de tipo "swap" en /etc/fstab
tmpf=$(mktemp)
awk '{
    if ($0 ~ /^[[:space:]]*#/) { print; next }
    if (NF>=3 && $3=="swap") next
    print
}' "$FSTAB" > "$tmpf"
chmod --reference="$FSTAB" "$tmpf" 2>/dev/null || true
mv "$tmpf" "$FSTAB"

# Crea el fichero de swap si no existe
if [ ! -f "$SWAPFILE" ]; then
    fallocate -l 4G "$SWAPFILE"
    chmod 600 "$SWAPFILE"
    mkswap "$SWAPFILE"
fi

# Activa el swap si no está activo
if ! swapon --show=NAME | awk 'NR>1{print $1}' | grep -qx "$SWAPFILE"; then
    swapon "$SWAPFILE"
fi

# Añade la entrada al fstab si no existe ya
if ! grep -qF "$SWAPFILE none swap sw 0 0" "$FSTAB"; then
    echo "$SWAPFILE none swap sw 0 0" >> "$FSTAB"
fi

# crear fichero /etc/initramfs-tools/conf.d/resume con el UUID del swapfile
UUID=$(blkid -s UUID -o value "$SWAPFILE")
echo "RESUME=UUID=$UUID" > /etc/initramfs-tools/conf.d/resume

# Regenera el initramfs para que el cambio tenga efecto
update-initramfs -u

swapon --show
free -h
