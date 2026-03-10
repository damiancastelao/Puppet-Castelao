# para hacer pruebas en algun nodo
# en el nodo ejecutamos: puppet agent --test

node default {
  # Ensure NTP is installed and running
  package { 'chrony':
    ensure => installed,
  }

  service { 'chrony':
    ensure  => running,
    enable  => true,
    require => Package['chrony'],
  }

  # Manage the motd banner
  file { '/etc/motd':
    ensure  => file,
    content => "Managed by Puppet. Do not edit manually.\nEquipo: ${::fqdn}\n",
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
  }
}

node 'a07eq07' {
  include test_w
  include remove_package
  include necesarios_package
  include smr

}