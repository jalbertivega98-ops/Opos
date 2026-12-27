import { Link } from "@/i18n/navigation";
import { FaqList } from "@/components/seo/faq-list";
import { JsonLd, faqLd } from "@/lib/seo/json-ld";
import {
  examTestLetter,
  examTestText,
  examTestUi,
  getExamTestContent,
} from "@/lib/seo/exam-test-content";

/**
 * Resumen, ejemplos resueltos y FAQ del test gratis de una oposición.
 * Va debajo del reproductor para no empujar la primera pregunta (ADR-116).
 */
export function ExamTestSeo({ slug, locale }: { slug: string; locale: string }) {
  const content = getExamTestContent(slug);
  if (!content) return null;
  const t = (value: { es: string; ca: string }) => examTestText(value, locale);
  const faq = content.faq.map((item) => ({ q: t(item.q), a: t(item.a) }));

  return (
    <div className="mt-12 space-y-12" data-testid="exam-test-seo">
      <JsonLd data={faqLd(faq)} />

      <section aria-labelledby="exam-test-summary">
        <h2 id="exam-test-summary" className="text-2xl font-bold">
          {t(examTestUi.summaryTitle)}
        </h2>
        <p className="mt-3 leading-relaxed">{t(content.summary)}</p>
        <h3 className="mt-6 text-lg font-semibold">{t(examTestUi.practiceTitle)}</h3>
        <p className="text-muted-foreground mt-2 leading-relaxed">{t(content.practice)}</p>
      </section>

      <section aria-labelledby="exam-test-examples">
        <h2 id="exam-test-examples" className="text-2xl font-bold">
          {t(examTestUi.examplesTitle)}
        </h2>
        <p className="text-muted-foreground mt-2 text-sm">{t(examTestUi.examplesNote)}</p>
        <ol className="mt-6 space-y-4">
          {content.examples.map((ex, n) => (
            <li key={n} className="border-border space-y-3 rounded-2xl border p-4 sm:p-5">
              <p className="font-semibold">
                {n + 1}. {t(ex.stem)}
              </p>
              <ul className="space-y-1.5 text-sm">
                {ex.options.map((opt, i) => (
                  <li
                    key={i}
                    className={
                      i === ex.correct
                        ? "border-success rounded-lg border-2 px-3 py-1.5 font-semibold"
                        : "border-border rounded-lg border px-3 py-1.5"
                    }
                  >
                    <span className="text-muted-foreground mr-1">{examTestLetter(i)}.</span>
                    {t(opt)}
                  </li>
                ))}
              </ul>
              <p className="text-sm">
                <span className="font-semibold">
                  {t(examTestUi.correctLabel)}: {examTestLetter(ex.correct)}.
                </span>{" "}
                <span className="text-muted-foreground">{t(ex.explanation)}</span>
              </p>
            </li>
          ))}
        </ol>
      </section>

      <section aria-labelledby="exam-test-faq" data-testid="exam-test-faq">
        <h2 id="exam-test-faq" className="text-2xl font-bold">
          {t(examTestUi.faqTitle)}
        </h2>
        <div className="mt-4">
          <FaqList items={faq} />
        </div>
      </section>

      {content.related && content.related.length > 0 && (
        <section aria-labelledby="exam-test-related">
          <h2 id="exam-test-related" className="text-xl font-bold">
            {t(examTestUi.relatedTitle)}
          </h2>
          <ul className="mt-3 flex flex-wrap gap-2">
            {content.related.map((rel) => (
              <li key={rel.slug}>
                <Link
                  href={`/oposiciones/${rel.slug}/test`}
                  className="border-border hover:border-accent inline-block rounded-full border px-3 py-1 text-sm transition-colors"
                >
                  {t(rel.label)}
                </Link>
              </li>
            ))}
          </ul>
        </section>
      )}
    </div>
  );
}
