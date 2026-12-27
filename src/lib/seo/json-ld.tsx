import { BRAND, absoluteUrl, siteUrl } from "./site";

/**
 * Datos estructurados Schema.org (ADR-025). Solo información real y comprobable:
 * nada de valoraciones, testimonios, cifras de alumnos ni precios sin fijar.
 */
type Thing = Record<string, unknown>;

/** Inserta JSON-LD escapando «<» para que el contenido no pueda cerrar el <script>. */
export function JsonLd({ data }: { data: Thing | Thing[] }) {
  const json = JSON.stringify(data).replace(/</g, "\\u003c");
  return <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: json }} />;
}

/** Perfiles oficiales de la marca (ADR-075). Solo cuentas que gestiona OPOSAPRUEBA. */
export const SOCIAL_PROFILES = [
  "https://www.instagram.com/oposaprueba/",
  "https://www.tiktok.com/@oposaprueba",
];
export const CONTACT_EMAIL = "oposaprueba@gmail.com";

export const orgId = () => `${siteUrl()}/#organization`;
export const websiteId = () => `${siteUrl()}/#website`;

export function organizationLd(description: string): Thing {
  return {
    "@context": "https://schema.org",
    "@type": "EducationalOrganization",
    "@id": orgId(),
    name: BRAND,
    url: siteUrl(),
    logo: `${siteUrl()}/logo-512.png`,
    description,
    areaServed: { "@type": "Country", name: "España" },
    knowsLanguage: ["es", "ca"],
    email: CONTACT_EMAIL,
    sameAs: SOCIAL_PROFILES,
  };
}

export function websiteLd(locale: string, description: string): Thing {
  return {
    "@context": "https://schema.org",
    "@type": "WebSite",
    "@id": websiteId(),
    name: BRAND,
    url: locale === "ca" ? `${siteUrl()}/ca` : siteUrl(),
    inLanguage: locale === "ca" ? "ca-ES" : "es-ES",
    description,
    publisher: { "@id": orgId() },
  };
}

export function breadcrumbLd(items: { name: string; path: string }[], locale: string): Thing {
  return {
    "@context": "https://schema.org",
    "@type": "BreadcrumbList",
    itemListElement: items.map((it, i) => ({
      "@type": "ListItem",
      position: i + 1,
      name: it.name,
      item: absoluteUrl(it.path, locale),
    })),
  };
}

export function faqLd(qas: { q: string; a: string }[]): Thing {
  return {
    "@context": "https://schema.org",
    "@type": "FAQPage",
    mainEntity: qas.map(({ q, a }) => ({
      "@type": "Question",
      name: q,
      acceptedAnswer: { "@type": "Answer", text: a },
    })),
  };
}

/** Ejercicio interactivo gratuito (página de un tipo de psicotécnico). */
export function quizLd(opts: {
  name: string;
  description: string;
  path: string;
  locale: string;
  teaches: string;
}): Thing {
  return {
    "@context": "https://schema.org",
    "@type": ["LearningResource", "Quiz"],
    name: opts.name,
    description: opts.description,
    url: absoluteUrl(opts.path, opts.locale),
    inLanguage: opts.locale === "ca" ? "ca-ES" : "es-ES",
    learningResourceType: "Quiz",
    educationalUse: "practice",
    interactivityType: "active",
    isAccessibleForFree: true,
    teaches: opts.teaches,
    audience: { "@type": "EducationalAudience", educationalRole: "student" },
    provider: { "@id": orgId() },
    publisher: { "@id": orgId() },
  };
}

/** Página guía de una oposición: describe el examen oficial con sus fuentes. */
export function examGuideLd(opts: {
  name: string;
  description: string;
  path: string;
  locale: string;
  about: string;
  dateModified: string;
  citations: { name: string; url: string }[];
}): Thing {
  return {
    "@context": "https://schema.org",
    "@type": "WebPage",
    name: opts.name,
    description: opts.description,
    url: absoluteUrl(opts.path, opts.locale),
    inLanguage: opts.locale === "ca" ? "ca-ES" : "es-ES",
    dateModified: opts.dateModified,
    isPartOf: { "@id": websiteId() },
    publisher: { "@id": orgId() },
    about: { "@type": "Thing", name: opts.about },
    citation: opts.citations.map((c) => ({ "@type": "CreativeWork", name: c.name, url: c.url })),
  };
}

/** Lista de enlaces (catálogo de oposiciones, índice de psicotécnicos). */
export function itemListLd(
  name: string,
  items: { name: string; path: string }[],
  locale: string,
): Thing {
  return {
    "@context": "https://schema.org",
    "@type": "ItemList",
    name,
    numberOfItems: items.length,
    itemListElement: items.map((it, i) => ({
      "@type": "ListItem",
      position: i + 1,
      name: it.name,
      url: absoluteUrl(it.path, locale),
    })),
  };
}

/**
 * Preparación online de una oposición como Course con sus ofertas reales
 * (ADR-075): plan gratis y Premium mensual/anual tal como se ven en la ficha.
 * Sin valoraciones ni cifras de alumnos.
 */
export function courseLd(opts: {
  name: string;
  description: string;
  path: string;
  locale: string;
  free: boolean;
  prices: { amountCents: number; currency: string; interval: "month" | "year" }[];
}): Thing {
  const url = absoluteUrl(opts.path, opts.locale);
  const offers: Thing[] = [];
  if (opts.free)
    offers.push({ "@type": "Offer", category: "Free", price: 0, priceCurrency: "EUR", url });
  for (const p of opts.prices)
    offers.push({
      "@type": "Offer",
      category: "Subscription",
      price: (p.amountCents / 100).toFixed(2),
      priceCurrency: p.currency.toUpperCase(),
      url,
      priceSpecification: {
        "@type": "UnitPriceSpecification",
        price: (p.amountCents / 100).toFixed(2),
        priceCurrency: p.currency.toUpperCase(),
        unitCode: p.interval === "year" ? "ANN" : "MON",
      },
    });
  return {
    "@context": "https://schema.org",
    "@type": "Course",
    name: opts.name,
    description: opts.description,
    url,
    inLanguage: opts.locale === "ca" ? "ca-ES" : "es-ES",
    provider: {
      "@id": orgId(),
      "@type": "EducationalOrganization",
      name: BRAND,
      url: `${siteUrl()}/`,
    },
    ...(offers.length ? { offers } : {}),
    // Solo la modalidad: no se publican horas ni calendario que no existan.
    hasCourseInstance: { "@type": "CourseInstance", courseMode: "online" },
  };
}

/** «Cómo trabajamos» (ADR-075): AboutPage sobre la organización, con fecha de revisión. */
export function aboutPageLd(opts: {
  name: string;
  description: string;
  path: string;
  locale: string;
  dateModified: string;
}): Thing {
  return {
    "@context": "https://schema.org",
    "@type": "AboutPage",
    name: opts.name,
    description: opts.description,
    url: absoluteUrl(opts.path, opts.locale),
    inLanguage: opts.locale === "ca" ? "ca-ES" : "es-ES",
    dateModified: opts.dateModified,
    isPartOf: { "@id": websiteId() },
    about: { "@id": orgId() },
    publisher: { "@id": orgId() },
  };
}

/** Calculadora gratuita en el navegador (ADR-076). */
export function calculatorLd(opts: {
  name: string;
  description: string;
  path: string;
  locale: string;
}): Thing {
  return {
    "@context": "https://schema.org",
    "@type": "WebApplication",
    name: opts.name,
    description: opts.description,
    url: absoluteUrl(opts.path, opts.locale),
    inLanguage: opts.locale === "ca" ? "ca-ES" : "es-ES",
    applicationCategory: "EducationalApplication",
    operatingSystem: "Web",
    isAccessibleForFree: true,
    offers: { "@type": "Offer", price: 0, priceCurrency: "EUR" },
    publisher: { "@id": orgId() },
  };
}
