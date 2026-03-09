class test_w {
      file {'/root/example-ip':        # tipo de recurso y nombre de fichero
        ensure  => present,     # se asegura de que exista
        mode    => '0644',      # permisos del fichero
        content => "Mi direccion wifi: ${ipaddress_wlo1}\n",  # ip
	}
}

include test_w

