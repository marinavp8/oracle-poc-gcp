# PoC: Oracle AI Database Free en una VM Spot de GCP

Ver [intent.md](intent.md), [specs.md](specs.md) el [resumen de la sesión](docs/resumen-sesion.md) y el [informe completo](docs/informe-sesion.html)
(descargar y abrir en el navegador). Todos los comandos parten de la raíz del repositorio.

## 1. Preparación

```sh
gcloud auth login
gcloud auth application-default login
ssh-keygen -t ed25519 -f ~/.ssh/oracle_poc_ed25519 -C oracle-poc
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
curl -4 https://ifconfig.me   # poner esta IP/32 en terraform.tfvars
```

## 2. Infraestructura

```sh
terraform -chdir=terraform init
terraform -chdir=terraform apply
```

Genera `ansible/inventory.ini`.

## 3. Configuración

```sh
cd ansible
ACME_EMAIL=tu@email ansible-playbook playbook.yml
```

La primera ejecución tarda: descarga la imagen de Oracle y crea la base de datos.

El certificado de Let's Encrypt es el real. Para pruebas repetidas desde cero, añadir
`-e acme_staging=true` y evitar así los límites de emisión.

### Aplicación web

El playbook también despliega la app en `https://clientes.<ip>.sslip.io`.
Usuario `admin`; la contraseña se consulta con:

```sh
ssh -i ~/.ssh/oracle_poc_ed25519 poc@<ip> 'sudo grep WEB_PASSWORD docker-stack/.env'
```

Para publicar cambios del código, repetir el playbook.

## 4. Túnel y aplicación en local (opcional)

```sh
# contraseña del usuario de la aplicación
ssh -i ~/.ssh/oracle_poc_ed25519 poc@<ip> 'sudo grep APP_PASSWORD docker-stack/.env'

cp app/.env.example app/.env.local     # pegarla en ORACLE_PASSWORD

# en otra terminal, dejar abierto
ssh -i ~/.ssh/oracle_poc_ed25519 -N -L 1521:127.0.0.1:1521 poc@<ip>

cd app && npm install && npm run dev   # http://127.0.0.1:3000
```

`terraform -chdir=terraform output` muestra la IP, el comando del túnel y la URL de `whoami`.

## Operación

- **Interrupción Spot:** la VM queda detenida. Arrancarla con el comando de
  `terraform output arrancar_vm` y reabrir el túnel.
- **Cambia tu IP:** actualizar `terraform.tfvars` y repetir `apply`.
- **Terminar:** `terraform -chdir=terraform destroy` (borra también los datos).
