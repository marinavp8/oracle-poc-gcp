import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = { title: "Clientes · PoC Oracle" };

export default function Layout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="es">
      <body>
        <main>{children}</main>
      </body>
    </html>
  );
}
