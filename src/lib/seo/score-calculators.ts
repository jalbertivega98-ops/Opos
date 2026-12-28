import type { L } from "./exam-guides";

/**
 * Calculadoras de nota (ADR-076). Solo datos ya verificados en la guía de cada oposición
 * (exam-guides.ts): preguntas por parte, penalización y última nota de corte publicada.
 */
export type CalcPart = {
  key: string;
  name: L;
  /** Preguntas puntuables (sin las de reserva). */
  questions: number;
  /** Última nota de corte publicada, en aciertos netos (sistema general). */
  cutoff: number;
};

export type ScoreCalculator = {
  examSlug: string;
  /** Penalización por error, en aciertos (1/3 = un error resta un tercio de acierto). */
  penalty: number;
  cutoffYear: string;
  cutoffSource: L;
  parts: CalcPart[];
};

const CALCULATORS: ScoreCalculator[] = [
  {
    examSlug: "correos-personal-laboral",
    penalty: 0,
    cutoffYear: "2023",
    cutoffSource: {
      es: "mínimos de aciertos del primer desarrollo de las bases de Correos de 14/10/2022 (examen de 7/05/2023)",
      ca: "mínims d'encerts del primer desenvolupament de les bases de Correus de 14/10/2022 (examen de 7/05/2023)",
    },
    parts: [
      {
        key: "reparto",
        name: {
          es: "Reparto/Agente (100 preguntas; mínimo 55,00 aciertos)",
          ca: "Repartiment/Agent (100 preguntes; mínim 55,00 encerts)",
        },
        questions: 100,
        cutoff: 55,
      },
      {
        key: "atc",
        name: {
          es: "Atención al Cliente (100 preguntas; mínimo 60,00 aciertos)",
          ca: "Atenció al Client (100 preguntes; mínim 60,00 encerts)",
        },
        questions: 100,
        cutoff: 60,
      },
    ],
  },
  {
    examSlug: "auxiliar-administrativo-estado",
    penalty: 1 / 3,
    cutoffYear: "2025",
    cutoffSource: {
      es: "puntuaciones directas mínimas publicadas por el INAP el 15/10/2026 (convocatoria 2025)",
      ca: "puntuacions directes mínimes publicades per l'INAP el 15/10/2026 (convocatòria 2025)",
    },
    parts: [
      {
        key: "p1",
        name: {
          es: "Parte 1: Bloque I y psicotécnicos (60 preguntas)",
          ca: "Part 1: Bloc I i psicotècnics (60 preguntes)",
        },
        questions: 60,
        cutoff: 29,
      },
      {
        key: "p2",
        name: { es: "Parte 2: Bloque II (50 preguntas)", ca: "Part 2: Bloc II (50 preguntes)" },
        questions: 50,
        cutoff: 21.33,
      },
    ],
  },
  {
    examSlug: "administrativo-estado",
    penalty: 1 / 3,
    cutoffYear: "2025",
    cutoffSource: {
      es: "puntuaciones mínimas publicadas por el INAP (convocatoria 2025)",
      ca: "puntuacions mínimes publicades per l'INAP (convocatòria 2025)",
    },
    parts: [
      {
        key: "p1",
        name: { es: "Primera parte (70 preguntas)", ca: "Primera part (70 preguntes)" },
        questions: 70,
        cutoff: 31.67,
      },
      {
        key: "p2",
        name: {
          es: "Segunda parte: supuesto práctico (20 preguntas)",
          ca: "Segona part: supòsit pràctic (20 preguntes)",
        },
        questions: 20,
        cutoff: 12.67,
      },
    ],
  },
];

export const scoreCalculators = () => CALCULATORS;
export const getScoreCalculator = (slug: string) => CALCULATORS.find((c) => c.examSlug === slug);

export type PartResult = {
  blank: number;
  net: number;
  /** Aciertos netos que faltan (positivo) o sobran (negativo) respecto al último corte. */
  diff: number;
  passes: boolean;
  valid: boolean;
};

/** Netas = aciertos − errores × penalización, redondeadas a 2 decimales como publica el INAP. */
export function scorePart(
  part: Pick<CalcPart, "questions" | "cutoff">,
  penalty: number,
  right: number,
  wrong: number,
): PartResult {
  const r = Math.max(0, Math.floor(right || 0));
  const w = Math.max(0, Math.floor(wrong || 0));
  const valid = r + w <= part.questions;
  const net = Math.round((r - w * penalty) * 100) / 100;
  const diff = Math.round((part.cutoff - net) * 100) / 100;
  return {
    blank: Math.max(0, part.questions - r - w),
    net,
    diff,
    passes: valid && net >= part.cutoff,
    valid,
  };
}
