##
# Crea un fichero de prueba con la IP publica del equipo.
class test {
  file {'/root/example-ip': # tipo de recurso y nombre de fichero
    ensure  => present, # se asegura de que exista
    mode    => '0644',  # permisos del fichero
    content => "Esta es mi direccion publica: ${facts['networking']['interfaces']['enp2s0']['ip']}\n", # direccion publica
  }
}
