##
# Crea un fichero de prueba con la IP de la interfaz wifi.
class test_w {
  file {'/root/example-ip': # tipo de recurso y nombre de fichero
    ensure  => present, # se asegura de que exista
    mode    => '0644',  # permisos del fichero
    content => "Mi direccion wifi: ${facts['networking']['interfaces']['wlo1']['ip']}\n", # ip
  }
}

