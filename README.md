# Puppet Bolt - Documentación Técnica

## Descripción General

Puppet Bolt es una herramienta de automatización remota sin agente que permite ejecutar comandos, scripts y planes en múltiples nodos simultáneamente. A diferencia de Puppet Agent (que requiere un agente en cada nodo), Bolt utiliza SSH/WinRM para comunicarse directamente con los objetivos.

## Requisitos Previos

- **Puppet Bolt instalado**: `puppet-bolt` package
- **Conectividad SSH/WinRM**: aca se usa SSH hacia los nodos
- **Credenciales válidas**: usuario y contraseña configurados en el inventario
- **Nodos alcanzables**: red conectada y configurada correctamente

## Estructura del Proyecto

```
puppet_bolt/
├── bolt-project.yaml          # Configuración del proyecto Bolt
├── inventory.yaml             # Inventario de objetivos (targets)
├── agent-test.sh             # Script ejecutar puppet agent
├── whoami-test.sh            # Script prueba de conectividad
├── ssl-clean.sh              # Script limpiar certificados SSL
└── usuarios-a08-a09.sh       # Script aplicar manifiesto de usuarios
```

## Configuración

### 1. bolt-project.yaml

Define los metadatos y configuración general del proyecto:

```yaml
name: puppet_bolt
```

Parámetros principales:
- `name`: Nombre del proyecto Bolt
- `modulepath`: Ruta a módulos personalizados (opcional)
- `plans`: Directorio con planes (opcional)
- `tasks`: Directorio con tasks (opcional)

### 2. inventory.yaml

Especifica los nodos objetivo y su configuración de transporte:

```yaml
groups:
  - name: aula09                          # Nombre del grupo
    targets:
      - 10.0.9.253                        # Direcciones IP de los nodos
      - 10.0.9.1
      - ...
    config:
      transport: ssh                      # Tipo de transporte (ssh/winrm)
      ssh:
        user: informatica                 # Usuario SSH
        password: "xxxxxxxxx"        # Contraseña SSH
        run-as: root                      # Escalar privilegios a root
        sudo-password: "xxxxxxxx"   # Contraseña para sudo
        host-key-check: false            # No verificar fingerprint SSH
```

**Parámetros SSH importantes:**
- `user`: Usuario que inicia la conexión SSH
- `password`: Contraseña del usuario SSH
- `run-as`: Usuario destino tras escalar (typically `root`)
- `sudo-password`: Contraseña para comando `sudo`
- `host-key-check`: Si es `false`, acepta automaticamente claves SSH desconocidas

## Uso de Bolt

### Sintaxis General

```bash
bolt [comando] [opciones] -t [targets] [argumentos]
```

### Comandos Principales

#### 1. Ejecutar Comandos Remotos

```bash
# En un nodo único
bolt command run 'whoami' -t 10.0.9.15

# En un grupo completo
bolt command run 'uptime' -t aula09

# Con nivel de log
bolt command run 'puppet agent -t' -t aula09 --log-level debug
```

**Opciones útiles:**
- `-t`: Target(s) - nodo/s donde ejecutar (IP, nombre, grupo)
- `--log-level`: Nivel de verbosidad (debug, notice, warn)
- `--concurrency`: Número de conexiones paralelas (default: 100)

#### 2. Ejecutar Scripts

```bash
# Script local en nodo remoto
bolt script run script.sh -t aula09

# Con argumentos
bolt script run script.sh --args 'arg1 arg2' -t 10.0.9.15
```

#### 3. Ejecutar Tareas

```bash
# Tarea definida en Puppet
bolt task run package::linux -t aula09 --params '{"name":"vim"}'
```

#### 4. Aplicar Manifiestos

```bash
# Aplicar código Puppet inline
bolt apply --execute 'include usuarios_aula8_9' -t aula09

# Aplicar archivo de manifiesto
bolt apply site.pp -t aula09
```

### Scripts de Ejemplo en el Proyecto

#### `whoami-test.sh`
Verifica conectividad y el usuario actual:
```bash
bolt command run 'whoami' -t 10.0.9.15
```

#### `ssl-clean.sh`
Limpia certificados SSL de Puppet (útil tras reinstalar agente):
```bash
bolt command run 'puppet ssl clean' -t 10.0.9.22
puppetserver ca revoke --certname 09eq22
```

#### `agent-test.sh`
Ejecuta Puppet Agent con gestión de códigos de salida:
```bash
bolt command run 'puppet agent -t; ec=$?; [ $ec -eq 0 ] || [ $ec -eq 2 ] && exit 0 || exit $ec' \
  --log-level debug -t 10.0.9.15
```

**Lógica:**
- `puppet agent -t`: Ejecuta Puppet en el nodo
- Captura código salida en `$ec`
- Exitcode 0: éxito
- Exitcode 2: cambios aplicados (considerado exitoso en Puppet)
- Otros: error

#### `usuarios-a08-a09.sh`
Aplica manifiesto de usuarios usando Bolt:
```bash
bolt apply --execute "
$(cat /etc/puppet/code/environments/production/manifests/usuarios.pp)
include usuarios_aula8_9
" -t 10.0.9.15 --log-level debug
```

## Casos de Uso Comunes

### Aplicar Configuración a Múltiples Nodos

```bash
# Todos los pc del aula 09
bolt apply site.pp -t aula09

# Con control de concurrencia
bolt apply site.pp -t aula09 --concurrency 5
```

### Obtener Información de Sistema

```bash
# Kernel version
bolt command run 'uname -r' -t aula09

# Espacio en disco
bolt command run 'df -h' -t aula09

# Procesos Puppet
bolt command run 'ps aux | grep puppet' -t aula09
```

### Gestión de Paquetes

```bash
# Instalar paquete
bolt command run 'apt-get install -y vim' -t aula09

# Actualizar sistema
bolt command run 'apt-get update && apt-get upgrade -y' -t aula09
```

### Resetear Nodos

```bash
# Limpiar SSL y reintentar
bolt command run 'puppet ssl clean && systemctl restart puppet' -t 10.0.9.15
```

## Opciones Avanzadas

### Autenticación

**Variables de entorno:**
```bash
export BOLT_SSH_USER=informatica
export BOLT_SSH_PASSWORD=Castelao2025.
export BOLT_SUDO_PASSWORD=Castelao2025.
```

**Archivo sudoers sin contraseña** (en los nodos):
```sudoers
informatica ALL=(ALL) NOPASSWD:ALL
```

### Paralelización

```bash
# Ejecutar en 10 nodos simultáneamente
bolt command run 'puppet agent -t' -t aula09 --concurrency 10
```

### Filtrado de Targets

```bash
# Excluir nodos específicos
bolt command run 'whoami' -t 'aula09,!10.0.9.5,!10.0.9.10'

# Rango de IPs
bolt command run 'whoami' -t '10.0.9.1-10.0.9.15'
```

## Troubleshooting

### Error: "Could not connect to 10.0.9.X"

**Causas:**
1. Host no reachable
2. SSH no disponible
3. Credenciales incorrectas
4. host-key-check en true y clave no en known_hosts

**Soluciones:**
```bash
# Verificar conectividad
ssh -v informatica@10.0.9.15

# Limpiar host key
ssh-keygen -f ~/.ssh/known_hosts -R 10.0.9.15

# Usar host-key-check: false en inventory.yaml
```

### Error: "sudo: password is required"

Verificar en inventory.yaml:
- `sudo-password` está definido
- Usuario tiene permisos sudo
- No hay NOPASSWD en sudoers conflictante

### Error: "Could not find inventory file"

Estar en directorio del proyecto Bolt o especificar ruta:
```bash
bolt command run 'whoami' -t aula09 --inventory inventory.yaml
```

### Conectar SSH Sin Contraseña

Usar SSH keys en lugar de contraseña:
```yaml
ssh:
  user: informatica
  private-key-path: ~/.ssh/id_rsa
  host-key-check: false
```

## Mejores Prácticas

1. **Usar grupos lógicos** en inventory.yaml para organizar nodos
2. **Limitar concurrencia** en primeras ejecuciones (`--concurrency 1-5`)
3. **Usar `--log-level debug`** para troubleshooting
4. **Testear en nodo único** antes de aplicar a todo el grupo
5. **Versionar inventory.yaml** con cuidado (contiene contraseñas)
6. **Usar SSH keys** en lugar de contraseñas en producción
7. **Documentar planes** usando comentarios en YAML

## Referencias

- [Puppet Bolt Documentation](https://puppet.com/docs/bolt/latest/bolt.html)
- [Inventory Documentation](https://puppet.com/docs/bolt/latest/inventory_files.html)
- [SSH Configuration](https://puppet.com/docs/bolt/latest/transports_reference.html#ssh)

## Autor

Configuración técnica para administración remota de aula 09 y 08
