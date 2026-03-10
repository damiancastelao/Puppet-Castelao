define equipos::aula($entries = {}) {
  class { 'hosts':
    one_primary_ipv4 => false,
    one_primary_ipv6 => false,
    entries => $entries,
  }
}

class equipos {
  # Aula 06: red 10.0.6.0/24 (añadir hosts aquí)
  equipos::aula { 'aula06':
    entries => {},
  }

  # Aula 07: red 10.0.7.0/24
  equipos::aula { 'aula07':
    entries => {
      '10.0.7.50' => ['a07portprofe'],
      '10.0.7.7' => ['a07eq07'],
    },
  }

  # Aula 08: red 10.0.8.0/24 (añadir hosts aquí)
  equipos::aula { 'aula08':
    entries => {},
  }
}