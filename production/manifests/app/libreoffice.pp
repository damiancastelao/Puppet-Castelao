##
# Instala LibreOffice con soporte base y en idioma español
class app::libreoffice {

  # 1. Instalamos el metapaquete de LibreOffice
  package { 'libreoffice':
    ensure => installed,
  }

  # 2. Instalamos el módulo base de LibreOffice (base de datos)
  package { 'libreoffice-base':
    ensure  => installed,
    require => Package['libreoffice'],
  }

  # 3. Instalamos los paquetes de idioma español
  package { 'libreoffice-l10n-es':
    ensure  => installed,
    require => Package['libreoffice'],
  }

  # 4. Instalamos la ayuda en español (opcional pero recomendado)
  package { 'libreoffice-help-es':
    ensure  => installed,
    require => Package['libreoffice'],
  }

}
