# para hacer pruebas en algun nodo
# en el nodo ejecutamos: puppet agent --test

# Configuracion comun para todos los equipos gestionados.
# Esta clase aplica base comun, paquetes generales y Docker en todos los nodos.
# Esta clase solo aplica base comun y permite etiquetar el rol en el MOTD.
class site::base(
  String $rol = 'equipo',
) {
  include remove_package
  include necesarios_package

  package { 'chrony':
    ensure => installed,
  }

  service { 'chrony':
    ensure  => running,
    enable  => true,
    require => Package['chrony'],
  }

  file { '/etc/motd':
    ensure  => file,
    content => "Managed by Puppet. Do not edit manually.\nEquipo: ${::fqdn}\nRol: ${rol}\n",
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
  }
}

# Precedencia de nodos en este fichero:
# 1) nodo especifico (a07eq07), 2) regex de rol, 3) default.
# Excepcion puntual para pruebas en aula 07.
node 'a07eq07' {
  class { 'site::base':
    rol => 'equipo',
  }

  include test_w
  include smr
  include apt_control
}

# Nodo para aula 06 y 07
node /^(a06eq\d{2}|a07eq\d{2})(\..+)?$/ {
  class { 'site::base':
    rol => 'equipo',
  }
  include usuarios_aula6_7
}

# Nodo para aula 08 y 09
node /^(a08eq\d{2}|a09eq\d{2})(\..+)?$/ {
  class { 'site::base':
    rol => 'equipo',
  }
  include usuarios_aula8_9
}

# Fallback para cualquier nodo no clasificado.
# Si no coincide ningun bloque anterior, aplica configuracion base de equipo.
node default {
  class { 'site::base':
    rol => 'equipo',
  }
}