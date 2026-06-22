##
# Gestiona el archivo /etc/apt/sources.list para Debian 12 (Bookworm)
# Asegura consistencia en todos los equipos con Debian 12
#
class debian_sources {

  # Verificar que es Debian 12
  if $facts['os']['name'] != 'Debian' or $facts['os']['release']['major'] != '12' {
    notify { 'debian_sources_warning':
      message => 'Esta clase solo está diseñada para Debian 12. Sistema actual: ' +
                 "${facts['os']['name']} ${facts['os']['release']['full']}",
    }
  }

  # Contenido para sources.list de Debian 12 usando repositorios de uvigo.es
  $debian_sources_content = '# Debian 12 (Bookworm) - Sources list desde uvigo.es
deb https://deb.debian.org/debian bookworm main non-free-firmware
deb-src https://deb.debian.org/debian bookworm main non-free-firmware

deb https://security.debian.org/debian-security bookworm-security main non-free-firmware
deb-src https://security.debian.org/debian-security bookworm-security main non-free-firmware

deb https://deb.debian.org/debian bookworm-updates main non-free-firmware
deb-src https://deb.debian.org/debian bookworm-updates main non-free-firmware
'

  # Sobrescribir /etc/apt/sources.list si es gestionado por apt
  File <| title == 'sources.list' |> {
    content => $debian_sources_content,
  }

}


