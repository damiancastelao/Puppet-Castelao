class app::docker_oficial {

  # 1. Aseguramos que existan las carpetas necesarias
  file { '/etc/apt/keyrings':
    ensure => directory,
    mode   => '0755',
  }

  # 2. Instalamos los paquetes previos (ca-certificates y curl)
  package { ['ca-certificates', 'curl']:
    ensure => installed,
  }

  # 3. Descargamos la llave GPG (Equivalente al comando curl)
  exec { 'descargar_llave_docker':
    command => '/usr/bin/curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc',
    creates => '/etc/apt/keyrings/docker.asc', # Solo se ejecuta si no existe
    require => [File['/etc/apt/keyrings'], Package['curl']],
  }

  # Aseguramos permisos de lectura para la llave
  file { '/etc/apt/keyrings/docker.asc':
    ensure  => file,
    mode    => '0644',
    require => Exec['descargar_llave_docker'],
  }

  # 4. Creamos el archivo de repositorio (Formato DEB822, el nuevo de Debian 12)
  # Usamos inline_template para sacar el nombre de la versión (bookworm) automáticamente
  file { '/etc/apt/sources.list.d/docker.sources':
    ensure  => file,
    content => "Types: deb\nURIs: https://download.docker.com/linux/debian\nSuites: ${facts['os']['distro']['codename']}\nComponents: stable\nSigned-By: /etc/apt/keyrings/docker.asc\n",
    notify  => Exec['apt_update_docker'], # Si el archivo cambia, actualiza apt
  }

  # 5. Forzamos el apt update si el repo cambia
  exec { 'apt_update_docker':
    command     => '/usr/bin/apt update',
    refreshonly => true,
  }

  # 6. Finalmente instalamos Docker Engine
  package { ['docker-ce', 'docker-ce-cli', 'containerd.io', 'docker-buildx-plugin', 'docker-compose-plugin']:
    ensure  => installed,
    require => [File['/etc/apt/sources.list.d/docker.sources'], Exec['apt_update_docker']],
  }
}