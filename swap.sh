#!/usr/bin/env bash

# Evitor resume en el arranque

# sustituimosd quiet por noresume en /etc/default/grub
sed -i 's/quiet/noresume/g' /etc/default/grub

# actualizamos grub
update-grub

exit 0
