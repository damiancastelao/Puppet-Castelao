## usuarios
# usuarios administradores
class usuarios_admin {
  # TODO hacer root
  user { ['informatica', 'root']:
    ensure     => present,
    password   => '$6$b.jE9fTGS5YEvsD3$FTp1/n/XjVhpsmGXVKkXvyV0eVuB1zXgN/9nTHQqQUIsWM3kdvlfeqTtA6JMpVYoQp9BB7fX9nKFEQFaJlhdU0',
    shell      => '/bin/bash',
    comment    => '',
    managehome => true,
    groups     => ['kvm', 'docker', 'sudo'],
  }

  # 2. Configuración de sudo sin contraseña
  file { '/etc/sudoers.d/informatica_nopasswd':
  ensure  => file,
  owner   => 'root',
  group   => 'root',
  mode    => '0440', # Permisos de solo lectura, obligatorio para sudoers
  content => "informatica ALL=(ALL) NOPASSWD: ALL\n",
  require => User['informatica'], # Solo se crea si el usuario existe
  }
}

# Gestiona el usuario comun de las aulas 06 y 07.
class usuarios_aula6_7 {
  user { 'smr26':
    ensure     => present,
    password   => '$1$b315WMYZ$orxZi0hokZR8eoGNVk/yL1', # castelao
    shell      => '/bin/bash',
    comment    => '',
    managehome => true,
    groups     => ['kvm', 'docker'],
  }
}

# Gestiona los usuarios comunes de las aulas 08 y 09.
class usuarios_aula8_9 {
  user { ['dam26', 'asir26']:
    ensure     => present,
    password   => '$1$b315WMYZ$orxZi0hokZR8eoGNVk/yL1', # castelao
    shell      => '/bin/bash',
    comment    => '',
    managehome => true,
    groups     => ['sudo','docker','kvm'],
  }
}

# Usuario invitado
class usuario_invitado_ram {

  group { 'invitado':
    ensure => present,
  }

  user { 'invitado':
    ensure     => present,
    gid        => 'invitado',
    shell      => '/bin/bash',
    managehome => true,
    password   => '$1$b315WMYZ$orxZi0hokZR8eoGNVk/yL1', # castelao [cite: 4, 5]
    comment    => 'invitado',
    require    => Group['invitado'],
  }

  # Aseguramos el punto de montaje físico
  file { '/home/invitado':
    ensure  => directory,
    owner   => 'invitado',
    group   => 'invitado',
    mode    => '0755',
    require => User['invitado'],
  }


  # Script de limpieza (en una ruta que no sea el home para que no se borre a sí mismo)
  cron { 'limpiar_invitado_noche':
  command => 'rm -rf /home/invitado/* /home/invitado/.* 2>/dev/null && cp -r /etc/skel/. /home/invitado/ && chown -R invitado:invitado /home/invitado/',
  user    => 'root',
  hour    => 15, # Se limpia a las 15 de  cada día
  minute  => 0,
}
}