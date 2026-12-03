# Especificaciones: PoC Oracle Free en GCP

Estado: revisado con las decisiones del 2026-12-03.

## 1. Arquitectura

```
Mac (local)                              GCP: VM Ubuntu
Next.js :3000 -> localhost:1521 ==SSH==> 127.0.0.1:1521 -> contenedor Oracle Free
                                  :22    volumen persistente oradata
Internet ======================> :80/:443 -> Traefik -> whoami
```

## 2. Infraestructura (Terraform)

| Recurso | Valor |
|---|---|
| Proyecto | `codecrypto-ai` |
| Región / zona | `us-central1-a` (Iowa) |
| Máquina | `e2-custom-4-8192` (4 vCPU, 8 GB) |
| Aprovisionamiento | Spot; al ser interrumpida se detiene (`STOP`), no se borra |
| Disco | 50 GB `pd-balanced`, arranque |
| Imagen | `ubuntu-os-cloud/ubuntu-2204-lts` |
| Red | VPC y subred propias |
| IP | Externa estática |
| Firewall | 80 y 443 desde `0.0.0.0/0`; 22 solo desde la IP pública del operador |
| Acceso SSH | Clave ed25519 nueva, dedicada a la PoC |
| Estado | Local (sin backend remoto) |

- Variables: `project_id`, `region`, `zone`, `ssh_public_key_path`, `ssh_allowed_cidr` (IP/32; si cambia, se vuelve a aplicar).
- Salidas: IP externa, usuario SSH y comando del túnel.
- Ansible recibe la IP mediante un inventario generado por Terraform.
- 1521 nunca se abre en el firewall.

### 2.1 VM Spot

- `scheduling`: `provisioning_model = "SPOT"`, `preemptible = true`,
  `automatic_restart = false`, `on_host_maintenance = "TERMINATE"`,
  `instance_termination_action = "STOP"`.
- Google puede interrumpirla en cualquier momento, con unos 30 segundos de aviso.
- Disco, datos e IP estática se conservan. No vuelve a arrancar sola; para reanudar:
  `gcloud compute instances start <vm> --zone us-central1-a --project codecrypto-ai`.
- Al arrancar, Docker levanta los contenedores (`restart: unless-stopped`). Hay que reabrir el túnel.
- Compose usa `stop_grace_period: 30s` en Oracle; un corte puede forzar recuperación al arrancar.
- La app debe mostrar un error claro si la base de datos no está disponible.
- Si no hay capacidad Spot en la zona, se cambia la variable `zone` (b, c o f).

## 3. Configuración (Ansible)

1. Paquetes base, 4 GB de swap, actualizaciones de seguridad.
2. SSH solo con clave; sin login de root ni contraseña.
3. Docker Engine y plugin Compose desde el repositorio oficial.
4. `~/docker-stack/` con `docker-compose.yml` y `.env` (permisos 600).
5. Contraseñas generadas en el servidor con `openssl rand`, solo la primera vez.
6. Arranque de Traefik, `whoami` y Oracle; espera hasta que el healthcheck esté `healthy`.
7. Ejecución de los scripts SQL (usuario, tabla, datos, paquete).

El playbook debe ser idempotente: una segunda ejecución no duplica datos ni cambia contraseñas.

## 4. Base de datos

- Imagen: `container-registry.oracle.com/database/free:23.26.4.0`.
- Servicio: `FREEPDB1`.
- Puerto publicado como `127.0.0.1:1521:1521`.
- Datos en volumen persistente (`/opt/oracle/oradata`), con `restart: unless-stopped`.
- Límites de la edición Free: 2 CPU, 2 GB de RAM (SGA+PGA) y 12 GB de datos de usuario.
  La VM pedida va sobrada: Oracle no usará los 4 vCPU ni los 8 GB.
- La edición Free no tiene soporte ni parches: válida para PoC, no para producción.

### 4.1 Usuario
`APP_CLIENTES`, propietario del esquema, con `CREATE SESSION`, `CREATE TABLE`,
`CREATE PROCEDURE`, `CREATE SEQUENCE` y cuota limitada en `USERS`. Sin rol DBA.

Una tabla auxiliar, `CARGA_INICIAL`, evita repetir la carga de datos.

### 4.2 Tabla `CLIENTES`

| Columna | Tipo | Reglas |
|---|---|---|
| `ID` | `NUMBER` identity | PK |
| `NOMBRE` | `VARCHAR2(100)` | obligatorio |
| `APELLIDOS` | `VARCHAR2(150)` | obligatorio |
| `EMAIL` | `VARCHAR2(200)` | obligatorio, único |
| `TELEFONO` | `VARCHAR2(20)` | opcional |
| `CIUDAD` | `VARCHAR2(100)` | opcional |
| `CREADO_EN` | `TIMESTAMP` | por defecto `SYSTIMESTAMP` |
| `ACTUALIZADO_EN` | `TIMESTAMP` | lo fija el update |

Carga inicial: 100 clientes ficticios (emails `@example.com`).

### 4.3 Paquete `PKG_CLIENTES`

| Subprograma | Entrada | Salida |
|---|---|---|
| `crear` | datos del cliente | `ID` nuevo |
| `obtener` | `ID` | `SYS_REFCURSOR` |
| `listar` | búsqueda, página, tamaño | `SYS_REFCURSOR` y total |
| `actualizar` | `ID` y datos | - |
| `borrar` | `ID` | - |

- Errores: `-20001` no existe, `-20002` email duplicado, `-20003` datos inválidos.
- El paquete no hace `COMMIT`; la transacción la controla quien llama.

## 5. Aplicación local (Next.js)

- Next.js (App Router) con TypeScript.
- Driver `oracledb` en modo thin (no requiere Instant Client).
- Acceso solo desde el servidor, con pool de conexiones y variables bind.
- Toda operación pasa por `PKG_CLIENTES`; nada de DML ni `SELECT` directos.
- Pantallas: listado paginado con búsqueda, alta, edición y borrado con confirmación.
- Errores `-2000x` mostrados como mensajes comprensibles.
- `.env.local` (fuera de git): `ORACLE_USER`, `ORACLE_PASSWORD`,
  `ORACLE_CONNECT_STRING=localhost:1521/FREEPDB1`.

Túnel:

```sh
ssh -i ~/.ssh/oracle_poc_ed25519 -N -L 1521:127.0.0.1:1521 <usuario>@<ip>
```

## 6. Traefik y HTTPS (puertos 80 y 443)

- Traefik v3 en el mismo Compose, con versión fijada y enrutado por labels.
- Página de prueba: `whoami` en `https://whoami.<ip>.sslip.io`.
- Certificado de Let's Encrypt por HTTP-01; el 80 redirige a HTTPS.
- Certificados persistidos (`acme.json`, permisos 600). Probar primero con el CA de staging.
- Email de ACME como variable de Ansible, no versionado.
- Dashboard de Traefik desactivado; `exposedByDefault=false`; socket de Docker en solo lectura.
- Traefik y Oracle en redes Docker separadas: Oracle no se enruta por Traefik.

## 6.1 Aplicación web en la VM

- Servicio `app` del Compose, construido en la VM desde `app/Dockerfile` (salida `standalone`).
- URL: `https://clientes.<ip>.sslip.io`.
- Basic auth en Traefik: usuario `admin`, contraseña `WEB_PASSWORD` de `~/docker-stack/.env`.
- Límite de peticiones en Traefik; el puerto 3000 no se publica.
- Conecta con Oracle por la red interna `db` (`oracle:1521/FREEPDB1`), sin túnel.
- El túnel SSH sigue sirviendo para ejecutar la app en local.

## 7. Estructura del repositorio

```
terraform/  ansible/  sql/  app/  README.md
```

`.gitignore`: estado y `tfvars` de Terraform, inventario generado, `.env*`.

## 8. Criterios de aceptación

1. `terraform apply` crea la VM con el tamaño especificado.
2. El playbook termina sin errores y una segunda ejecución no cambia datos ni secretos.
3. Desde internet, el puerto 1521 no es accesible.
4. Con el túnel abierto, `SELECT COUNT(*) FROM CLIENTES` devuelve 100 tras la carga.
5. El CRUD completo funciona desde la app, incluidos los errores de email duplicado.
6. Los datos confirmados sobreviven a una parada y arranque de la VM (como en una interrupción Spot).
7. `https://whoami.<ip>.sslip.io` responde con certificado válido y `http` redirige a `https`.
8. `terraform destroy` elimina todos los recursos.

## 9. Riesgos y notas

- El soporte estándar de Ubuntu 22.04 termina en 2027; se mantiene por requisito.
- Spot no tiene SLA: no usarla para una demo que no admita cortes.
- Con la VM en Iowa, cada viaje desde España añade del orden de 100 ms o más.
- Con la VM detenida, el disco y la IP siguen facturando.
- La VM y la IP estática generan coste mientras existan: destruir al terminar la PoC.
- Las credenciales de `gcloud` están caducadas; antes de desplegar:
  `gcloud auth login` y `gcloud auth application-default login`.
