# actualizamos/upgrade diariamente

class remove_package {
      # remove a package
      package { ['docker-engine', 'docker.io', 'containerd', 'runc']:
              ensure => 'absent',
          }
}

class snap_package {
      package { ['code','chromium']:
        ensure   => latest,
        provider => snap,
      }
}

class necesarios_package {

  # 1. Paquetes básicos del sistema (recursos nativos)
  $paquetes_fp = [
    'wireshark',
    'git', 
    'emacs', 
    'virtualbox',
    'net-tools', # Imprescindible para que los alumnos usen ifconfig
    'htop'       # Para que vean el consumo de recursos de sus VMs
  ]

  package { $paquetes_fp:
    ensure => installed,
  }

  # 2. Configuración de Docker usando el módulo
  # Nota: Asegúrate de que el nombre del parámetro sea correcto según el módulo instalado
  class { 'docker':
    docker_users => ['smr'], # Añadimos al usuario que creamos antes
  }

}