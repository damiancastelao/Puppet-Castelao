# para hacer pruebas en algun nodo
# en el nodo ejecutamos: puppet agent --test

# Configuracion comun para todos los equipos gestionados.

class site::base( String $rol = 'equipo',) {
  # paquetes basicos
  include app::paquetes_apt
  include app::escritorio_kde
  include app::docker_oficial

  # usuarios administradores 
  include usuarios_admin

  # mensaje del dia
  include perfil_aula::motd_castelao_color
}

# equipo del profesor aula 09-08
node 'a09profe253','a08profe253', 'a07profe253' {
  class { 'site::base':
    rol => 'equipo',
  }
  include app::docker_oficial
  include app::code

}

# Excepcion puntual para pruebas en aula 07.
node 'a07eq26' {
  class { 'site::base':
    rol => 'equipo',
  }
  include app::docker_oficial
  include usuarios_aula6_7
  include usuarios_admin

}

# Excepcion puntual para pruebas en aula 09.
node 'a09eq08' {
  class { 'site::base':
    rol => 'equipo',
  }
  include app::docker_oficial
  include app::code
  include usuarios_aula8_9
}

# Nodo para aula 06 y 07
# node /^(a06eq\d{2}|a07eq\d{2})(\..+)?$/ {
# class { 'site::base':
#    rol => 'equipo',
#  }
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