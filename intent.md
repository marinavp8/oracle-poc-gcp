# Intent: PoC de Oracle AI Database Free en una VM de Google Cloud

## Objetivo
Demostrar, de extremo a extremo y de forma reproducible, que una aplicación Next.js
en local puede hacer un CRUD de clientes contra un Oracle Free (última versión) en
una VM de GCP, usando exclusivamente procedimientos PL/SQL y un túnel SSH.

## Alcance
- Infraestructura con Terraform en el proyecto GCP `codecrypto-ai`.
- Configuración con Ansible; Oracle ejecutándose en Docker.
- VM Spot en Iowa (`us-central1`): 4 vCPU, 8 GB RAM, 50 GB de disco, Ubuntu 22.04.
- Puertos 80 y 443 abiertos, con Traefik y HTTPS sirviendo una página de prueba.
- SSH solo desde la IP del operador. La base de datos no se expone a internet.
- Usuario de aplicación, tabla de clientes con 100 registros y CRUD en PL/SQL.
- Aplicación Next.js ejecutable en local y desplegada en la VM, publicada por Traefik
  con HTTPS y usuario/contraseña.

## Fuera de alcance
Alta disponibilidad, backups, monitorización, CI/CD y gestión de usuarios dentro de la app.

## Éxito
Desde cero: `terraform apply` + `ansible-playbook` + abrir el túnel + `npm run dev`
permiten listar, crear, editar y borrar clientes.

Detalle técnico en [specs.md](specs.md).
