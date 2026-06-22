##
# Habilita servidor NFS y exporta el recurso compartido para el aula.
class nfsserver {

  class { 'nfs':
    server_enabled => true,
  }
  nfs::server::export { '/opt/compartida':
    ensure  => 'present',
    clients => '10.0.0.0/16(ro,insecure,async,no_root_squash)'
  }

}