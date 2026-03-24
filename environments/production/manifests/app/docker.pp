class app::docker_instalacion {
# 1. Instalamos los paquetes nativos de Debian 12
  package { ['docker.io', 'docker-compose']:
    ensure => installed,
  }

  # 2. Aseguramos que el servicio esté corriendo
  service { 'docker':
    ensure  => running,
    enable  => true,
    require => Package['docker.io'],
  }
}