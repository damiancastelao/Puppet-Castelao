/*
 * Puppet manifest para instalar Packet Tracer 8.2.1 en sistemas basados en Debian/Ubuntu.
 * Asegúrate de actualizar la URL del paquete .deb a la ubicación correcta en tu servidor local.
 */

class packettracer_package {
  $deb_path = '/tmp/packettracer_8.2.1_amd64.deb'
  // TODO Actualizar esta URL a la ubicación correcta en tu servidor local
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