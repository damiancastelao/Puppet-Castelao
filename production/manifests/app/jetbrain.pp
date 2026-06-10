##
# Instala por snap los IDE

class app::jetbrain {

  exec { 'instalar_jetbrains_snap':
    command => '/usr/bin/snap install intellij-idea-community --classic && /usr/bin/snap install pycharm-community --classic && /usr/bin/snap install android-studio --classic',
    unless  => '/usr/bin/snap list | /bin/grep -q "intellij-idea-community" && /usr/bin/snap list | /bin/grep -q "pycharm-community" && /usr/bin/snap list | /bin/grep -q "android-studio"',
    require => Service['snapd'],
  }
}