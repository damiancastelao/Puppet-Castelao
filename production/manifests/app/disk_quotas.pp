##
# Habilita quotas de disco para usuarios en el filesystem
# Las quotas limitan el espacio en disco que puede usar cada usuario
class app::disk_quotas {

  # 1. Instalar herramientas de quotas
  package { ['quota', 'quotatool']:
    ensure => installed,
  }

  # 2. Modificar fstab para agregar opción usrquota al filesystem raíz
  # NOTA: Requiere remontaje manual o reinicio para activarse
  file_line { 'agregar_usrquota_en_fstab':
    path    => '/etc/fstab',
    line    => '/dev/sda2       /       ext4    errors=remount-ro,usrquota 0       1',
    match   => '^/dev/sda2',
    require => Package['quota'],
  }

  # 3. Inicializar la base de datos de quotas (se ejecuta después de instalar)
  exec { 'iniciar_quotacheck':
    command => '/usr/sbin/quotacheck -cug -m /',
    unless  => '/usr/bin/test -f /aquota.user && /usr/bin/test -f /aquota.group',
    require => File_line['agregar_usrquota_en_fstab'],
  }

  # 4. Activar el servicio quotaon
  exec { 'activar_quotaon':
    command => '/usr/sbin/quotaon -a',
    unless  => '/usr/sbin/quotaon -p / | /bin/grep -q "active"',
    require => Exec['iniciar_quotacheck'],
  }

  # 5. Asegurar que el servicio de quotas esté activo (si existe)
  service { 'quota':
    ensure  => running,
    enable  => true,
    require => Package['quota'],
  }

}

# NOTA IMPORTANTE: La clase anterior modifica /etc/fstab pero los cambios se aplican en el siguiente reinicio.
# Para aplicar quotas en caliente sin reinicio, necesitarías remontaje:
#   mount -o remount,usrquota /
#
# EJEMPLO DE USO para establecer cuota a un usuario:
# setquota -u usuario 10485760 11534336 0 0 /     # Límite de 10GB soft, 11GB hard
#
# Ver cuota de un usuario:
# quota -u usuario
#
# Ver todas las cuotas:
# repquota /
