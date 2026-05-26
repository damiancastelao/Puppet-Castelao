#!/bin/bash

# Utiliza el primer argumento la ip y el segundo el hostname, el tercero servidor puppet
# Ejemplo: ./config-inicial.sh 10.0.7.12 a07eq12 10.0.7.253

# Cambia el hostname
# hostnamectl set-hostname $2
# Añade entradas en /etc/hosts
echo "$1 $2" >> /etc/hosts
echo "$3 puppet" >> /etc/hosts

# Cambia ip

# Variables: Cambia estos valores según tus necesidades
INTERFACE=$(ip route show default | awk '{print $5}' | head -1)

# Desactivar DHCP y establecer IP estática
nmcli con mod "$INTERFACE" ipv4.addresses "$1"
nmcli con mod "$INTERFACE" ipv4.method manual

# Reiniciar la conexión para aplicar cambios
nmcli con down "$INTERFACE"
nmcli con up "$INTERFACE"

echo "IP cambiada a $1 en $INTERFACE"

# borra repositorio adicionales
rm /etc/apt/sources.list.d/*.*

# instala puppet-agent y ssh-server
apt update
apt install -y puppet-agent openssh-server

