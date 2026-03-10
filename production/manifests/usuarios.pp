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

class usuarios_aula8_9 {
  user { ['dam', 'asir']:
    ensure     => present,
    password   => '$1$b315WMYZ$orxZi0hokZR8eoGNVk/yL1', # castelao
    shell      => '/bin/bash',
    comment    => '',
    managehome => true,
    groups     => ['sudo','docker','kvm'],
  }
}

