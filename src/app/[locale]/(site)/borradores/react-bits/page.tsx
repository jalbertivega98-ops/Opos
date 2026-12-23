// BORRADOR (no fusionar): muestra los 3 efectos inspirados en React Bits para que joel elija.
import type { Metadata } from "next";
import { setRequestLocale } from "next-intl/server";
import { ExamCard } from "@/components/exam-card";
import { SpotlightCard } from "@/components/fx/spotlight-card";
import { CountUp } from "@/components/fx/count-up";
import { listExamBodies } from "@/lib/catalog/queries";
import { ResultDemo } from "./result-demo";

export const metadata: Metadata = { title: "Borradores React Bits", robots: { index: false } };

export default async function ReactBitsDraftPage({
  params,
}: PageProps<"/[locale]/borradores/react-bits">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const exams = (await listExamBodies()).slice(0, 3);
  return (
    <div className="wrap space-y-16 py-12">
      <header className="space-y-2">
        <p className="text-accent text-xs font-semibold tracking-widest uppercase">Borrador</p>
        <h1 className="font-display text-3xl font-bold">3 toques de animación para elegir</h1>
      </header>

      <section className="space-y-4" data-fx="spotlight">
        <h2 className="text-xl font-semibold">
          1 · Brillo turquesa en las tarjetas de oposiciones
        </h2>
        <p className="text-muted-foreground text-sm">
          Arriba como están hoy; abajo con el foco que sigue al ratón.
        </p>
        <div className="grid gap-4 sm:grid-cols-3">
          {exams.map((e) => (
            <ExamCard key={e.id} exam={e} />
          ))}
        </div>
        <div className="grid gap-4 sm:grid-cols-3" data-fx="spotlight-after">
          {exams.map((e) => (
            <SpotlightCard key={e.id}>
              <ExamCard exam={e} />
            </SpotlightCard>
          ))}
        </div>
      </section>

      <section className="space-y-4" data-fx="countup">
        <h2 className="text-xl font-semibold">2 · Cifras que suben al aparecer</h2>
        <div className="grid gap-4 sm:grid-cols-3">
          {[
            { n: 13, s: "", l: "oposiciones" },
            { n: 17, s: "", l: "tipos de psicotécnicos" },
            { n: 68, s: " %", l: "aciertos en tu último test" },
          ].map((c) => (
            <div key={c.l} className="border-border bg-surface rounded-2xl border p-6 text-center">
              <CountUp
                to={c.n}
                suffix={c.s}
                className="font-display text-accent text-5xl font-extrabold tabular-nums"
              />
              <p className="text-muted-foreground mt-2 text-sm">{c.l}</p>
            </div>
          ))}
        </div>
      </section>

      <section className="space-y-4" data-fx="celebration">
        <h2 className="text-xl font-semibold">3 · Celebración al aprobar un simulacro</h2>
        <ResultDemo />
      </section>
    </div>
  );
}
