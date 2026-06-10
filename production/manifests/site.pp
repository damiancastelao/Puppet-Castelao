# para hacer pruebas en algun nodo
# en el nodo ejecutamos: puppet agent --test

# Configuracion comun para todos los equipos gestionados.

class site::base( String $rol = 'equipo',) {
  # paquetes basicos
  include app::paquetes_apt
  include app::escritorio_kde
  include app::docker_oficial
  include app::code
  include app::jetbrain
  include app::virtualbox
  include app::libreoffice

  # usuarios para todos 
  include usuarios_admin
  include usuario_invitado_ram

  # mensaje del dia
  include perfil_aula::motd_castelao_color
}

# equipo del profesor aula 09-08
node 'a09profe253','a08profe253', 'a07profe253', 'a06profe253' {
  class { 'site::base':
    rol => 'equipo',
  }

  include app::packettracer
}

# pruebas en aula 07
# node 'a07eq27' {
#}

# pruebas en aula 09.
# node 'a09eq08' {
#}

# Nodo para aula 07
node /^(a07eq\d{2})(\..+)?$/ {
  class { 'site::base':
    rol => 'equipo',
  }
  
  # añadimos usuarios segun el año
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