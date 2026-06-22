##
# Habilita cliente NFS en equipos que necesitan acceso a /opt/compartida
class nfscliente {

  class { 'nfs':
    client_enabled => true,
  }

  nfs::client::mount { '/opt/compartida':
    ensure  => 'mounted',
    server  => '10.0.9.253',
    share   => '/opt/compartida',
    mount   => '/opt/compartida',
  }

}