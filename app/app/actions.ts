"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import * as clientes from "@/lib/clientes";
import { mensajeDeError } from "@/lib/errores";

export type Estado = { error?: string; valores?: clientes.DatosCliente };

function leerFormulario(form: FormData): clientes.DatosCliente {
  const campo = (nombre: string) => String(form.get(nombre) ?? "").slice(0, 500);
  return {
    nombre: campo("nombre"),
    apellidos: campo("apellidos"),
    email: campo("email"),
    telefono: campo("telefono"),
    ciudad: campo("ciudad"),
  };
}

export async function guardar(id: number | null, _previo: Estado, form: FormData): Promise<Estado> {
  const datos = leerFormulario(form);
  try {
    if (id === null) await clientes.crear(datos);
    else await clientes.actualizar(id, datos);
  } catch (error) {
    return { error: mensajeDeError(error), valores: datos };
  }
  revalidatePath("/");
  redirect("/");
}

export async function eliminar(id: number, _previo: Estado): Promise<Estado> {
  try {
    await clientes.borrar(id);
  } catch (error) {
    return { error: mensajeDeError(error) };
  }
  revalidatePath("/");
  return {};
}
