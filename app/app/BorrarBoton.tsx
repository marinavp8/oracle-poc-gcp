"use client";

import { useActionState } from "react";
import { eliminar, type Estado } from "./actions";

export default function BorrarBoton({ id, nombre }: { id: number; nombre: string }) {
  const [estado, accion, pendiente] = useActionState<Estado>(eliminar.bind(null, id), {});

  return (
    <form
      action={accion}
      onSubmit={(e) => {
        if (!confirm(`¿Borrar a ${nombre}?`)) e.preventDefault();
      }}
    >
      <button disabled={pendiente}>Borrar</button>
      {estado.error && <span className="error" role="alert"> {estado.error}</span>}
    </form>
  );
}
