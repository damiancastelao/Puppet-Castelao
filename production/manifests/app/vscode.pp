##
# Configura el repositorio oficial de VS Code e instala el paquete code.

class app::code{

  # 1. Limpieza: Si existía un archivo antiguo de fuentes, lo quitamos
  file { '/etc/apt/sources.list.d/vscode.sources':
    ensure => absent,
  }

  # 2. Requisitos: Instalamos gnupg (ca-certificates y curl ya están gestionados por docker.pp)
  package { 'gnupg':
    ensure => installed,
  }

  # 3. Incluimos el módulo APT para que gestione las actualizaciones
  include apt

  # 4. Definimos la fuente oficial de Microsoft
  apt::source { 'vscode':
    location     => 'https://packages.microsoft.com/repos/code',
    release      => 'stable',
    repos        => 'main',
    architecture => 'amd64',
    include      => {
      'src' => false,
    },
    key          => {
      'id'     => 'BC528686B50D79E339D3721CEB3E94ADBE1229CF', # ID de la llave de MS
      'source' => 'https://packages.microsoft.com/keys/microsoft.asc',
    },
    # IMPORTANTE: Forzamos el orden de ejecución
    require      => [
      Package['gnupg'],
      Class['apt'],
    ],
  }

  # 5. Instalación final del paquete 'code'
  # Añadimos un 'notify' para que si el repo cambia, se asegure de estar instalado
  package { 'code':
    ensure  => installed,
    require => [
      Apt::Source['vscode'],
      Exec['apt_update'], # Nos aseguramos de que el update haya terminado
    ],
  }
}