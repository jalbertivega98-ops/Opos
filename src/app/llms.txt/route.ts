import { isExamIndexable, listPublicExams } from "@/lib/seo/catalog";
import { buildLlmsTxt, formatPremium, type PremiumPrices } from "@/lib/seo/llms";
import { isIndexable } from "@/lib/seo/site";
import { examOffer } from "@/lib/store/queries";

export const revalidate = 3600;

export async function GET() {
  const exams = await listPublicExams();
  // Precio de Premium de cada oposición, el mismo que muestra su ficha (ADR-075).
  const prices: PremiumPrices = {};
  await Promise.all(
    exams.filter(isExamIndexable).map(async (e) => {
      // Si la BD no responde (p. ej. en el build), el llms.txt sale sin precios.
      const p = (await examOffer(e.slug).catch(() => null))?.premium;
      const text = formatPremium(p?.price, p?.price_year);
      if (text) prices[e.slug] = text;
    }),
  );
  const body = buildLlmsTxt(exams, prices);
  return new Response(body, {
    headers: {
      "content-type": "text/plain; charset=utf-8",
      ...(isIndexable() ? {} : { "x-robots-tag": "noindex, nofollow" }),
    },
  });
}
