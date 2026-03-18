##
# Gestiona el usuario comun de las aulas 06 y 07.
class usuarios_aula6_7 {
  user { 'smr':
    ensure     => present,
    password   => '$1$b315WMYZ$orxZi0hokZR8eoGNVk/yL1', # castelao
    shell      => '/bin/bash',
    comment    => '',
    managehome => true,
    groups     => ['docker','kvm'],
  }
}

##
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

