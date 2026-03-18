# !/bin/bash

# Aplica el manifiesto de Puppet para configurar los usuarios en el nodo

bolt apply --execute "
$(cat /etc/puppet/code/environments/production/manifests/usuarios.pp)
include usuarios_aula8_9
" -t 10.0.9.15 --log-level debug
