##
# Gestiona paquetes base del sistema para los equipos del aula.
# Elimina paquetes Docker legacy y asegura paquetes requeridos.
class app::paquetes_apt {

  # 1. Paquetes basicos del sistema (recursos nativos)
  $paquetes_fp = [
    'openssh-server',
    'wireshark',
    'git',
    'emacs',
    'virtualbox',
    'net-tools', # Imprescindible para que los alumnos usen ifconfig
    'htop',      # Para que vean el consumo de recursos de sus VMs
    'chrony',    # servidor NTP
    'libfuse2',   # requisito para toolbox de jetbrain
    'snapd',
    'firefox-esr'
  ]

  package { $paquetes_fp:
    ensure => installed,
  }

  # Configurar el archivo sshd_config
  # Usamos 'file_line' para no sobrescribir todo el archivo, solo lo que nos interesa
  file_line { 'permitir_root_ssh':
    path    => '/etc/ssh/sshd_config',
    line    => 'PermitRootLogin yes',
    match   => '^#?PermitRootLogin',
    notify  => Service['ssh'], # Si cambia la línea, reinicia el servicio
    require => Package['openssh-server'],
  }

  # 3. Asegurar que el servicio esté activo
  service { 'ssh':
    ensure => running,
    enable => true,
  }


  # comprobamos que el NTP este arrancado
  service { 'chrony':
    ensure  => running,
    enable  => true,
    require => Package['chrony'],
  }

  # asegurar que snapd esté corriendo
  service { 'snapd':
    ensure  => running,
    enable  => true,
    require => Package['snapd'],
  }

}