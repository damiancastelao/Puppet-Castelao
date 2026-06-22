# Puppet Aulas Informaticas (Debian 12)

![Puppet](https://img.shields.io/badge/Puppet-8.x-FFAE1A?logo=puppet&logoColor=white)
![Debian](https://img.shields.io/badge/Debian-12-A81D33?logo=debian&logoColor=white)
![Environment](https://img.shields.io/badge/Environment-production-2EA44F)
![Gitflow](https://img.shields.io/badge/Branching-gitflow-1f6feb)
![Versioning](https://img.shields.io/badge/Versioning-SemVer-6f42c1)

Repositorio de infraestructura como codigo para la gestion de aulas informaticas con Puppet.
Incluye manifiestos para nodos de alumnado y profesorado, paquetes, usuarios y ficheros de configuracion.

> [!IMPORTANT]
> Mantener siempre nombres de host en minusculas y consistentes con los patrones del entorno.

## Objetivo

- Gestion centralizada de equipos Debian 12 en aulas.
- Aplicar configuracion base comun y diferencias por rol (profesorado vs alumnado).
- Facilitar operacion diaria con validaciones rapidas de sintaxis y lint.

## Estructura del proyecto

```text
production/
  manifests/
    site.pp
    equipos.pp
    paquetes.pp
    usuarios.pp
    ficheros.pp
.github/
  scripts/
    test.sh
    validate-syntax.sh
    lint-puppet.sh
```

## Convenciones clave

### Ramas y versiones

- Gitflow:
  - `release/x.y`
  - `develop`
  - `feature/nombre-descriptivo`
  - `hotfix/nombre-descriptivo`
- Versionado SemVer: `MAJOR.MINOR.PATCH`.

### Nombres de host

Patrones usados en `production/manifests/site.pp` y `production/manifests/equipos.pp`:

- Profesorado: `aNNprofe253` (ejemplo: `a09profe253`).
- Alumnado: `aNNeqMM` (ejemplo: `a09eq07`).
- Tambien se aceptan `certname` con dominio: `a09eq07.aula.local`.

## Arranque

Instalado con `apt install puppetserver`

### Master (referencia actual)

- IP: `10.0.9.253`
- Nombre: `aula09-profesor`
- Entorno Puppet: `/etc/puppet/code/environments/production`

Ejemplo de `/etc/hosts`:

```text
10.0.9.253  aula09-profesor puppet
```

Iniciar servicio:

```bash
systemctl start puppetserver
```

### Agente

Solicitar certificado desde el agente:

```bash
puppet agent -t --server aula09-profesor
```

Revisar y firmar en master:

```bash
puppetserver ca list
puppetserver ca sign --certname <nombre_agente>
```

Revokar

```bash
puppetserver ca revoke --certname <nombre_agente>

puppetserver ca clean --certname <nombre_agente>
```

## Instalacion de PacketTracer

### Estrategia

La clase `app::packettracer` instala PacketTracer desde un archivo `.deb` que debe estar disponible en los equipos en `/opt/files/`.

### Pasos

1. **Asegurar que el archivo está disponible en `/opt/files/`** de cada equipo:
   - Opción A: Carpeta NFS compartida
   - Opción B: Carpeta SMB/CIFS compartida
   - Opción C: Distribuir manualmente
   - Opción D: Usar Bolt si es necesario

2. **Ejecutar Puppet**:
   La clase `app::packettracer` verificará:
   - Si el `.deb` existe en `/opt/files/`
   - Si no existe, mostrará: `ADVERTENCIA: /opt/files/CiscoPacketTracer_900_Ubuntu_64bit.deb no encontrado`
   - Si existe, lo instala con `gdebi` y muestra: `PacketTracer instalado correctamente. Ejecutable: /usr/local/bin/packettracer`

### Avisos de estado

- **No disponible**: `ADVERTENCIA: /opt/files/CiscoPacketTracer_900_Ubuntu_64bit.deb no encontrado`
- **Instalado**: `PacketTracer instalado correctamente. Ejecutable: /usr/local/bin/packettracer`

### Ubicacion del ejecutable

Una vez instalado, PacketTracer estará disponible en:

```bash
/usr/local/bin/packettracer
```

## Configuracion de servidor NFS

### Compartir archivos entre equipos

La configuración NFS permite compartir carpetas entre el servidor (profesorado) y clientes (alumnado).

### Clases involucradas

- **Servidor**: `nfsserver` - Configura servidor NFS y exporta `/opt/compartida`
- **Cliente**: `nfscliente` - Monta `/opt/compartida` desde el servidor

### Servidor NFS

Incluida automáticamente en nodos profesorado (`aNNprofe253`):

```puppet
# Instalación automática de nfs-kernel-server
# Configura exportaciones en /etc/exports
# Monta la carpeta en /opt/compartida
```

**Exportaciones configuradas**:
```text
/opt/compartida 10.0.0.0/16(ro,insecure,async,no_root_squash) localhost(ro)
```

- `10.0.0.0/16`: Acceso de lectura para toda la red
- `ro`: Montaje de solo lectura
- `insecure`: Permite puertos no reservados
- `async`: Mejor rendimiento
- `no_root_squash`: Preserva UID de root

### Cliente NFS

Incluida automáticamente en nodos alumnado (`aNNeqMM`):

```bash
# Monta automáticamente /opt/compartida
# Desde servidor: 10.0.9.253:/opt/compartida
```

**Punto de montaje**: `/opt/compartida`

### Uso

1. Copiar archivos en `/opt/compartida` del servidor
2. Aparecerán automáticamente en `/opt/compartida` de los clientes
3. Los clientes pueden leerlos (solo lectura)

### Verificación

En cliente:

```bash
mount | grep compartida
ls -la /opt/compartida
```

En servidor:

```bash
cat /etc/exports
systemctl status nfs-server
```

> [!WARNING]
> No firmes certificados no identificados. Valida nombre de host, IP y aula antes de aprobar.


## Validacion local

Scripts disponibles en `.github/scripts/`:

- `validate-syntax.sh`: valida sintaxis de `*.pp`.
- `lint-puppet.sh`: ejecuta `puppet-lint`.
- `test.sh`: orquesta sintaxis + lint.

Ejecutar validaciones:

```bash
bash .github/scripts/test.sh
```

Dependencias recomendadas:

```bash
puppet --version
puppet-lint --version
```

## Modulos Puppet

```bash
puppet module install puppetlabs-apt
puppet module install puppetlabs-docker
puppet module install puppet-unattended_upgrades
puppet module install puppetlabs-motd
puppet module install puppetlabs-ntp
puppet module install puppet-nfs --version 4.0.1
apt install puppet-lint
```

## Operacion y troubleshooting rapido

- Si un nodo no entra por regex, revisar su `certname` real y el patron en `production/manifests/site.pp`.
- Si falla una clase incluida, confirmar que el manifiesto/clase existe y coincide el nombre.
- Si cambian patrones de naming, actualizar `production/manifests/equipos.pp` y `production/manifests/site.pp`, y luego probar con `test.sh`.
- El server no encuentra la ruta del ssl al ejecutar `ca list` entonces hay que darsela

fichero de configuración `/etc/puppet/puppet.conf`

```
   [main]
    ssldir = /var/lib/puppetserver/ssl # $vardir/ssl
```

---
---

# [Bolt](https://github.com/damiancastelao/Puppet-Castelao/tree/bolt) 