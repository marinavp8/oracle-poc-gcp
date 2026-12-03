// Los errores -2000x de PKG_CLIENTES traen un mensaje apto para el usuario.
export function mensajeDeError(error: unknown): string {
  const texto = error instanceof Error ? error.message : String(error);
  const negocio = texto.match(/ORA-2000[1-3]: ([^\n]+)/);
  if (negocio) return negocio[1];
  console.error(error);
  return "No se pudo acceder a la base de datos. ¿Están la VM arrancada y el túnel SSH abierto?";
}
