import "server-only";
import oracledb from "oracledb";
import { conConexion } from "./db";

export type DatosCliente = {
  nombre: string;
  apellidos: string;
  email: string;
  telefono: string;
  ciudad: string;
};

export type Cliente = DatosCliente & { id: number };

type Fila = {
  ID: number;
  NOMBRE: string;
  APELLIDOS: string;
  EMAIL: string;
  TELEFONO: string | null;
  CIUDAD: string | null;
};

const salidaCursor = { dir: oracledb.BIND_OUT, type: oracledb.CURSOR };

async function leer(cursor: oracledb.ResultSet<Fila>): Promise<Cliente[]> {
  try {
    const filas = await cursor.getRows();
    return filas.map((f) => ({
      id: f.ID,
      nombre: f.NOMBRE,
      apellidos: f.APELLIDOS,
      email: f.EMAIL,
      telefono: f.TELEFONO ?? "",
      ciudad: f.CIUDAD ?? "",
    }));
  } finally {
    await cursor.close();
  }
}

export function listar(busqueda: string, pagina: number, tamano: number) {
  return conConexion(async (c) => {
    const r = await c.execute<{ cursor: oracledb.ResultSet<Fila>; total: number }>(
      "BEGIN pkg_clientes.listar(:busqueda, :pagina, :tamano, :cursor, :total); END;",
      {
        busqueda,
        pagina,
        tamano,
        cursor: salidaCursor,
        total: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER },
      },
      { outFormat: oracledb.OUT_FORMAT_OBJECT },
    );
    return { clientes: await leer(r.outBinds!.cursor), total: r.outBinds!.total };
  });
}

export function obtener(id: number) {
  return conConexion(async (c) => {
    const r = await c.execute<{ cursor: oracledb.ResultSet<Fila> }>(
      "BEGIN pkg_clientes.obtener(:id, :cursor); END;",
      { id, cursor: salidaCursor },
      { outFormat: oracledb.OUT_FORMAT_OBJECT },
    );
    return (await leer(r.outBinds!.cursor))[0];
  });
}

export function crear(datos: DatosCliente) {
  return conConexion(async (c) => {
    await c.execute(
      "BEGIN pkg_clientes.crear(:nombre, :apellidos, :email, :telefono, :ciudad, :id); END;",
      { ...datos, id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER } },
    );
    await c.commit();
  });
}

export function actualizar(id: number, datos: DatosCliente) {
  return conConexion(async (c) => {
    await c.execute(
      "BEGIN pkg_clientes.actualizar(:id, :nombre, :apellidos, :email, :telefono, :ciudad); END;",
      { id, ...datos },
    );
    await c.commit();
  });
}

export function borrar(id: number) {
  return conConexion(async (c) => {
    await c.execute("BEGIN pkg_clientes.borrar(:id); END;", { id });
    await c.commit();
  });
}
