import { existsSync } from "node:fs";
import path from "node:path";
import PDFDocument from "pdfkit";

/**
 * Temario completo en PDF (ADR-133): apuntes, «Idees força», glosario y test de cada
 * tema, los simulacros y, al final, el solucionario, a partir del contenido PUBLICADO.
 * Se genera al descargar: siempre lleva lo último revisado y cada copia sale con la
 * licencia de uso personal de quien la compró.
 *
 * Diseño OPOSAPRUEBA (29/12/2026): Inter y Source Serif 4 (las de la web), cabecera
 * azul marino con la marca, acentos turquesa y texto a dos columnas para que ocupe poco.
 * Sin las fuentes (no deberían faltar) usa Helvetica, que no tiene todos los caracteres:
 * `pdfText` deja el texto dentro de lo que sabe pintar.
 */

export type PdfRef = { ref: string; law?: string; url?: string };
export type PdfLesson = { n: string; title: string; blocks: { text: string; refs: PdfRef[] }[] };
export type PdfQuestion = {
  stem: string;
  explanation: string | null;
  options: { label: string; body: string; is_correct: boolean }[];
};
export type PdfTopic = {
  slug: string;
  title: string;
  notes: {
    outline: { n: string; title: string }[];
    key_ideas: string[];
    key_ideas_page: number | null;
    glossary: string[];
    amendments: { text: string; url?: string }[];
    lessons: PdfLesson[];
    page_from: number | null;
    page_to: number | null;
    source_url: string | null;
  } | null;
  questions: PdfQuestion[];
};
export type StudyPdfInput = {
  title: string;
  subtitle: string;
  edition: string;
  /** Datos del examen (de la guía de la oposición) para la página «L'examen». */
  examFacts: { label: string; value: string }[];
  examParts: { name: string; detail: string }[];
  /** Penalización por error del examen real (Mossos: 0,25). */
  penalty: number;
  sourceTitle: string;
  sourceUrl: string;
  practiceUrl: string;
  topics: PdfTopic[];
  mocks: PdfTopic[];
  licensee: string;
};

const NAVY = "#0b2545";
const NAVY_2 = "#13315c";
const TEAL = "#0f766e";
const ACCENT = "#2dd4bf";
const TINT = "#e8f8f5";
const INK = "#1f2933";
const MUTED = "#5b6876";
const RULE = "#d5dfec";

const FONT_DIR = path.join(process.cwd(), "src/lib/store/study-pdf/fonts");
const FONT_FILES = {
  R: "Inter-Regular.ttf",
  SB: "Inter-SemiBold.ttf",
  B: "Inter-Bold.ttf",
  I: "Inter-Italic.ttf",
  SERIF: "SourceSerif4-Bold.ttf",
} as const;
type FontKey = keyof typeof FONT_FILES;
const FALLBACK: Record<FontKey, string> = {
  R: "Helvetica",
  SB: "Helvetica-Bold",
  B: "Helvetica-Bold",
  I: "Helvetica-Oblique",
  SERIF: "Times-Bold",
};

// Caracteres de WinAnsi (lo que pintan las fuentes estándar del PDF)
const WIN_ANSI_EXTRA = new Set("€‚ƒ„…†‡ˆ‰Š‹ŒŽ‘’“”•–—˜™š›œžŸ");
const REPLACE: Record<string, string> = {
  "\u2011": "-",
  "\u2010": "-",
  "\u2212": "-",
  "\u2192": "->",
  "\u2190": "<-",
  "\u2264": "<=",
  "\u2265": ">=",
  "\u2248": "~",
  "\u00ad": "",
  "\u200b": "",
  "\u2009": " ",
  "\u202f": " ",
  "\u2007": " ",
  "\u013f": "L·",
  "\u0140": "l·",
  "\u2032": "'",
  "\u2033": '"',
};

/** Texto apto para Helvetica estándar: sin caracteres que la fuente no tiene. */
export function pdfText(s: string): string {
  let out = "";
  for (const ch of s.normalize("NFC")) {
    if (ch in REPLACE) out += REPLACE[ch];
    else {
      const c = ch.codePointAt(0)!;
      if (
        c === 10 ||
        (c >= 0x20 && c <= 0x7e) ||
        (c >= 0xa0 && c <= 0xff) ||
        WIN_ANSI_EXTRA.has(ch)
      )
        out += ch;
      else out += ch.normalize("NFD").replace(/[^\x20-\x7e]/g, "") || "?";
    }
  }
  return out;
}

/** «a», «b»… como en el examen (las opciones vienen etiquetadas A–D). */
const letter = (label: string) => label.toLowerCase();

/** Nota del simulacro con la fórmula del examen: aciertos − errores × penalización, sobre 10. */
export function mockScoreLine(questions: number, penalty: number) {
  const pen = String(penalty).replace(".", ",");
  return `Nota = (encerts - errors x ${pen}) / ${questions} x 10. Les preguntes en blanc no resten.`;
}

/** «A.1 Història de Catalunya» → «A.1»; sin código, null. */
const topicCode = (title: string) => title.match(/^([A-D](?:\.\d+)?)\s/)?.[1] ?? null;

type Draw = (x: number, top: number, w: number) => void;

export function renderStudyPdf(input: StudyPdfInput): Promise<Buffer> {
  const doc = new PDFDocument({
    size: "A4",
    margins: { top: 50, bottom: 20, left: 36, right: 36 },
    bufferPages: true,
    autoFirstPage: false,
    info: {
      Title: pdfText(`${input.title} · ${input.subtitle}`),
      Author: "OPOSAPRUEBA",
      Subject: pdfText(input.sourceTitle),
      Keywords: "Mossos d'Esquadra, temari, test, oposicions",
    },
    lang: "ca",
    pdfVersion: "1.7",
  });
  const chunks: Buffer[] = [];
  doc.on("data", (c: Buffer) => chunks.push(c));
  const done = new Promise<Buffer>((resolve, reject) => {
    doc.on("end", () => resolve(Buffer.concat(chunks)));
    doc.on("error", reject);
  });

  // Fuentes de la marca (o Helvetica si faltan)
  const embedded = Object.values(FONT_FILES).every((f) => existsSync(path.join(FONT_DIR, f)));
  const F = {} as Record<FontKey, string>;
  for (const k of Object.keys(FONT_FILES) as FontKey[]) {
    if (embedded) {
      doc.registerFont(k, path.join(FONT_DIR, FONT_FILES[k]));
      F[k] = k;
    } else F[k] = FALLBACK[k];
  }
  const t = (s: string) =>
    embedded ? s.normalize("NFC").replace(/[\u00ad\u200b]/g, "") : pdfText(s);

  const PW = 595.28;
  const PH = 841.89;
  const L = 36;
  const R = PW - 36;
  const TOP = 50;
  const BOTTOM = PH - 38;
  const GAP = 16;
  const FULL = R - L;
  const COL = (FULL - GAP) / 2;

  // Sección de cada página para la cabecera (se pinta al final)
  const sectionOf: string[] = [];
  let section = "";
  doc.on("pageAdded", () => sectionOf.push(section));

  // ---------- Maquetación a dos columnas ----------
  let col = 0;
  let y = TOP;
  let regionTop = TOP;
  let col0End = TOP;
  const colX = () => L + col * (COL + GAP);
  const newPage = () => {
    doc.addPage();
    col = 0;
    y = regionTop = col0End = TOP;
  };
  /** Coloca un bloque de alto `h` en la columna (o en la siguiente / página nueva). */
  const place = (h: number, draw: Draw, keepAfter = 0) => {
    if (y + h + keepAfter > BOTTOM && y > regionTop + 1) {
      if (col === 0) {
        col0End = y;
        col = 1;
        y = regionTop;
      } else newPage();
      if (y + h > BOTTOM && y > regionTop + 1) newPage();
    }
    draw(colX(), y, COL);
    y += h;
  };
  /** Bloque a todo el ancho: debajo de lo que haya en las dos columnas. */
  const span = (h: number, draw: Draw, keepAfter = 0) => {
    let top = col === 1 ? Math.max(col0End, y) : y;
    if (top + h + keepAfter > BOTTOM && top > TOP + 1) {
      newPage();
      top = TOP;
    }
    draw(L, top, FULL);
    col = 0;
    y = regionTop = col0End = top + h;
  };
  const measure = (s: string, font: string, size: number, w: number, lineGap = 1.2) => {
    doc.font(font).fontSize(size);
    return doc.heightOfString(t(s), { width: w, lineGap });
  };
  const write = (
    s: string,
    x: number,
    top: number,
    w: number,
    font: string,
    size: number,
    color: string,
    opts: PDFKit.Mixins.TextOptions = {},
  ) => {
    doc.font(font).fontSize(size).fillColor(color);
    doc.text(t(s), x, top, { width: w, lineGap: 1.2, ...opts });
  };

  // ---------- Piezas ----------
  const para = (s: string, size = 8.6) => {
    const h = measure(s, F.R, size, COL) + 3;
    place(h, (x, top, w) => write(s, x, top, w, F.R, size, INK));
  };
  const ref = (s: string) => {
    const h = measure(s, F.I, 6.8, COL) + 5;
    place(h, (x, top, w) => write(s, x, top, w, F.I, 6.8, MUTED));
  };
  const subhead = (s: string) => {
    const h = measure(s, F.SB, 9.4, COL) + 6;
    place(h, (x, top, w) => write(s, x, top + 2, w, F.SB, 9.4, TEAL), 45);
  };
  const sectionHead = (s: string, note?: string) => {
    const nh = note ? measure(note, F.I, 7, FULL) + 3 : 0;
    span(
      24 + nh,
      (x, top) => {
        doc.rect(x, top + 8, 4, 10).fill(ACCENT);
        write(s.toUpperCase(), x + 9, top + 8, FULL - 9, F.B, 9.2, NAVY, {
          characterSpacing: 0.6,
        });
        if (note) write(note, x, top + 22, FULL, F.I, 7, MUTED);
      },
      60,
    );
  };
  const ideaItem = (s: string, last: boolean) => {
    const h = measure(s, F.R, 8.4, COL - 18) + (last ? 10 : 6);
    place(h, (x, top, w) => {
      doc.rect(x, top - 2, w, h).fill(TINT);
      doc.rect(x, top - 2, 2.5, h).fill(ACCENT);
      write(s, x + 10, top + 1, w - 18, F.R, 8.4, INK);
    });
  };
  const question = (q: PdfQuestion, n: number) => {
    const stemH = measure(q.stem, F.SB, 8.5, COL - 16);
    const opts = q.options.map((o) => measure(o.body, F.R, 8.2, COL - 30));
    const h = stemH + 3 + opts.reduce((a, b) => a + b + 1, 0) + 7;
    place(h, (x, top, w) => {
      write(`${n}`, x, top, 16, F.B, 8.5, TEAL);
      write(q.stem, x + 16, top, w - 16, F.SB, 8.5, NAVY);
      let oy = top + stemH + 3;
      q.options.forEach((o, i) => {
        write(`${letter(o.label)})`, x + 16, oy, 12, F.B, 8.2, TEAL);
        write(o.body, x + 30, oy, w - 30, F.R, 8.2, INK);
        oy += opts[i]! + 1;
      });
    });
  };
  const solution = (q: PdfQuestion, n: number) => {
    const ok = q.options.find((o) => o.is_correct);
    const head = `${n}. ${ok ? `${letter(ok.label)}) ${ok.body}` : "-"}`;
    const hh = measure(head, F.SB, 7.6, COL);
    const eh = q.explanation ? measure(q.explanation, F.R, 7.2, COL - 8) : 0;
    place(hh + eh + 4, (x, top, w) => {
      write(head, x, top, w, F.SB, 7.6, NAVY);
      if (q.explanation) write(q.explanation, x + 8, top + hh, w - 8, F.R, 7.2, MUTED);
    });
  };
  const answerKey = (qs: PdfQuestion[]) => {
    const key = qs
      .map((q, i) => `${i + 1}\u00a0${letter(q.options.find((o) => o.is_correct)?.label ?? "-")}`)
      .join("    ");
    const h = measure(key, F.B, 7.6, FULL - 16, 2.5) + 14;
    span(h, (x, top, w) => {
      doc.roundedRect(x, top, w, h - 4, 4).fill(TINT);
      write(key, x + 8, top + 5, w - 16, F.B, 7.6, NAVY, { lineGap: 2.5 });
    });
  };
  const topicHead = (id: string, title: string, meta: string) => {
    section = title;
    newPage();
    doc.addNamedDestination(id);
    doc.outline.addItem(t(title));
    const code = topicCode(title);
    const name = code ? title.slice(code.length).trim() : title;
    const th = measure(name, F.SERIF, 17, FULL);
    span(th + 40, (x, top, w) => {
      if (code) {
        doc.font(F.B).fontSize(8);
        const cw = doc.widthOfString(code) + 14;
        doc.roundedRect(x, top, cw, 15, 7.5).fill(ACCENT);
        write(code, x + 7, top + 3.6, cw, F.B, 8, NAVY, { lineBreak: false });
      }
      write(name, x, top + 20, w, F.SERIF, 17, NAVY);
      write(meta, x, top + 22 + th, w, F.R, 7.6, MUTED);
      doc
        .moveTo(x, top + th + 35)
        .lineTo(x + w, top + th + 35)
        .lineWidth(0.8)
        .strokeColor(RULE)
        .stroke();
    });
  };

  const totalQ =
    input.topics.reduce((n, tp) => n + tp.questions.length, 0) +
    input.mocks.reduce((n, m) => n + m.questions.length, 0);

  // ---------- Portada ----------
  doc.addPage();
  doc.rect(0, 0, PW, PH).fill(NAVY);
  doc.rect(0, PH * 0.66, PW, PH * 0.34).fill(NAVY_2);
  doc.rect(0, PH * 0.66, PW, 5).fill(ACCENT);
  doc.font(F.B).fontSize(18).fillColor("#ffffff").text("OPOS", 48, 56, { continued: true });
  doc.fillColor(ACCENT).text("APRUEBA");
  doc.font(F.SB).fontSize(10).fillColor(ACCENT);
  doc.text(t(input.subtitle.toUpperCase()), 48, PH * 0.26, { characterSpacing: 1.5 });
  doc.font(F.SERIF).fontSize(42).fillColor("#ffffff");
  doc.text(t(input.title), 48, PH * 0.26 + 20, { width: PW - 96 });
  doc.moveDown(0.4).font(F.R).fontSize(11).fillColor("#dbe4f0");
  doc.text(t("Apunts, idees força, test de cada tema, simulacres i solucionari."), {
    width: PW - 96,
  });
  const stats: [string, string][] = [
    [String(input.topics.length), "temes"],
    [totalQ.toLocaleString("ca-ES"), "preguntes"],
    [String(input.mocks.length), "simulacres"],
  ];
  const bw = (PW - 96 - 24) / 3;
  stats.forEach(([n, l], i) => {
    const bx = 48 + i * (bw + 12);
    const by = PH * 0.48;
    doc.roundedRect(bx, by, bw, 62, 8).lineWidth(1).strokeColor(ACCENT).stroke();
    doc
      .font(F.SERIF)
      .fontSize(24)
      .fillColor("#ffffff")
      .text(t(n), bx, by + 10, { width: bw, align: "center" });
    doc
      .font(F.SB)
      .fontSize(8.5)
      .fillColor(ACCENT)
      .text(t(l.toUpperCase()), bx, by + 42, { width: bw, align: "center", characterSpacing: 1 });
  });
  doc.font(F.R).fontSize(9).fillColor("#dbe4f0");
  doc.text(t(input.sourceTitle), 48, PH * 0.66 + 32, { width: PW - 96 });
  doc.text(t(input.edition), { width: PW - 96 });
  doc.moveDown(1.5).font(F.R).fontSize(8).fillColor("#9fb3c8");
  doc.text(t(`Llicència d'ús personal i intransferible: ${input.licensee}`), { width: PW - 96 });
  doc.text(
    t(
      "Material independent: sense vinculació amb la Generalitat ni amb el cos de Mossos d'Esquadra.",
    ),
    { width: PW - 96 },
  );

  // ---------- Presentació i examen ----------
  section = "Presentació";
  newPage();
  sectionHead("Com fer servir aquest temari");
  const howTo = [
    "Segueix l'ordre de la Guia d'estudi oficial. A cada tema tens l'índex, uns apunts redactats per OPOSAPRUEBA amb la pàgina de la guia d'on surt cada idea, les «Idees força» i el glossari de la guia, les esmenes oficials i un test.",
    "Fes el test sense mirar les respostes: les solucions explicades de tots els tests i simulacres són al final, al Solucionari.",
    "Quan acabis un àmbit, fes un simulacre complet amb temps i corregeix-lo amb la fórmula de l'examen.",
    `Practica també en línia, amb correcció automàtica i repàs d'errors: ${input.practiceUrl}`,
  ];
  howTo.forEach((s, i) => ideaItem(s, i === howTo.length - 1));
  sectionHead("L'examen");
  for (const f of input.examFacts) para(`${f.label}: ${f.value}`);
  for (const p of input.examParts) {
    subhead(p.name);
    para(p.detail);
  }
  sectionHead("Fonts i avís");
  para(
    `Font oficial: ${input.sourceTitle}. Es pot descarregar gratis al web dels Mossos d'Esquadra: ${input.sourceUrl}`,
    8,
  );
  para(
    "Les «Idees força» i el glossari són text literal de la guia. Els apunts, les preguntes i les explicacions són redacció pròpia d'OPOSAPRUEBA a partir de la guia, i cada idea indica la pàgina d'on surt. Si la guia i aquest PDF no coincideixen, mana la guia i les seves esmenes oficials.",
    8,
  );
  para(
    "OPOSAPRUEBA és una acadèmia en línia independent: no té cap vinculació amb la Generalitat de Catalunya ni amb el cos de Mossos d'Esquadra.",
    8,
  );

  // ---------- Índex ----------
  section = "Índex";
  newPage();
  doc.outline.addItem("Índex");
  sectionHead("Índex");
  const indexEntry = (id: string, text: string, sub: string) => {
    const th = measure(text, F.SB, 8.6, COL);
    const h = th + measure(sub, F.R, 7.2, COL) + 7;
    place(h, (x, top, w) => {
      write(text, x, top, w, F.SB, 8.6, NAVY, { goTo: id });
      write(sub, x, top + th, w, F.R, 7.2, MUTED, { goTo: id });
    });
  };
  input.topics.forEach((tp, i) =>
    indexEntry(
      `tema-${i}`,
      tp.title,
      `${tp.questions.length} preguntes${tp.notes?.page_from ? ` · Guia, pp. ${tp.notes.page_from}-${tp.notes.page_to ?? tp.notes.page_from}` : ""}`,
    ),
  );
  input.mocks.forEach((m, i) =>
    indexEntry(`simulacre-${i}`, m.title, `${m.questions.length} preguntes · simulacre`),
  );
  indexEntry("solucionari", "Solucionari", "Respostes explicades de tots els tests i simulacres");
  indexEntry("full-respostes", "Full de respostes", "Per imprimir i fer els simulacres");

  // ---------- Temes ----------
  input.topics.forEach((tp, i) => {
    const n = tp.notes;
    topicHead(
      `tema-${i}`,
      tp.title,
      [
        n?.page_from ? `Guia d'estudi, pàgines ${n.page_from}-${n.page_to ?? n.page_from}` : null,
        tp.questions.length ? `${tp.questions.length} preguntes de test` : null,
      ]
        .filter(Boolean)
        .join(" · "),
    );
    if (n?.outline.length) {
      const items = n.outline.map((o) => `${o.n}. ${o.title}`).join("   ·   ");
      const h = measure(items, F.R, 7.6, FULL) + 6;
      span(h, (x, top, w) => write(items, x, top, w, F.R, 7.6, MUTED));
    }
    if (n?.lessons.length) {
      sectionHead("Apunts");
      for (const l of n.lessons) {
        subhead(`${l.n}. ${l.title}`);
        for (const b of l.blocks) {
          para(b.text);
          const pages = [...new Set(b.refs.map((r) => r.ref).filter(Boolean))];
          if (pages.length) ref(`Guia d'estudi, ${pages.join(" · ")}`);
        }
      }
    }
    if (n?.key_ideas.length) {
      sectionHead(
        "Idees força",
        `Text literal de la Guia d'estudi${n.key_ideas_page ? `, p. ${n.key_ideas_page}` : ""}.`,
      );
      n.key_ideas.forEach((k, j) => ideaItem(k, j === n.key_ideas.length - 1));
    }
    if (n?.glossary.length) {
      sectionHead("Glossari", "Termes que la guia defineix al glossari del tema.");
      para(n.glossary.join("  ·  "), 8.2);
    }
    if (n?.amendments.length) {
      sectionHead("Esmenes oficials");
      n.amendments.forEach((a, j) => ideaItem(a.text, j === n.amendments.length - 1));
    }
    if (tp.questions.length) {
      sectionHead(
        `Test del tema · ${tp.questions.length} preguntes`,
        `${mockScoreLine(tp.questions.length, input.penalty)} Solucions al Solucionari.`,
      );
      tp.questions.forEach((q, j) => question(q, j + 1));
    }
  });

  // ---------- Simulacres ----------
  input.mocks.forEach((m, i) => {
    topicHead(
      `simulacre-${i}`,
      m.title,
      `${m.questions.length} preguntes · temps i puntuació com a l'examen real`,
    );
    sectionHead(
      "Simulacre",
      `${mockScoreLine(m.questions.length, input.penalty)} Solucions al Solucionari.`,
    );
    m.questions.forEach((q, j) => question(q, j + 1));
  });

  // ---------- Solucionari ----------
  section = "Solucionari";
  newPage();
  doc.addNamedDestination("solucionari");
  doc.outline.addItem("Solucionari");
  {
    const th = measure("Solucionari", F.SERIF, 17, FULL);
    span(th + 22, (x, top, w) => {
      write("Solucionari", x, top, w, F.SERIF, 17, NAVY);
      write(
        "Clau ràpida i resposta explicada de cada pregunta.",
        x,
        top + th + 2,
        w,
        F.R,
        7.6,
        MUTED,
      );
    });
  }
  for (const tp of [...input.topics, ...input.mocks]) {
    if (!tp.questions.length) continue;
    section = `Solucionari · ${tp.title}`;
    sectionHead(tp.title);
    answerKey(tp.questions);
    tp.questions.forEach((q, j) => solution(q, j + 1));
  }

  // ---------- Full de respostes ----------
  section = "Full de respostes";
  newPage();
  doc.addNamedDestination("full-respostes");
  doc.outline.addItem("Full de respostes");
  sectionHead(
    "Full de respostes",
    "Imprimeix-lo tantes vegades com vulguis. Marca una sola opció per pregunta.",
  );
  const startY = y + 4;
  const cw = FULL / 3;
  for (let q = 0; q < 60; q++) {
    const c = Math.floor(q / 20);
    const row = q % 20;
    const x = L + c * cw;
    const yy = startY + row * 24;
    write(String(q + 1), x, yy + 2, 20, F.B, 9, NAVY, { lineBreak: false });
    ["a", "b", "c", "d"].forEach((l, j) => {
      const cx = x + 32 + j * 28;
      doc
        .circle(cx, yy + 7, 8)
        .lineWidth(0.8)
        .strokeColor(TEAL)
        .stroke();
      write(l, cx - 2.5, yy + 3, 8, F.R, 7.5, MUTED, { lineBreak: false });
    });
  }
  write(
    "Encerts: ______   Errors: ______   En blanc: ______   Nota: ______",
    L,
    startY + 20 * 24 + 14,
    FULL,
    F.SB,
    10,
    NAVY,
  );

  // ---------- Capçalera i peu ----------
  const range = doc.bufferedPageRange();
  for (let p = range.start + 1; p < range.start + range.count; p++) {
    doc.switchToPage(p);
    // Que el texto del pie no abra páginas nuevas
    doc.page.margins.bottom = 0;
    doc.rect(0, 0, PW, 30).fill(NAVY);
    doc.rect(0, 30, PW, 2).fill(ACCENT);
    doc
      .font(F.B)
      .fontSize(9)
      .fillColor("#ffffff")
      .text("OPOS", L, 11, { continued: true, lineBreak: false });
    doc.fillColor(ACCENT).text("APRUEBA", { lineBreak: false });
    write(`${input.title} · ${sectionOf[p] ?? ""}`, L + 110, 12, FULL - 110, F.R, 7.5, "#dbe4f0", {
      align: "right",
      lineBreak: false,
      height: 10,
      ellipsis: true,
    });
    write(
      `Ús personal: ${input.licensee} · oposaprueba.com`,
      L,
      PH - 26,
      FULL - 40,
      F.R,
      6.5,
      MUTED,
      {
        lineBreak: false,
        height: 9,
      },
    );
    write(String(p + 1), R - 40, PH - 26, 40, F.B, 7, NAVY, {
      align: "right",
      lineBreak: false,
      height: 9,
    });
  }
  doc.end();
  return done;
}
