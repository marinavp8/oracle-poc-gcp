import Link from "next/link";
import { listar } from "@/lib/clientes";
import { mensajeDeError } from "@/lib/errores";
import BorrarBoton from "./BorrarBoton";

export const dynamic = "force-dynamic";

const TAMANO = 10;

export default async function Pagina({
  searchParams,
}: {
  searchParams: Promise<{ q?: string; p?: string }>;
}) {
  const { q = "", p = "1" } = await searchParams;
  const pagina = Math.max(1, Math.trunc(Number(p)) || 1);

  let datos: Awaited<ReturnType<typeof listar>>;
  try {
    datos = await listar(String(q), pagina, TAMANO);
  } catch (error) {
    return <p className="error" role="alert">{mensajeDeError(error)}</p>;
  }

  const paginas = Math.max(1, Math.ceil(datos.total / TAMANO));
  const enlace = (n: number) => `/?${new URLSearchParams({ q: String(q), p: String(n) })}`;

  return (
    <>
      <h1>Clientes</h1>
      <div className="barra">
        <form action="/">
          <input name="q" defaultValue={q} placeholder="Buscar" aria-label="Buscar" />{" "}
          <button>Buscar</button>
        </form>
        <Link href="/clientes/nuevo">Nuevo cliente</Link>
      </div>
      <div className="tabla">
        <table>
          <thead>
            <tr><th>ID</th><th>Nombre</th><th>Email</th><th>Teléfono</th><th>Ciudad</th><th>Acciones</th></tr>
          </thead>
          <tbody>
            {datos.clientes.map((c) => (
              <tr key={c.id}>
                <td>{c.id}</td>
                <td>{c.nombre} {c.apellidos}</td>
                <td>{c.email}</td>
                <td>{c.telefono}</td>
                <td>{c.ciudad}</td>
                <td>
                  <Link href={`/clientes/${c.id}`}>Editar</Link>
                  <BorrarBoton id={c.id} nombre={`${c.nombre} ${c.apellidos}`} />
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      <div className="barra">
        <span>{datos.total} clientes · página {pagina} de {paginas}</span>
        <span>
          {pagina > 1 && <Link href={enlace(pagina - 1)}>Anterior</Link>}{" "}
          {pagina < paginas && <Link href={enlace(pagina + 1)}>Siguiente</Link>}
        </span>
      </div>
    </>
  );
}
