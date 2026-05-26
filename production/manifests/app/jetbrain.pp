##
# Instala por snap los IDE

class app::jetbrain {

  service { 'snapd':
    ensure  => running,
    enable  => true,
    require => Package['snapd'],
  }

  exec { 'instalar_jetbrains_snap':
    command => '/usr/bin/snap install intellij-idea-community --classic && /usr/bin/snap install pycharm-community --classic',
    unless  => '/usr/bin/snap list | /bin/grep -q "intellij-idea-community" && /usr/bin/snap list | /bin/grep -q "pycharm-community"',
    require => Service['snapd'],
  }
}