##
# Instala Packet Tracer desde un paquete .deb descargado.
# Ajustar la URL al repositorio local antes de usarlo en produccion.
class packettracer_package {
  $deb_path = '/tmp/packettracer_8.2.1_amd64.deb'
  # TODO Actualizar esta URL a la ubicación correcta en tu servidor local
  $deb_url  = 'http://tu-servidor-local/packettracer_8.2.1_amd64.deb'

  file { $deb_path:
    ensure => present,
    source => $deb_url,
    mode   => '0644',
  }

  package { 'packettracer':
    ensure   => installed,
    provider => 'dpkg',
    source   => $deb_path,
    require  => File[$deb_path],
  }
}