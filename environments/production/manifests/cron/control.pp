##
# Gestiona sources.list y programa actualizaciones periodicas de APT.
class apt_control {

  # 1. Definimos el contenido del sources.list
  # Es mejor usar un archivo guardado en el servidor (puppet:///modules/...)
  file { '/etc/apt/sources.list':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => "
# Repositorios Oficiales Debian 12 (Bookworm)
deb http://deb.debian.org/debian/ bookworm main non-free-firmware
deb-src http://deb.debian.org/debian/ bookworm main non-free-firmware

deb http://security.debian.org/debian-security bookworm-security main non-free-firmware
deb-src http://security.debian.org/debian-security bookworm-security main non-free-firmware

deb http://deb.debian.org/debian/ bookworm-updates main non-free-firmware
deb-src http://deb.debian.org/debian/ bookworm-updates main non-free-firmware
",
    notify  => Exec['apt-update-force'], # Si el archivo cambia, actualiza inmediatamente
  }

  # 2. El comando de actualización
  exec { 'apt-update-force':
    command     => '/usr/bin/apt-get update',
    refreshonly => true, # Solo se ejecuta si el archivo sources.list cambia
  }

  # 3. Tarea programada cada 12 horas
  cron { 'update-cada-12h':
    ensure  => present,
    command => '/usr/bin/apt-get update',
    user    => 'root',
    hour    => ['0'], # Se ejecuta a las 00:00
    minute  => '0',
  }
}