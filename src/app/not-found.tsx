import type { Metadata } from "next";
import Link from "next/link";
import "./globals.css";

export const metadata: Metadata = {
  title: "Página no encontrada · OPOSAPRUEBA",
  robots: { index: false, follow: true },
};

/**
 * 404 raíz. No lee headers() para no volver dinámicas las páginas estáticas:
 * Next envía este not-found con las rutas. Las URL /ca inexistentes las cubre
 * global-not-found.
 */
export default function RootNotFound() {
  return (
    <html lang="es">
      <body className="flex min-h-dvh flex-col antialiased">
        <main
          id="main"
          className="mx-auto flex min-h-[70dvh] max-w-md flex-col items-center justify-center gap-4 px-4 text-center"
        >
          <p className="font-display text-accent text-6xl font-extrabold">404</p>
          <h1 className="text-2xl font-bold">Página no encontrada</h1>
          <p className="text-muted-foreground">La página que buscas no existe o se ha movido.</p>
          <p className="flex flex-wrap items-center justify-center gap-3">
            <Link
              href="/"
              className="bg-primary text-primary-foreground inline-flex h-11 items-center rounded-lg px-4 font-medium"
            >
              Ir al inicio
            </Link>
            <Link
              href="/oposiciones"
              className="border-border inline-flex h-11 items-center rounded-lg border px-4 font-medium"
            >
              Ver oposiciones
            </Link>
          </p>
        </main>
      </body>
    </html>
  );
}
