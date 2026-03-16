##
# Habilita cliente NFS y aplica montajes declarados con recursos virtuales.
class nfscliente {
  class { '::nfs':
      client_enabled => true,
    }
    Nfs::Client::Mount <<| |>>
}