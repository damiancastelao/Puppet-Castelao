
class remove_package {
  # Remove legacy Docker packages from Debian repos.
  package { ['docker-engine', 'docker.io', 'containerd', 'runc']:
    ensure => absent,
  }
}

class necesarios_package {

  # 1. Paquetes basicos del sistema (recursos nativos)
  $paquetes_fp = [
    'docker-ce',
    'wireshark',
    'git',
    'emacs',
    'virtualbox',
    'net-tools', # Imprescindible para que los alumnos usen ifconfig
    'htop',      # Para que vean el consumo de recursos de sus VMs
  ]

  package { $paquetes_fp:
    ensure => installed,
  }

  # 3. Configuracion de Docker usando el modulo.

  service { 'docker':
    ensure  => running,
    enable  => true,
  }

  # Ejemplo: asegurar una imagen
  docker::image { 'hello-world':
    ensure => present,
  }

}