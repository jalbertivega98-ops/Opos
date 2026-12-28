import { NextResponse } from "next/server";
import { z } from "zod";
import { createClient } from "@/lib/supabase/server";
import { createRateLimiter } from "@/lib/rate-limit";
import { publicEnv } from "@/lib/env";
import { getExamGuide } from "@/lib/seo/exam-guides";
import { isStudyPdfConfig, loadStudyPdfTopics } from "@/lib/store/study-pdf/data";
import { renderStudyPdf } from "@/lib/store/study-pdf/render";

// pdfkit necesita Node (fs, zlib) y el PDF se genera en cada descarga
export const runtime = "nodejs";
export const dynamic = "force-dynamic";
export const maxDuration = 60;

const slugSchema = z
  .string()
  .regex(/^[a-z0-9]+(-[a-z0-9]+)*$/)
  .max(80);
// Generar el PDF cuesta CPU: 10 descargas por hora y alumno sobran
const downloadLimiter = createRateLimiter({ limit: 10, windowMs: 60 * 60 * 1000, onError: "open" });

/**
 * Descarga de un producto PDF (ADR-133). Solo con sesión y acceso al producto
 * (compra, regalo o concesión del admin): lo decide my_product_access, igual que
 * el resto de la tienda. Cada copia lleva el correo de quien la descarga.
 */
export async function GET(request: Request, ctx: RouteContext<"/api/descargas/[slug]">) {
  const { slug: raw } = await ctx.params;
  const parsed = slugSchema.safeParse(raw);
  if (!parsed.success) return NextResponse.json({ error: "not_found" }, { status: 404 });

  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) {
    const next = encodeURIComponent("/app/perfil#suscripcion");
    return NextResponse.redirect(new URL(`/entrar?next=${next}`, request.url));
  }

  const { data: product } = await supabase
    .from("products")
    .select("id, slug, type, status, config")
    .eq("slug", parsed.data)
    .eq("type", "pdf")
    .eq("status", "published")
    .maybeSingle();
  if (!product || !isStudyPdfConfig(product.config)) {
    return NextResponse.json({ error: "not_found" }, { status: 404 });
  }
  const { data: has } = await supabase.rpc("my_product_access", { p_product: product.id });
  if (!has) return NextResponse.json({ error: "forbidden" }, { status: 403 });

  const limit = await downloadLimiter(`pdf:${user.id}`);
  if (!limit.ok) {
    return NextResponse.json(
      { error: "rate_limited" },
      { status: 429, headers: { "retry-after": String(limit.retryAfterSeconds) } },
    );
  }

  const cfg = product.config;
  const guide = getExamGuide(cfg.exam_slug);
  const loc = cfg.locale;
  try {
    const { topics, mocks } = await loadStudyPdfTopics(cfg);
    const pdf = await renderStudyPdf({
      title: cfg.title,
      subtitle: loc === "ca" ? "Temari complet en PDF" : "Temario completo en PDF",
      edition:
        loc === "ca"
          ? `Edició generada el ${new Date().toLocaleDateString("ca-ES", { dateStyle: "long", timeZone: "Europe/Madrid" })} amb el contingut revisat fins avui.`
          : `Edición generada el ${new Date().toLocaleDateString("es-ES", { dateStyle: "long", timeZone: "Europe/Madrid" })}.`,
      examFacts: (guide?.facts ?? []).map((f) => ({ label: f.label[loc], value: f.value[loc] })),
      examParts: (guide?.parts ?? []).map((p) => ({ name: p.name[loc], detail: p.detail[loc] })),
      penalty: cfg.penalty ?? 0.25,
      sourceTitle: cfg.source_title,
      sourceUrl: cfg.source_url,
      practiceUrl: `${publicEnv.NEXT_PUBLIC_SITE_URL.replace(/\/$/, "")}${loc === "ca" ? "/ca" : ""}/oposiciones/${cfg.exam_slug}`,
      topics,
      mocks,
      licensee: user.email ?? user.id,
    });
    return new NextResponse(new Uint8Array(pdf), {
      headers: {
        "content-type": "application/pdf",
        "content-disposition": `attachment; filename="oposaprueba-${product.slug}.pdf"`,
        "content-length": String(pdf.length),
        "cache-control": "private, no-store",
      },
    });
  } catch (e) {
    console.error(`[descarga ${product.slug}]`, e);
    return NextResponse.json({ error: "pdf_failed" }, { status: 500 });
  }
}
