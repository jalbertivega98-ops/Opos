import type { MetadataRoute } from "next";

export default function manifest(): MetadataRoute.Manifest {
  return {
    name: "OPOSAPRUEBA · Academia digital de oposiciones",
    short_name: "OPOSAPRUEBA",
    start_url: "/app",
    display: "standalone",
    // Mismo marino que el fondo oscuro por defecto (ADR-064): al abrir la app
    // instalada no hay destello blanco.
    background_color: "#07111f",
    theme_color: "#07111f",
    lang: "es",
    icons: [
      { src: "/icon.svg", sizes: "any", type: "image/svg+xml", purpose: "any" },
      { src: "/icon-192.png", sizes: "192x192", type: "image/png", purpose: "any" },
      { src: "/icon-512.png", sizes: "512x512", type: "image/png", purpose: "any" },
    ],
  };
}
