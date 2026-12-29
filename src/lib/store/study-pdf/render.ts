import PDFDocument from "pdfkit";

/**
 * Temario completo en PDF (ADR-133): apuntes, «Idees força», glosario y test con
 * soluciones de cada tema, más los simulacros, a partir del contenido PUBLICADO.
 * Se genera al descargar: así siempre lleva lo último revisado y cada copia sale
 * con la licencia de uso personal de quien la compró. Tipos de letra estándar del
 * PDF (Helvetica): no hay que empaquetar fuentes; `pdfText` deja el texto dentro
 * de lo que esas fuentes saben pintar.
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
const TEAL = "#086e65";
const ACCENT = "#2dd4bf";
const GOLD = "#f2c14e";
const INK = "#1f2933";
const MUTED = "#5b6876";
const RULE = "#d5dfec";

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

export function renderStudyPdf(input: StudyPdfInput): Promise<Buffer> {
  const doc = new PDFDocument({
    size: "A4",
    margins: { top: 64, bottom: 64, left: 58, right: 58 },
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

  const W = () => doc.page.width - doc.page.margins.left - doc.page.margins.right;
  const L = () => doc.page.margins.left;
  const bottom = () => doc.page.height - doc.page.margins.bottom;
  const ensure = (h: number) => {
    if (doc.y + h > bottom()) doc.addPage();
  };
  const t = (s: string) => pdfText(s);

  const heading = (text: string, size = 15, color = NAVY) => {
    ensure(size * 3);
    doc.moveDown(0.6).font("Helvetica-Bold").fontSize(size).fillColor(color);
    doc.text(t(text), L(), doc.y, { width: W() });
    doc.moveDown(0.3);
  };
  const para = (text: string, opts: PDFKit.Mixins.TextOptions = {}, size = 10.5) => {
    doc.font("Helvetica").fontSize(size).fillColor(INK);
    doc.text(t(text), L(), doc.y, { width: W(), lineGap: 2, ...opts });
  };
  const small = (text: string, color = MUTED) => {
    doc.font("Helvetica-Oblique").fontSize(8.5).fillColor(color);
    doc.text(t(text), L(), doc.y, { width: W(), lineGap: 1 });
  };
  const bullet = (text: string, mark = "•") => {
    doc.font("Helvetica").fontSize(10.5);
    ensure(Math.min(doc.heightOfString(t(text), { width: W() - 16, lineGap: 2 }) + 4, 200));
    const y = doc.y;
    doc.font("Helvetica-Bold").fontSize(10.5).fillColor(TEAL).text(mark, L(), y, { width: 14 });
    doc.font("Helvetica").fillColor(INK);
    doc.text(t(text), L() + 16, y, { width: W() - 16, lineGap: 2 });
    doc.moveDown(0.25);
  };
  const rule = () => {
    doc
      .moveTo(L(), doc.y)
      .lineTo(L() + W(), doc.y)
      .lineWidth(0.6)
      .strokeColor(RULE)
      .stroke();
    doc.moveDown(0.5);
  };

  // ---------- Portada ----------
  doc.addPage();
  const pw = doc.page.width;
  const ph = doc.page.height;
  doc.rect(0, 0, pw, ph).fill(NAVY);
  doc.rect(0, ph * 0.62, pw, 6).fill(GOLD);
  doc
    .font("Helvetica-Bold")
    .fontSize(20)
    .fillColor("#ffffff")
    .text("OPOS", 58, 70, { continued: true });
  doc.fillColor(ACCENT).text("APRUEBA");
  doc.font("Helvetica-Bold").fontSize(40).fillColor("#ffffff");
  doc.text(t(input.title), 58, ph * 0.3, { width: pw - 116 });
  doc.moveDown(0.3).font("Helvetica").fontSize(20).fillColor(ACCENT).text(t(input.subtitle));
  doc.moveDown(1).font("Helvetica").fontSize(12).fillColor("#dbe4f0");
  doc.text(
    t(
      `${input.topics.length} temes amb apunts, idees força i test amb solucions · ${input.mocks.length} simulacres d'examen amb solucionari`,
    ),
    { width: pw - 116 },
  );
  doc.font("Helvetica").fontSize(10).fillColor("#dbe4f0");
  doc.text(t(input.sourceTitle), 58, ph * 0.62 + 28, { width: pw - 116 });
  doc.text(t(input.edition), { width: pw - 116 });
  doc.moveDown(2).fontSize(9).fillColor("#9fb3c8");
  doc.text(t(`Llicència d'ús personal i intransferible: ${input.licensee}`), { width: pw - 116 });

  // ---------- Presentació i examen ----------
  doc.addPage();
  heading("Com fer servir aquest temari", 18);
  para(
    "Aquest PDF segueix l'ordre de la Guia d'estudi oficial. Per a cada tema hi trobaràs: l'índex del tema, uns apunts redactats per OPOSAPRUEBA amb la pàgina de la guia d'on surt cada idea, les «Idees força» i el glossari de la guia, les esmenes oficials quan n'hi ha, un test del tema i, al final del tema, les solucions explicades.",
  );
  doc.moveDown(0.4);
  bullet(
    "Llegeix els apunts amb la guia al costat: la referència «Guia, p. X» et porta al text oficial.",
  );
  bullet(
    "Fes el test del tema sense mirar les solucions i corregeix-lo amb la fórmula de l'examen.",
  );
  bullet("Quan acabis un àmbit, fes un simulacre complet amb temps (són al final del PDF).");
  bullet(
    `Practica'ls també en línia, amb correcció automàtica i repàs d'errors: ${input.practiceUrl}`,
  );

  heading("L'examen", 15);
  for (const f of input.examFacts) {
    ensure(30);
    doc
      .font("Helvetica-Bold")
      .fontSize(10.5)
      .fillColor(NAVY)
      .text(t(`${f.label}: `), L(), doc.y, {
        continued: true,
        width: W(),
      });
    doc.font("Helvetica").fillColor(INK).text(t(f.value), { lineGap: 2 });
  }
  doc.moveDown(0.3);
  for (const p of input.examParts) {
    ensure(40);
    doc
      .font("Helvetica-Bold")
      .fontSize(10.5)
      .fillColor(TEAL)
      .text(t(p.name), L(), doc.y, { width: W() });
    para(p.detail);
    doc.moveDown(0.2);
  }

  heading("Fonts i avís", 13);
  para(
    `Font oficial: ${input.sourceTitle}. Es pot descarregar gratis al web dels Mossos d'Esquadra: ${input.sourceUrl}`,
    {},
    9.5,
  );
  doc.moveDown(0.3);
  para(
    "Les «Idees força» i el glossari són text literal de la guia. Els apunts, les preguntes i les explicacions són redacció pròpia d'OPOSAPRUEBA a partir de la guia, i cada idea indica la pàgina d'on surt. Si la guia i aquest PDF no coincideixen, mana la guia i les seves esmenes oficials.",
    {},
    9.5,
  );
  doc.moveDown(0.3);
  para(
    "OPOSAPRUEBA és una acadèmia en línia independent: no té cap vinculació amb la Generalitat de Catalunya ni amb el cos de Mossos d'Esquadra.",
    {},
    9.5,
  );

  // ---------- Índex ----------
  doc.addPage();
  heading("Índex", 18);
  const indexEntry = (id: string, text: string, sub?: string) => {
    ensure(20);
    doc.font("Helvetica").fontSize(11).fillColor(NAVY);
    doc.text(t(text), L(), doc.y, { width: W(), goTo: id, underline: false, continued: !!sub });
    if (sub)
      doc
        .font("Helvetica")
        .fontSize(9)
        .fillColor(MUTED)
        .text(t(`  ${sub}`), { goTo: id });
    doc.moveDown(0.25);
  };
  input.topics.forEach((tp, i) =>
    indexEntry(
      `tema-${i}`,
      tp.title,
      `${tp.questions.length} preguntes${tp.notes?.page_from ? ` · Guia, pp. ${tp.notes.page_from}-${tp.notes.page_to ?? tp.notes.page_from}` : ""}`,
    ),
  );
  if (input.mocks.length) {
    doc.moveDown(0.5);
    input.mocks.forEach((m, i) =>
      indexEntry(`simulacre-${i}`, m.title, `${m.questions.length} preguntes`),
    );
  }
  doc.moveDown(0.5);
  indexEntry("full-respostes", "Full de respostes per imprimir");

  // ---------- Test + solucions ----------
  const questionsBlock = (qs: PdfQuestion[]) => {
    qs.forEach((q, i) => {
      // Que la pregunta no se parta entre dos páginas
      doc.font("Helvetica-Bold").fontSize(10.5);
      let h = doc.heightOfString(t(q.stem), { width: W() - 24, lineGap: 2 }) + 12;
      doc.font("Helvetica").fontSize(10);
      for (const o of q.options)
        h += doc.heightOfString(t(o.body), { width: W() - 42, lineGap: 1.5 });
      ensure(Math.min(h, 400));
      const y = doc.y;
      doc
        .font("Helvetica-Bold")
        .fontSize(10.5)
        .fillColor(NAVY)
        .text(`${i + 1}.`, L(), y, { width: 24 });
      doc
        .font("Helvetica-Bold")
        .fillColor(INK)
        .text(t(q.stem), L() + 24, y, { width: W() - 24, lineGap: 2 });
      doc.moveDown(0.15);
      for (const o of q.options) {
        const oy = doc.y;
        doc
          .font("Helvetica")
          .fontSize(10)
          .fillColor(TEAL)
          .text(`${letter(o.label)})`, L() + 24, oy, { width: 18 });
        doc.fillColor(INK).text(t(o.body), L() + 42, oy, { width: W() - 42, lineGap: 1.5 });
      }
      doc.moveDown(0.5);
    });
  };
  const solutionsBlock = (qs: PdfQuestion[], title: string) => {
    heading(title, 13, TEAL);
    // Clau ràpida
    const key = qs
      .map((q, i) => `${i + 1}\u00a0${letter(q.options.find((o) => o.is_correct)?.label ?? "-")}`)
      .join("   ");
    doc
      .font("Helvetica-Bold")
      .fontSize(9.5)
      .fillColor(NAVY)
      .text(t(key), L(), doc.y, { width: W(), lineGap: 3 });
    doc.moveDown(0.6);
    qs.forEach((q, i) => {
      const ok = q.options.find((o) => o.is_correct);
      ensure(40);
      doc.font("Helvetica-Bold").fontSize(9.5).fillColor(NAVY);
      doc.text(t(`${i + 1}. ${ok ? `${letter(ok.label)}) ${ok.body}` : "-"}`), L(), doc.y, {
        width: W(),
        lineGap: 1.5,
      });
      if (q.explanation) {
        doc
          .font("Helvetica")
          .fontSize(9)
          .fillColor(MUTED)
          .text(t(q.explanation), L() + 12, doc.y, {
            width: W() - 12,
            lineGap: 1.5,
          });
      }
      doc.moveDown(0.35);
    });
  };

  const topicHeader = (id: string, title: string, sub: string | null) => {
    doc.addPage();
    doc.addNamedDestination(id);
    doc.outline.addItem(t(title));
    const top = doc.page.margins.top - 20;
    doc.rect(0, top - 14, doc.page.width, 6).fill(ACCENT);
    doc
      .font("Helvetica-Bold")
      .fontSize(22)
      .fillColor(NAVY)
      .text(t(title), L(), top + 8, { width: W() });
    if (sub)
      doc
        .moveDown(0.2)
        .font("Helvetica")
        .fontSize(10)
        .fillColor(MUTED)
        .text(t(sub), { width: W() });
    doc.moveDown(0.6);
    rule();
  };

  input.topics.forEach((tp, i) => {
    const n = tp.notes;
    topicHeader(
      `tema-${i}`,
      tp.title,
      n?.page_from ? `Guia d'estudi, pàgines ${n.page_from}-${n.page_to ?? n.page_from}` : null,
    );
    if (n?.outline.length) {
      heading("Índex del tema", 12, TEAL);
      for (const o of n.outline) bullet(`${o.n}. ${o.title}`, "·");
    }
    if (n?.lessons.length) {
      heading("Apunts", 14);
      for (const l of n.lessons) {
        ensure(60);
        doc.moveDown(0.3).font("Helvetica-Bold").fontSize(11.5).fillColor(TEAL);
        doc.text(t(`${l.n}. ${l.title}`), L(), doc.y, { width: W() });
        doc.moveDown(0.2);
        for (const b of l.blocks) {
          ensure(40);
          para(b.text);
          const pages = [...new Set(b.refs.map((r) => r.ref).filter(Boolean))];
          if (pages.length) small(`Guia d'estudi, ${pages.join(" · ")}`);
          doc.moveDown(0.35);
        }
      }
    }
    if (n?.key_ideas.length) {
      heading("Idees força", 14);
      small(
        `Text literal de la Guia d'estudi${n.key_ideas_page ? `, p. ${n.key_ideas_page}` : ""}.`,
      );
      doc.moveDown(0.3);
      for (const k of n.key_ideas) bullet(k);
    }
    if (n?.glossary.length) {
      heading("Glossari", 12, TEAL);
      small("Termes que la guia defineix al glossari del tema: repassa'n la definició a la guia.");
      doc.moveDown(0.2);
      para(n.glossary.join(" · "), {}, 10);
    }
    if (n?.amendments.length) {
      heading("Esmenes oficials", 12, TEAL);
      for (const a of n.amendments) bullet(a.text);
    }
    if (tp.questions.length) {
      doc.addPage();
      heading(`Test del tema (${tp.questions.length} preguntes)`, 14);
      small(mockScoreLine(tp.questions.length, input.penalty));
      doc.moveDown(0.4);
      questionsBlock(tp.questions);
      doc.addPage();
      solutionsBlock(tp.questions, `Solucions · ${tp.title}`);
    }
  });

  input.mocks.forEach((m, i) => {
    topicHeader(
      `simulacre-${i}`,
      m.title,
      `${m.questions.length} preguntes · temps i puntuació com a l'examen real`,
    );
    small(mockScoreLine(m.questions.length, input.penalty));
    doc.moveDown(0.4);
    questionsBlock(m.questions);
    doc.addPage();
    solutionsBlock(m.questions, `Solucionari · ${m.title}`);
  });

  // ---------- Full de respostes ----------
  doc.addPage();
  doc.addNamedDestination("full-respostes");
  doc.outline.addItem("Full de respostes");
  heading("Full de respostes", 18);
  small("Imprimeix-lo tantes vegades com vulguis. Marca una sola opció per pregunta.");
  doc.moveDown(0.6);
  const colW = W() / 3;
  const startY = doc.y;
  for (let q = 0; q < 60; q++) {
    const col = Math.floor(q / 20);
    const row = q % 20;
    const x = L() + col * colW;
    const y = startY + row * 24;
    doc
      .font("Helvetica-Bold")
      .fontSize(10)
      .fillColor(NAVY)
      .text(String(q + 1).padStart(2, " "), x, y + 2, { width: 22 });
    ["a", "b", "c", "d"].forEach((l, j) => {
      const cx = x + 34 + j * 30;
      doc
        .circle(cx, y + 7, 8)
        .lineWidth(0.8)
        .strokeColor(MUTED)
        .stroke();
      doc
        .font("Helvetica")
        .fontSize(8)
        .fillColor(MUTED)
        .text(l, cx - 3, y + 3.5, { width: 8, lineBreak: false });
    });
  }
  doc.y = startY + 20 * 24 + 16;
  doc.x = L();
  para(`Encerts: ______   Errors: ______   En blanc: ______   Nota: ______`, {}, 11);

  // ---------- Peu de pàgina ----------
  const range = doc.bufferedPageRange();
  for (let p = range.start + 1; p < range.start + range.count; p++) {
    doc.switchToPage(p);
    const y = doc.page.height - 40;
    doc.font("Helvetica").fontSize(7.5).fillColor(MUTED);
    doc.text(
      t(`OPOSAPRUEBA · ${input.title} · Ús personal: ${input.licensee}`),
      doc.page.margins.left,
      y,
      { width: W() - 40, lineBreak: false, height: 10 },
    );
    doc.text(String(p + 1), doc.page.width - doc.page.margins.right - 40, y, {
      width: 40,
      align: "right",
      lineBreak: false,
      height: 10,
    });
  }
  doc.end();
  return done;
}
