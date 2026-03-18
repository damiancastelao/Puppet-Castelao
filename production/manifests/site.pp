# para hacer pruebas en algun nodo
# en el nodo ejecutamos: puppet agent --test

# Configuracion comun para todos los equipos gestionados.
# Esta clase aplica base comun, paquetes generales y Docker en todos los nodos.
# Esta clase solo aplica base comun y permite etiquetar el rol en el MOTD.

class site::base(
  String $rol = 'equipo',
) {
  # paquetes basicos por apt
  include app::paquetes_apt

  # mensaje del dia
  include perfil_aula::motd_castelao_color

}

# Nodo especifico (a07eq07)
# Excepcion puntual para pruebas en aula 07.
node 'a07eq07' {
  class { 'site::base':
    rol => 'equipo',
  }
  include smr
}


# Nodo especifico (a09eq15)
# Excepcion puntual para pruebas en aula 09.
node 'a09eq15' {
  class { 'site::base':
    rol => 'equipo',
  }
  include usuarios_aula8_9
}

# Nodo para aula 06 y 07
# node /^(a06eq\d{2}|a07eq\d{2})(\..+)?$/ {
#  class { 'site::base':
#    rol => 'equipo',
#  }
#  include usuarios_aula6_7
# }

# Nodo para aula 08 y 09
# node /^(a08eq\d{2}|a09eq\d{2})(\..+)?$/ {
#  class { 'site::base':
#    rol => 'equipo',
#  }
#  include usuarios_aula8_9
# }

# Fallback para cualquier nodo no clasificado.
# Si no coincide ningun bloque anterior, aplica configuracion base de equipo.
node default {
  class { 'site::base':
    rol => 'equipo',
  }
}