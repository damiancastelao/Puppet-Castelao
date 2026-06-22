##
# Instala Packet Tracer desde un paquete .deb copiado por bolt a /tmp
# El archivo debe ser copiado previamente usando bolt
class app::packettracer {
  $deb_path = '/opt/compartida/CiscoPacketTracer_900_Ubuntu_64bit.deb'

  # Instalar gdebi para manejar dependencias automaticamente
  package { 'gdebi-core':
    ensure => installed,
  }

  # Aviso si el .deb no existe en /tmp
  exec { 'aviso_packettracer_no_disponible':
    command   => "/bin/echo 'ADVERTENCIA: ${deb_path} no encontrado'",
    onlyif    => "/bin/test ! -f ${deb_path}",
    logoutput => true,
  }

  # Instalar el paquete con gdebi (solo si el archivo existe)
  exec { 'instalar_packettracer_gdebi':
    command => "/usr/bin/gdebi --non-interactive ${deb_path}",
    unless  => "/bin/test ! -f ${deb_path} || /usr/bin/dpkg -l | /bin/grep -q packettracer",
    require => Package['gdebi-core'],
  }

  # Aviso de instalacion completada
  exec { 'aviso_packettracer_instalado':
    command   => "/bin/echo 'PacketTracer instalado correctamente. Ejecutable: /usr/local/bin/packettracer'",
    onlyif    => "/usr/bin/dpkg -l | /bin/grep -q packettracer",
    logoutput => true,
    require   => Exec['instalar_packettracer_gdebi'],
  }
}