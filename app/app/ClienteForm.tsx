"use client";

import Link from "next/link";
import { useActionState } from "react";
import type { Cliente } from "@/lib/clientes";
import { guardar, type Estado } from "./actions";

const campos = [
  { nombre: "nombre", etiqueta: "Nombre", tipo: "text", max: 100, obligatorio: true },
  { nombre: "apellidos", etiqueta: "Apellidos", tipo: "text", max: 150, obligatorio: true },
  { nombre: "email", etiqueta: "Email", tipo: "email", max: 200, obligatorio: true },
  { nombre: "telefono", etiqueta: "Teléfono", tipo: "tel", max: 20, obligatorio: false },
  { nombre: "ciudad", etiqueta: "Ciudad", tipo: "text", max: 100, obligatorio: false },
] as const;

export default function ClienteForm({ cliente }: { cliente?: Cliente }) {
  const [estado, accion, pendiente] = useActionState<Estado, FormData>(
    guardar.bind(null, cliente?.id ?? null),
    {},
  );

  return (
    <form action={accion} className="formulario">
      {estado.error && <p className="error" role="alert">{estado.error}</p>}
      {campos.map((c) => (
        <label key={c.nombre}>
          {c.etiqueta}
          <input
            name={c.nombre}
            type={c.tipo}
            maxLength={c.max}
            required={c.obligatorio}
            defaultValue={estado.valores?.[c.nombre] ?? cliente?.[c.nombre] ?? ""}
          />
        </label>
      ))}
      <div className="barra">
        <button disabled={pendiente}>{pendiente ? "Guardando…" : "Guardar"}</button>
        <Link href="/">Cancelar</Link>
      </div>
    </form>
  );
}
