import "server-only";
import oracledb from "oracledb";

const global_ = globalThis as unknown as { oraclePool?: Promise<oracledb.Pool> };

function pool() {
  if (!global_.oraclePool) {
    const { ORACLE_USER, ORACLE_PASSWORD, ORACLE_CONNECT_STRING } = process.env;
    if (!ORACLE_USER || !ORACLE_PASSWORD || !ORACLE_CONNECT_STRING) {
      throw new Error("Faltan las variables ORACLE_* en .env.local");
    }
    global_.oraclePool = oracledb
      .createPool({
        user: ORACLE_USER,
        password: ORACLE_PASSWORD,
        connectString: ORACLE_CONNECT_STRING,
        poolMin: 0,
        poolMax: 4,
        queueTimeout: 10_000,
        connectTimeout: 10,
      })
      .catch((error) => {
        global_.oraclePool = undefined;
        throw error;
      });
  }
  return global_.oraclePool;
}

export async function conConexion<T>(fn: (c: oracledb.Connection) => Promise<T>): Promise<T> {
  const conexion = await (await pool()).getConnection();
  try {
    return await fn(conexion);
  } finally {
    // close() devuelve la conexión al pool y deshace lo que no tenga commit.
    await conexion.close();
  }
}
