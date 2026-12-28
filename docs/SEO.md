# SEO y GEO · guía de mantenimiento (ADR-025)

Objetivo: que buscadores (Google, Bing) y asistentes de IA (ChatGPT, Gemini, Perplexity, Copilot, Claude) puedan rastrear las páginas públicas de OPOSAPRUEBA, entenderlas y citarlas. Siempre con datos reales y verificados.

## 1. Interruptor de indexación

`isIndexable()` (`src/lib/seo/site.ts`) es `true` solo si se cumplen todas estas condiciones:

- `PREVIEW_PASSWORD` está vacía.
- `VERCEL_ENV` es `production` o no está definida.
- `NEXT_PUBLIC_SITE_URL` empieza por `https://` y no es localhost.
- `SEO_INDEXABLE` no vale `false`.

Mientras no es indexable, `robots.txt` devuelve `Disallow: /` y todas las páginas llevan `noindex, nofollow`. **Estado actual:** la web es pública desde noviembre de 2026 (`PREVIEW_PASSWORD` borrada en Vercel) y el dominio principal es `https://www.oposaprueba.com`, así que producción es indexable. Si algún día se vuelve a poner contraseña, hay que **redesplegar** al quitarla (`robots.txt` y `sitemap.xml` se generan en el build).

## 2. Qué se sirve

| Recurso       | Ruta            | Notas                                                                                                                                                                                  |
| ------------- | --------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| robots.txt    | `/robots.txt`   | Permite a OAI-SearchBot, ChatGPT-User, PerplexityBot, Claude-SearchBot, Googlebot, Bingbot… Bloquea `/app`, `/admin`, `/api/`, `/auth/`.                                               |
| Sitemap       | `/sitemap.xml`  | Portada, catálogo, calendario, comparativas, hub de simulacros, guías indexables, tests, calculadoras, 17 tipos de psicotécnico y `/entrevista` con sus 5 cuerpos; es, ca y x-default. |
| llms.txt      | `/llms.txt`     | Resumen en Markdown para asistentes de IA (llmstxt.org), con planes, precio de Premium por oposición, metodología y contacto (ADR-075).                                                |
| Imagen social | `/og-image.png` | 1200 × 630. Se regenera con `PW_CHROMIUM_PATH=/opt/pw-browsers/chromium node scripts/seo/render-logo.mjs`.                                                                             |
| Logo          | `/logo-512.png` | Lo usa `Organization.logo` en Schema.org.                                                                                                                                              |
| IndexNow      | `/indexnow.txt` | Devuelve `INDEXNOW_KEY` o la clave pública por defecto. La Action `indexnow.yml` avisa a IndexNow tras cada push a main (ADR-050).                                                     |

## 3. Páginas públicas y contenido

- `/` es la portada, con Organization, WebSite y FAQPage.
- `/oposiciones` es el catálogo. Las búsquedas y los filtros son `noindex` y su canonical apunta al catálogo.
- `/oposiciones/[slug]` es la ficha de cada oposición. Si existe una guía en `src/lib/seo/exam-guides.ts`, muestra datos clave, estructura del examen, fechas, temario (tabla `topics`), psicotécnicos relacionados, preguntas frecuentes y fuentes oficiales. Las fichas «próximamente» sin guía son `noindex, follow`.
- `/oposiciones/[slug]/test` es el test gratis sin registro (ADR-041): 10 preguntas del día de los temas gratis, corregidas al momento y sin guardar nada. Sale en la ficha y en el sitemap si hay al menos 5 preguntas; si no, es `noindex` (o 404 si no hay ninguna). Ataca búsquedas tipo «test oposiciones <nombre>».
- `/oposiciones/[slug]/psicotecnicos` (ADR-063): formato oficial de la prueba de aptitudes, 10 psicotécnicos mezclados de los tipos de esa oposición y enlaces a cada tipo. Solo para oposiciones con psicotécnico y tipos en su guía; la parte de la guía que se muestra se elige en `PSYCHO_PART` (`src/lib/seo/exam-psycho.ts`).
- `/entrevista` y `/entrevista/[cuerpo]` (ADR-092): entrevista personal y test de personalidad por cuerpo (Guardia Civil, Policía Nacional, Mossos, Guardia Urbana y Policía Local). Sus metadatos y JSON-LD viven dentro del propio módulo; el sitemap los toma de `INTERVIEW_CORPS` (`src/lib/interview/corps.ts`).
- `/como-trabajamos` (ADR-075): quién hay detrás, fuentes, revisión, actualización, corrección de errores, precios de Premium por oposición (de `exam_offer`, solo las que lo tienen a la venta) y contacto. AboutPage. Si cambia el proceso, actualizar los textos `seo.about` y `ABOUT_REVIEWED_ON`.
- `/calendario-convocatorias` (Fase 2 SEO): tabla SSR con el estado de las convocatorias de `exam-guides.ts` y `upcoming-dates.ts`, en tres bloques (abiertas, 2026 en curso o celebradas, siguientes pendientes de BOE/DOGC). Textos en `src/lib/seo/call-calendar.ts`. Fecha de revisión visible. En el sitemap (es/ca) con `CALENDAR_REVIEWED_ON`.
- `/comparar` y `/comparar/[slug]`: índice y cinco comparativas de alta intención. Datos coherentes con `exam-guides.ts`. Textos en `src/lib/seo/exam-compare.ts`. FAQPage + ItemList. En el sitemap (es/ca) con `COMPARE_REVIEWED_ON`; los slugs salen de `COMPARE_SLUGS`.
- `/simulacros` (Fase 3 SEO): hub público de simulacros. Textos en `src/lib/seo/simulacros-hub.ts`. En el sitemap (es/ca) con `SIMULACROS_HUB_REVIEWED_ON` y enlace en el pie.
- Datos estructurados de las fichas: WebPage, FAQPage, BreadcrumbList y, si hay Premium a la venta, Course con sus Offer reales (gratis y mensual/anual). Catálogo e índice de psicotécnicos: ItemList + BreadcrumbList.
- `/test/[ley]` (ADR-076): test de una norma con preguntas del día de los temas gratis de su oposición de origen (`src/lib/seo/law-tests.ts`), estructura según el BOE y enlaces a las oposiciones en las que entra. Nunca preguntas Premium. Si la ley no está en ningún tema gratis, se crea un pack gratis pequeño propio (`packSlug`, ADR-077), como `age-aux-ley-39-2015-gratis`. Word y Excel son `kind: "office"` (textos `seo.officeTest`, ADR-078). El índice `/test` lista solo los tests con preguntas suficientes.
- `/oposiciones/[slug]/calcular-nota` (ADR-076): calculadora de aciertos netos frente a la última nota de corte de la guía (`src/lib/seo/score-calculators.ts`). Al publicarse un corte nuevo, actualizar guía y calculadora a la vez (una prueba unitaria lo comprueba).
- `/psicotecnicos` reúne los psicotécnicos. `?tipo=<tipo conocido>` redirige de forma permanente (308) a la URL limpia del tipo (`/ca/psicotecnicos?tipo=antonyms` → `/ca/psicotecnicos/antonimos`); un tipo desconocido o la ausencia de `tipo` siguen sirviendo el índice, con canonical a `/psicotecnicos`.
- `/psicotecnicos/[tipo]` tiene 17 páginas, cada una con entrenador gratuito, método, oposiciones relacionadas, preguntas frecuentes y Quiz/LearningResource. El contenido está en `src/lib/seo/psycho-guides.ts`.

- **Enlaces internos (ADR-119):** cada página gratis de una oposición enlaza a las demás con `ExamResourceLinks` (lista en `src/lib/seo/exam-resources.ts`). Al crear un tipo de página nueva por oposición, añádelo ahí. El pie enlaza todas las fichas, los psicotécnicos y las pruebas físicas.

**Regla:** los datos de examen (plazas, fechas, formato, cortes) solo se añaden si salen de una fuente oficial leída y anotada en `docs/research/`. Hay que actualizar `verifiedOn` cada vez. No se añaden testimonios, valoraciones, precios sin fijar ni cifras de alumnos.

**Añadir una oposición:** se crea su guía en `exam-guides.ts` con `es` y `ca`. Sus psicotécnicos se enlazan en `psychoTypes`. Después se añade su nombre corto en `EXAM_NAMES` (`psicotecnicos/[tipo]/page.tsx`).

## 4. Google Search Console (alta inicial, ya hecha)

1. Entra en https://search.google.com/search-console y añade una propiedad de **dominio** `oposaprueba.com`.
2. Google da un registro TXT. Añádelo en Cloudflare → DNS → `TXT @`. Es la opción recomendada, porque cubre `www` y todos los protocolos.
3. Si prefieres la etiqueta HTML, usa la propiedad de prefijo de URL, copia solo el código del `content` en `GOOGLE_SITE_VERIFICATION` (Vercel) y redespliega.
4. En Sitemaps, envía `https://oposaprueba.com/sitemap.xml`.
5. Con Inspección de URLs, pide la indexación de la portada y de las dos guías.

## 5. Bing Webmaster Tools (también alimenta Copilot y parte de ChatGPT)

1. Entra en https://www.bing.com/webmasters y elige **importar desde Search Console**. Es lo más rápido. También puedes poner el código `msvalidate.01` en `BING_SITE_VERIFICATION`.
2. Envía el sitemap.
3. IndexNow es automático: la GitHub Action `indexnow.yml` envía el sitemap después de cada push a `main`. Para lanzarlo a mano: `SITE_URL=https://www.oposaprueba.com node scripts/seo/indexnow.mjs`.

## 6. Analítica de captación (`/admin/trafico`)

- El proxy (`src/proxy.ts`) clasifica solo las cargas de página completas. No cuenta los prefetch ni las navegaciones internas.
  - Por **origen**: `utm_source` o, si no hay, el dominio del `Referer`. Los canales son buscador, IA, red social, otra web o directo.
  - Por **rastreador**: según el User-Agent.
- Guarda contadores diarios en `traffic_daily` mediante `track_traffic` (solo service_role) y en segundo plano (`waitUntil`). Si falla, la navegación no se entera.
- No guarda cookies, IP, URL de origen completa ni identificadores, así que no requiere consentimiento.
- Limitaciones:
  - Las visitas desde AI Overviews o el modo IA de Google llegan como `google`.
  - Las apps de IA que no envían origen cuentan como `direct`.
  - ChatGPT suele añadir `utm_source=chatgpt.com`, que sí se reconoce.
- Se desactiva con `TRAFFIC_ANALYTICS=off`.

## 7. Comprobaciones

`npm run test` (seo, traffic), `npm run test:db` (traffic) y `npx playwright test tests/e2e/seo.spec.ts`. Tras publicar, revisa estas herramientas:

- Prueba de resultados enriquecidos de Google.
- Validador de Schema.org.
- PageSpeed Insights.
- Inspección de URL de Search Console.

## 8. Revisión semanal (Search Console)

Cada semana, con el Chrome de joel (propiedad de dominio `oposaprueba.com`):

1. Rendimiento → últimos 28 días → pestañas Consultas y Páginas. Anota clics, impresiones, CTR y posición media de las 20 primeras consultas.
2. Consultas con muchas impresiones y CTR bajo (posición 5–20): mejorar el `seoTitle`/`seoDescription` de esa página (en `exam-guides.ts`, `psycho-guides.ts` o `messages/*/seo.sample`).
3. Consultas que no tienen página propia (p. ej. «temario X», «psicotécnicos X»): proponer guía nueva, siempre con datos oficiales verificados.
4. Indexación → Páginas: revisar las «No indexadas» y pedir indexación de las páginas nuevas.
5. Apuntar el resultado en la memoria del proyecto (`seo-geo-oposaprueba`) con la fecha.

- `/calculadora-probabilidad-temas` (ADR-082): probabilidad de que salga un tema estudiado en un sorteo de temas (hipergeométrica). Sin datos de convocatorias. Las páginas de psicotécnicos por oposición tienen FAQ con datos de la guía y se enlazan entre sí y desde `/psicotecnicos`.
- ADR-083: las páginas de psicotécnicos por oposición llevan un ejemplo resuelto fijo por tipo; un título propio por oposición se añade en `PSYCHO_TITLE` (`exam-psycho.ts`), solo con cifras de la guía. `/prueba-fisica` abre con un resumen generado de los datos, muestra las fechas del calendario de la guía (etiqueta con «física») y marca la calculadora como WebApplication.
- ADR-086: la portada enlaza desde su contenido todas las páginas gratuitas («Gratis y sin registro», `src/components/landing/free-resources.tsx`). Una página gratuita nueva debe salir de una de esas listas de datos para aparecer ahí.
- ADR-087: franja «Plazos y fechas oficiales» de la portada en `src/lib/seo/upcoming-dates.ts` (apunta al calendario de la guía, con fecha de caducidad). Al publicar una fecha oficial nueva en una guía, añadirla ahí.
- ADR-101: el sitemap incluye `/entrevista` y sus 5 cuerpos, y cada entrada lleva `x-default` (es) como el HTML. Para subir el CTR de páginas que ya salen en la página 1: título y descripción con «test gratis» y la convocatoria u oferta vigente (prisiones de Cataluña en `exam-guides.ts`; psicotécnicos de Guardia Urbana en `PSYCHO_TITLE` y `PSYCHO_DESCRIPTION` de `exam-psycho.ts`).
- ADR-102: ejemplos resueltos fijos (semillas fijas) para que el rastreador vea contenido estable: dos por tipo en `/oposiciones/[slug]/psicotecnicos` y uno por tipo habitual en `/psicotecnicos` (`HUB_EXAMPLE_TYPES`).
- ADR-107: Guardia Civil y Policía Nacional tienen `/oposiciones/<slug>/psicotecnicos` (tipos en su guía y parte en `PSYCHO_PART`).
- ADR-109: `/psicotecnicos/pdf` (40 ejercicios fijos para imprimir o guardar en PDF, con soluciones; sin registro ni correo). Si cambian los generadores, cambian sus ejercicios.
- ADR-109 (ampliación): `/psicotecnicos/pdf` se enlaza también desde la portada («Gratis y sin registro»), cada `/psicotecnicos/[tipo]` y cada página de psicotécnicos por oposición.
- ADR-123: títulos de series de letras, sinónimos, codificación y porcentajes con «gratis: test resuelto». Partida (28 días a 25/12): pos. 7-10 con 0 clics. Medir el 20/01/2027.
- ADR-124: /oposiciones/mossos-esquadra/psicotecnicos con tabla «Qué aptitudes evalúa» (aptitudes de las bases → nuestros tipos, en `PSYCHO_APTITUDES`) y FAQ propias (`PSYCHO_EXTRA_FAQ`, solo datos de la guía). Partida (28 días a 25/12): 427 impr., pos. 56,5. Medir el 20/01/2027.
- ADR-125: misma tabla y FAQ en Tropa y Marinería (7 factores de las bases, sin nota mínima, sin calculadora), Guardia Civil (41 s por pregunta, nota 0-30 mínimo 12) y Guardia Urbana (0-21, mínimo 10,50). GC y PN no tienen tabla porque sus bases no nombran las aptitudes.
- ADR-126: /calculadora-probabilidad-temas con simulador de sorteo (una tirada o 1.000), título y H1 con «sorteo» y FAQ calculadas. Partida (28 días a 25/12): 323 impr., pos. 61, búsquedas «probabilidad temas oposiciones», «sorteo temas», «simulador sorteo oposiciones», «probabilidad bolas oposiciones». Medir el 20/01/2027.
- ADR-127: canibalización. /psicotecnicos/probabilidad (115 impr., pos. 64) salía para «probabilidad temas/bolas oposiciones», que responde la calculadora. La guía tiene un enlace destacado (`related` en `psycho-guides.ts`) a /calculadora-probabilidad-temas.
- ADR-128: pruebas físicas de la Guardia Urbana (bases 29/2025, base 4.4 y anexo III, leídas el 27/12/2026). `PhysicalGuide` admite `max` por baremo, `weights`, `olderFrom` y `scaleOlder`. Partida: «pruebas fisicas guardia urbana» 25 impr. pos. 70, «preparacion fisica oposiciones guardia urbana (barcelona)» 25 pos. 73-76, sin página propia. llms.txt lista las pruebas físicas. Medir el 20/01/2027.
