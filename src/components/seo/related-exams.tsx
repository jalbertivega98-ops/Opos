import { ArrowRight } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { pick, relatedExamBlocks } from "@/lib/seo/related-exams";

/**
 * Bloques de oposiciones relacionadas en la ficha pública.
 * Complementa «Otras oposiciones parecidas» con destinos que hoy reciben pocos enlaces.
 */
export function RelatedExamBlocks({ slug, locale }: { slug: string; locale: string }) {
  const blocks = relatedExamBlocks(slug);
  if (blocks.length === 0) return null;

  return (
    <>
      {blocks.map((block) => (
        <section
          key={block.id}
          aria-labelledby={`related-${block.id}`}
          className="mt-10"
          data-testid={`related-${block.id}`}
        >
          <h2 id={`related-${block.id}`} className="text-2xl font-bold">
            {pick(locale, block.title)}
          </h2>
          {block.lead && (
            <p className="text-muted-foreground mt-1 max-w-3xl text-sm">
              {pick(locale, block.lead)}
            </p>
          )}
          <ul
            className={
              block.links.length === 1 ? "mt-4 grid gap-3" : "mt-4 grid gap-3 sm:grid-cols-2"
            }
          >
            {block.links.map((item) => (
              <li key={item.slug}>
                <Link
                  href={`/oposiciones/${item.slug}`}
                  className="group border-border hover:border-accent flex h-full flex-col gap-1 rounded-2xl border p-4"
                >
                  <span className="group-hover:text-accent inline-flex items-center justify-between gap-2 font-semibold">
                    {pick(locale, item.name)}
                    <ArrowRight className="size-4 shrink-0" aria-hidden />
                  </span>
                  {item.hint && (
                    <span className="text-muted-foreground text-sm">{pick(locale, item.hint)}</span>
                  )}
                </Link>
              </li>
            ))}
          </ul>
        </section>
      ))}
    </>
  );
}
