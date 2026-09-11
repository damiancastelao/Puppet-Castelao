# para hacer pruebas en algun nodo
# en el nodo ejecutamos: puppet agent --test

# Configuracion comun para todos los equipos gestionados.

class site::base( String $rol = 'equipo',) {

  # source list oficial
  include debian_sources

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

# es el servidor de las aulas 9,8,6
 node 'a09profe253' {

  # habilitamos el servidor de nfs
  # solo en el servidor
  include nfsserver

  class { 'site::base':
    rol => 'equipo',
  }
}

# es el servidor de las aulas 7
 node 'a07profe253' {

  # habilitamos el servidor de nfs
  # solo en el servidor
  include nfsserver

  class { 'site::base':
    rol => 'equipo',
  }
}

# pruebas en aula 09.
node 'a09eq01' {

  # montamos carpetas compartidas
  include nfscliente

  class { 'site::base':
    rol => 'equipo',
  }
}

# Nodo para aula 07
node /^(a07eq\d{2})(\..+)?$/ {
  class { 'site::base':
    rol => 'equipo',
  }
  
  # añadimos usuarios segun el año
  # include usuarios_aula6_7
}

# Nodo para aula 06
node /^(a06eq\d{2})(\..+)?$/ {
  class { 'site::base':
    rol => 'equipo',
  }
  
  # añadimos usuarios segun el año
  # include usuarios_aula6_7
}

# Nodo para aula 08 y 09
node /^(a08eq\d{2}|a09eq\d{2})(\..+)?$/ {

  # montamos carpetas compartidas
  include nfscliente

  # configuracion base para todas las aulas
  class { 'site::base':
    rol => 'equipo',
  }
  
  # include usuarios_aula8_9
}

# Fallback para cualquier nodo no clasificado.
# Si no coincide ningun bloque anterior, aplica configuracion base de equipo.
node default {
  # montamos carpetas compartidas
  include nfscliente

  class { 'site::base':
    rol => 'equipo',
  }


}