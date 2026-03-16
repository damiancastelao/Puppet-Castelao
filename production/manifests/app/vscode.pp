# TODO falta comprobación de que funcione

##
# Configura el repositorio oficial de VS Code e instala el paquete code.
class vscode_package {
  file { '/etc/apt/sources.list.d/vscode.sources':
    ensure => absent,
  }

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
      File['/etc/apt/sources.list.d/vscode.sources'],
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