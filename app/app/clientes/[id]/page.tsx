import Link from "next/link";
import { notFound } from "next/navigation";
import { obtener } from "@/lib/clientes";
import { mensajeDeError } from "@/lib/errores";
import ClienteForm from "../../ClienteForm";

export default async function Editar({ params }: { params: Promise<{ id: string }> }) {
  const id = Number((await params).id);
  if (!Number.isSafeInteger(id) || id < 1) notFound();

  let cliente: Awaited<ReturnType<typeof obtener>>;
  try {
    cliente = await obtener(id);
  } catch (error) {
    return (
      <>
        <p className="error" role="alert">{mensajeDeError(error)}</p>
        <Link href="/">Volver</Link>
      </>
    );
  }

  return (
    <>
      <h1>Editar cliente {id}</h1>
      <ClienteForm cliente={cliente} />
    </>
  );
}
