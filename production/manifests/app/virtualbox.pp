##
# Instala VirtualBox desde el repositorio oficial de Oracle en Debian 12
class app::virtualbox {
  # 1. Instalar dependencias previas
  package { []:
    ensure => installed,
  }

  # 2. Añadir la clave GPG de Oracle
  exec { 'importar_clave_virtualbox':
    command => '/usr/bin/wget -qO- https://www.virtualbox.org/download/oracle_vbox_2016.asc | gpg --dearmor -o /usr/share/keyrings/oracle-virtualbox-archive-keyring.gpg',
    creates => '/usr/share/keyrings/oracle-virtualbox-archive-keyring.gpg',
    require => Package['wget'],
  }

  # 3. Añadir el repositorio oficial de VirtualBox para Debian 12 (bookworm)
  file { '/etc/apt/sources.list.d/virtualbox.list':
    ensure  => file,
    content => "deb [arch=amd64 signed-by=/usr/share/keyrings/oracle-virtualbox-archive-keyring.gpg] https://download.virtualbox.org/virtualbox/debian bookworm contrib",
    require => Exec['importar_clave_virtualbox'],
    notify  => Exec['apt_update_virtualbox'],
  }

  # 4. Actualizar apt si cambia el repo
  exec { 'apt_update_virtualbox':
    command     => '/usr/bin/apt-get update',
    refreshonly => true,
  }

  # 5. Instalar VirtualBox
  package { 'virtualbox-7.0':
    ensure  => installed,
    require => [File['/etc/apt/sources.list.d/virtualbox.list'], Exec['apt_update_virtualbox']],
  }
}
