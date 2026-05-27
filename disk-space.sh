#!/bin/bash
bolt command run "df -h -x tmpfs -x udev -x devtmpfs | grep -E '^/dev/(sd|nvme)'" -t $1

# Muestra el espacio libre en particiones de datos y SO
# Filtra: tmpfs, udev, devtmpfs, snaps y otros sistemas virtuales
# Muestra solo particiones reales: /dev/sd* y /dev/nvme*
# Uso: ./disk-space.sh aula08
# o: ./disk-space.sh aula09
