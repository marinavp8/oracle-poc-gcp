# Resumen de la sesión (3 de diciembre de 2026)

## Qué se hizo
- Se refinó el [intent](../intent.md) y se escribieron las [especificaciones](../specs.md).
- Terraform, Ansible, scripts PL/SQL y aplicación Next.js.
- Despliegue en una VM Spot de Google Cloud en Iowa, con Oracle AI Database Free 23.26.4.0,
  Traefik y HTTPS, y la app web protegida con usuario y contraseña.
- Al terminar, la infraestructura se eliminó con `terraform destroy`.

## Comprobado
- CRUD de clientes desde local (túnel SSH) y desde la web publicada por Traefik.
- Puertos 1521 y 3000 cerrados desde internet.
- Los 100 clientes sobrevivieron a una interrupción Spot real.

## Pendiente
- El playbook completo, con la app incluida, no se ha probado de una sola vez sobre una VM vacía.

## Cifras
Hasta justo antes de pedir el informe.

| Concepto | Valor |
|---|---|
| Modelo | `claude-sonnet-5-5`, esfuerzo `medium` |
| Llamadas al modelo | 56 |
| Tokens | 5,36 M (5,19 M leídos de caché, 104 k escritos, 63 k de salida) |
| Coste estimado del modelo | $1,57 a precio de API |
| Llamadas a tools | 46 (40 de Bash) |
| Duración | 86 min (38 en turnos activos) |
| Google Cloud | unos $0,08 (Spot encendida: unos $57,70 al mes) |

## Lecciones
1. Ansible contra una VM lejana: activar `ControlMaster` y `pipelining` desde el principio.
2. Comprobar las credenciales de aplicación (ADC) antes de `terraform apply`.
3. Dar al principio todos los requisitos: región, tipo de VM, qué se publica y dónde corre la app.
4. Forzar `NLS_LANG` en `sqlplus`: sin él se corrompían las tildes.
5. Separar en sesiones distintas la programación y el despliegue.

El detalle está en [informe-sesion.html](informe-sesion.html).
