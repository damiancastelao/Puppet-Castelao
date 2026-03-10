class perfil_aula::motd_castelao_color {

  $frases = [
    '¿Ya has probado a reiniciarlo?',
    'Claramente es un problema de capa 8 (el usuario).',
    'Keep Calm and sudo apt update.',
    'En mi máquina funcionaba...',
    'Un gran poder (root) conlleva una gran responsabilidad.',
    'Menos interfaz gráfica y más terminal.',
    'Configura hoy, duerme mañana. Gracias Puppet.',
    '¿Has hecho ya el backup de hoy?',
    'No hay lugar como 127.0.0.1',
    'Si no está en el log, no ha pasado.'
  ]

  # Elegimos una frase al azar usando Ruby dentro de Puppet
  $frase_del_dia = inline_template("<%= @frases.sample %>")

  $azul     = "\e[1;34m"
  $blanco   = "\e[1;37m"
  $reset    = "\e[0m"
  $subrayado = "\e[4m"

  class { 'motd':
    content => @(END),
${azul}
           @@@@@@@@@@@@@@@@@@@@@
            @@@@@@@@@@@@@@@@@@@@@
             @@@@@@@@@@@@@@@@@@@@@
            @@@@@@@@@@@@@@@@@@@@@       ${blanco}----------------------------------${azul}
           @@@@@@@@@@@@@@@@@@@@@        ${blanco}CPR DANIEL CASTELAO${azul}
                                        ${blanco}Departamento de Informática${azul}
        @@@@@@@@@@@@@@@@@@@@@           ${blanco}----------------------------------${azul}
       @@@@@@@@@@@@@@@@@@@@@
      @@@@@@@@@@@@@@@@@@@@@
       @@@@@@@@@@@@@@@@@@@@@
        @@@@@@@@@@@@@@@@@@@@@
     ${reset}

    ${subrayado}INFORMACIÓN DEL SISTEMA:${reset}
    ${blanco}PC:${reset} %{networking.hostname}
    ${blanco}IP:${reset} %{networking.ip}
    ${blanco}RAM:${reset} %{memory.system.total}
    ${blanco}OS:${reset}  %{os.distro.description} (Debian 12)

    ${blanco}FRASE DEL DÍA:${reset}
    "${frase_del_dia}"
    |END
  }
}