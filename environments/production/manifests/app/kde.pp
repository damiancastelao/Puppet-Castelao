class app::escritorio_kde {

  # 1. Instalamos el metapaquete de KDE
  package { 'kde-standard':
    ensure => installed,
  }

  # 2. Aseguramos que el gestor de inicio de sesión (SDDM) esté instalado
  # SDDM es el que muestra la pantalla de login elegante de KDE
  package { 'sddm':
    ensure => installed,
    require => Package['kde-standard'],
  }


  # 3. Forzamos a que el sistema arranque en modo gráfico (Target 5)
  # Por si los equipos estaban en modo consola (servidor)
  exec { 'set_graphical_target':
    command => '/usr/bin/systemctl set-default graphical.target',
    unless  => '/usr/bin/systemctl get-default | /bin/grep -q graphical.target',
  }

}