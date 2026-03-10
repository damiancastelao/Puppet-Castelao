# actualizamos/upgrade diariamente

class remove_package {
  # Remove legacy Docker packages from Debian repos.
  package { ['docker-engine', 'docker.io', 'containerd', 'runc']:
    ensure => absent,
  }
}

class vscode_package {
  package { ['ca-certificates', 'gnupg']:
    ensure => installed,
  }

  include apt

  apt::source { 'vscode':
    location     => 'https://packages.microsoft.com/repos/code',
    release      => 'stable',
    repos        => 'main',
    architecture => 'amd64',
    include      => {
      'src' => false,
    },
    key          => {
      'name'   => 'microsoft.asc',
      'source' => 'https://packages.microsoft.com/keys/microsoft.asc',
    },
    require      => [
      Class['apt'],
      Package['ca-certificates'],
      Package['gnupg'],
    ],
  }

  package { 'code':
    ensure  => installed,
    require => Apt::Source['vscode'],
  }
}

class necesarios_package {

  # 1. Paquetes basicos del sistema (recursos nativos)
  $paquetes_fp = [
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

  # 2. Instala Visual Studio Code desde el repo oficial APT.
  include vscode_package

  # 3. Configuracion de Docker usando el modulo.
  class { 'docker':
    docker_users => ['smr'], # Anadimos al usuario que creamos antes
  }

}