#!/usr/bin/env bash
# Uso: APP_PASSWORD=... aplicar.sh [contenedor]
set -euo pipefail
cd "$(dirname "$0")"
CONTENEDOR="${1:-oracle}"
: "${APP_PASSWORD:?falta APP_PASSWORD}"

# Las contraseñas van por stdin para que no aparezcan en la lista de procesos.
# NLS_LANG es necesario para que sqlplus lea los scripts como UTF-8 (tildes).
sql() { docker exec -i -e NLS_LANG=AMERICAN_AMERICA.AL32UTF8 "$CONTENEDOR" sqlplus -S -L /nolog; }

cabecera() {
  printf 'WHENEVER OSERROR EXIT FAILURE\nWHENEVER SQLERROR EXIT FAILURE\nSET SQLBLANKLINES ON\nSET VERIFY OFF\n'
}

{
  cabecera
  printf 'CONNECT / AS SYSDBA\nALTER SESSION SET CONTAINER = FREEPDB1;\n'
  printf 'DEFINE app_password = "%s"\n' "$APP_PASSWORD"
  cat 01_usuario.sql
  printf '\nEXIT\n'
} | sql

{
  cabecera
  printf 'CONNECT app_clientes/"%s"@//localhost:1521/FREEPDB1\nSET DEFINE OFF\n' "$APP_PASSWORD"
  cat 02_tabla.sql 03_datos.sql 04_paquete.sql
  printf '\nEXIT\n'
} | sql
