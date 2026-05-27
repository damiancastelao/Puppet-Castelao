## TODO
# Descarga e instala Unity Hub en formato AppImage.
class unity_appimage {
  $appimage_path = '/opt/UnityHub.AppImage'
  $appimage_url  = 'http://tu-servidor-local/UnityHub.AppImage'

  file { $appimage_path:
    ensure => present,
    source => $appimage_url,
    mode   => '0755',
  }
}

##
# Instala Unity Editor 2022 desde paquete .deb.
class unity_editor_2022 {
  $deb_path = '/tmp/UnityEditor-2022.deb'
  $deb_url  = 'http://tu-servidor-local/UnityEditor-2022.deb'

  file { $deb_path:
    ensure => present,
    source => $deb_url,
    mode   => '0644',
  }

  package { 'unity-editor-2022':
    ensure   => installed,
    provider => 'dpkg',
    source   => $deb_path,
    require  => File[$deb_path],
  }
}