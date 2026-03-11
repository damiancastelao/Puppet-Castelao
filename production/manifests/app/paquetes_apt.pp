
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
    'chrony'     # servidor NTP
  ]

  package { $paquetes_fp:
    ensure => installed,
  }

  # comprobamos que el NTP este arrancado
  service { 'chrony':
    ensure  => running,
    enable  => true,
    require => Package['chrony'],
  }

}