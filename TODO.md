# TODO - Mejoras del Contexto de Ejecucion

Lista de mejoras priorizadas para hacer este proyecto mas seguro, mantenible y robusto.

---

## Alta Prioridad (Seguridad)

### 1. Eliminar credenciales en texto plano del inventario

**Problema actual:** `inventory.yaml` contiene usuario, password SSH y sudo-password en texto claro.

**Solucion: Autenticacion por clave SSH**

```bash
# 1. Generar par de claves en el servidor de control
ssh-keygen -t ed25519 -C "bolt-aula09" -f ~/.ssh/bolt_aula09

# 2. Distribuir la clave publica a todos los nodos
bolt command run 'mkdir -p ~/.ssh && chmod 700 ~/.ssh' -t aula09
bolt file upload ~/.ssh/bolt_aula09.pub /tmp/bolt.pub -t aula09
bolt command run 'cat /tmp/bolt.pub >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys' -t aula09
```

**`inventory.yaml` resultante:**
```yaml
groups:
  - name: aula09
    config:
      transport: ssh
      ssh:
        user: informatica
        private-key: ~/.ssh/bolt_aula09
        run-as: root
        host-key-check: true   # ver tarea 2
```

### 2. Activar verificacion de host key SSH

**Problema actual:** `host-key-check: false` acepta cualquier host sin verificar, vulnerable a MITM.

**Solucion:** Poblar `known_hosts` una sola vez tras la instalacion de cada nodo y activar la verificacion.

```bash
# Escanear y guardar las claves de todos los nodos
ssh-keyscan -H 10.0.9.{1..29} >> ~/.ssh/known_hosts
ssh-keyscan -H 10.0.9.253 >> ~/.ssh/known_hosts
```

Luego en `inventory.yaml`: cambiar `host-key-check: false` → `host-key-check: true`.

### 3. Sudoers sin password para el usuario bolt

**Problema actual:** La sudo-password queda registrada en logs y en el inventario.

**Solucion:** Crear una regla sudoers restringida en los nodos (solo los comandos necesarios):

```bash
# /etc/sudoers.d/bolt  (en cada nodo)
informatica ALL=(root) NOPASSWD: /usr/bin/puppet, /usr/bin/apt-get, /bin/systemctl
```

Asi se puede eliminar `sudo-password` del inventario por completo.

---

## Media Prioridad (Estructura y Mantenibilidad)

### 4. Convertir los scripts Bash en Planes Bolt

**Problema actual:** La logica de orquestacion esta en scripts Bash sueltos, sin manejo de errores consistente ni idempotencia.

**Solucion:** Migrar a planes Bolt YAML o Puppet en `plans/`:

```
plans/
├── aula09/
│   ├── agent_run.yaml        # Reemplaza agent-test.sh
│   ├── bootstrap.yaml        # Reemplaza config-inicial.sh
│   ├── ssl_clean.yaml        # Reemplaza ssl-clean.sh
│   ├── install_puppet.yaml   # Reemplaza install-puppet.sh
│   └── apply_usuarios.yaml   # Reemplaza usuarios-a08-a09.sh
```

Ejemplo `plans/aula09/agent_run.yaml`:
```yaml
parameters:
  targets:
    type: TargetSpec
  tag:
    type: Optional[String]
    default: ~

steps:
  - command: "puppet agent -t{{ tag | ternary(' --tags ' + tag, '') }}; ec=$?; [ $ec -eq 0 ] || [ $ec -eq 2 ] && exit 0 || exit $ec"
    targets: $targets
    description: "Ejecutar puppet agent"
```

### 5. Separar grupos por aula en el inventario

**Problema actual:** Solo existe el grupo `aula09`, pero el proyecto gestiona tambien aula08.

**Solucion:**
```yaml
groups:
  - name: aula08
    targets:
      - 10.0.8.1
      # ...
  - name: aula09
    targets:
      - 10.0.9.1
      # ...
  - name: aulas        # grupo padre para operar en ambas a la vez
    groups:
      - aula08
      - aula09
```

### 6. Anadir nombres de host a los targets

Usar aliases descriptivos en lugar de IPs puras para mejorar la legibilidad de los logs:

```yaml
targets:
  - uri: 10.0.9.1
    alias: a09-pc01
  - uri: 10.0.9.2
    alias: a09-pc02
```

---

## Baja Prioridad (Operaciones y Buenas Practicas)

### 7. Anadir `.gitignore` para archivos sensibles y de runtime

```gitignore
# Credenciales y claves
*.pem
*.key
id_*
!id_*.pub

# Archivos de runtime de Bolt
.rerun.json
bolt-debug.log

# Secretos de entorno
.env
bolt-secrets.yaml
```

### 8. Externalizar secretos con `bolt-secrets` o variables de entorno

Como alternativa a las claves SSH, si se necesita mantener autenticacion por password, usar variables de entorno en lugar de texto plano en el inventario:

```yaml
# inventory.yaml
ssh:
  user: "${env:BOLT_USER}"
  password: "${env:BOLT_PASSWORD}"
  sudo-password: "${env:BOLT_SUDO_PASSWORD}"
```

```bash
# .env (no versionado) o en el perfil del sistema
export BOLT_USER=informatica
export BOLT_PASSWORD=...
export BOLT_SUDO_PASSWORD=...
```

### 9. Documentar el contexto de ejecucion de cada script

Aclarar explicitamente en cada script donde debe ejecutarse:

```bash
#!/bin/bash
# EJECUCION: Servidor de control (este equipo)
# AFECTA:    Nodos del grupo aula09
```

```bash
#!/bin/bash
# EJECUCION: Puppet Server (puppet.local)
# AFECTA:    Certificado del nodo $1
```

### 10. Anadir comprobacion de conectividad previa

Antes de ejecutar operaciones largas, verificar que los nodos estan accesibles:

```bash
# Comprobar nodos activos antes de aplicar cambios
bolt command run 'echo OK' -t aula09 --concurrency 30 2>/dev/null | grep -v OK
```

---

## Resumen de Prioridades

| # | Tarea | Impacto | Esfuerzo |
|---|-------|---------|----------|
| 1 | Clave SSH en lugar de password | Seguridad critica | Bajo |
| 2 | Activar host-key-check | Seguridad alta | Bajo |
| 3 | Sudoers sin password restringido | Seguridad alta | Bajo |
| 4 | Migrar scripts a Planes Bolt | Mantenibilidad | Medio |
| 5 | Separar grupos por aula | Organizacion | Bajo |
| 6 | Aliases de host descriptivos | Legibilidad | Bajo |
| 7 | .gitignore para runtime/secretos | Buenas practicas | Minimo |
| 8 | Secretos en variables de entorno | Seguridad media | Bajo |
| 9 | Documentar contexto de ejecucion | Claridad | Minimo |
| 10 | Comprobacion de conectividad previa | Robustez | Bajo |
