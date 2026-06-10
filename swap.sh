#!/usr/bin/env bash

# Configuramos swap de fichero
# creamos el fichero de swap
fallocate -l 2G /swapfile

# Establecemos permisos de archivo de swap
chmod 600 /swapfile

# Formateamos el archivo de swap
mkswap /swapfile

# Activamos el archivo de swap
swapon /swapfile

# Agregamos el archivo de swap al archivo /etc/fstab
# Buscamos si hay alguna linea con swap y la comentamos
sed -i 's/^\(.*swap.*\)$/#\1/g' /etc/fstab

echo '/swapfile none swap sw 0 0' | tee -a /etc/fstab

# Evitar resume en el arranque

# sustituimosd quiet por noresume en /etc/default/grub
sed -i 's/quiet/noresume loglevel=3/g' /etc/default/grub

# actualizamos grub
update-grub

exit 0
