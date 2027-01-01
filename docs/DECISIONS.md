# Registro de decisiones (ADR)

## ADR-001 · Stack principal (2026-11-02)

**Decisión:** Next.js 16 (App Router) + TypeScript + Tailwind 4 + Supabase (Postgres/Auth/RLS) + Zod + next-intl + Vitest + Playwright; Stripe en Hito 5.
**Motivo:** stack preferido por joel; un solo lenguaje; Supabase da auth + BD + RLS gestionados, ideal para una persona.
**Consecuencias:** autorización en BD (RLS) como fuente de verdad.

## ADR-002 · Marca provisional "Aprobia" (2026-11-02)

**Decisión:** nombre neutro derivado de "aprobar", logo monograma sin simbología policial ni institucional.
**Pendiente:** comprobar disponibilidad de marca (OEPM/EUIPO) y dominio antes del lanzamiento (requiere a joel).

## ADR-003 · Pila local compatible con Supabase sin Docker (2026-11-02)

**Contexto:** en el contenedor cloud Docker funciona pero no puede descargar imágenes (Docker Hub 429, ECR/GHCR 403), así que `supabase start` no es viable. Sí se pueden descargar binarios de GitHub Releases.
**Decisión:** `scripts/stack/` con PostgreSQL 16 del sistema + binarios oficiales de GoTrue (supabase/auth v2.180.0), PostgREST v13.0.4 y Mailpit v1.27.10, más una pasarela Node que reproduce las rutas `/auth/v1` y `/rest/v1`. `bootstrap.sql` crea roles de Supabase (anon, authenticated, service_role, authenticator, supabase_auth_admin).
**Consecuencias:** E2E reales (emails incluidos) sin servicios externos. Las migraciones siguen siendo compatibles con Supabase CLI. Diferencias: sin Storage/Realtime/Edge Functions locales (no se usan aún).

## ADR-004 · Middleware en `src/proxy.ts` (2026-11-02)

Next 16 renombra `middleware` a `proxy` (runtime Node). Combina next-intl y el refresco de sesión de Supabase.

## ADR-005 · Componentes estilo shadcn escritos a mano (2026-11-02)

El registro `ui.shadcn.com` está bloqueado por la política de red del entorno. Se replican los patrones (Radix + CVA + `cn`) en `src/components/ui`. `npx shadcn add` puede usarse más adelante en un entorno con acceso.

## ADR-006 · i18n con prefijo solo para catalán (2026-11-02)

`localePrefix: "as-needed"`: castellano en `/`, catalán en `/ca`. Slugs en castellano en ambos idiomas por ahora (I18N-002 para localizarlos).

## ADR-007 · Cache Components desactivado (2026-11-02)

El scaffold de Next 16.4 activa `cacheComponents`. Casi todas las páginas dependen de cookies (sesión) y la integración con next-intl añade complejidad. Se desactiva y se reevaluará antes de Next 17 (tarea PERF-002).

## ADR-008 · Respuestas correctas solo en servidor (2026-11-02)

Alumnos y anon no tienen acceso a `questions`/`question_options`; el consumo se hace mediante funciones SECURITY DEFINER que omiten `is_correct` y corrigen en servidor.

## ADR-009 · Publicación solo con revisión humana, garantizada en BD (2026-11-02)

Trigger de transición de estados + `reviewed_by` obligatorio para publicar. Cumple la regla "contenido IA nunca se publica automáticamente como verificado".

## ADR-010 · Seed sin datos de convocatorias (2026-11-02)

El seed solo incluye nombres de organismos y cuerpos públicos; todas las oposiciones como `coming_soon`. Fechas, plazas, requisitos y URLs se añadirán con fuentes verificadas.

## ADR-011 · Integraciones MCP (2026-11-02)

Evaluadas: GitHub (ya disponible en el entorno, sin repositorio asignado a este proyecto), Supabase MCP (requiere cuenta → autorización), Stripe MCP (requiere cuenta → autorización), Playwright (se usa la librería directamente; MCP innecesario). No se añade `.mcp.json` hasta que joel autorice conectar cuentas.

## ADR-012 · Psicotécnicos generados con semilla y corrección por regeneración (2026-11-02)

**Decisión:** los generadores son funciones puras `generate(seed, difficulty)`. El cliente recibe solo la vista pública (términos y opciones); el servidor corrige regenerando el ítem desde la semilla.
**Motivo:** respuesta nunca expuesta antes de contestar, sin almacenar ítems, reproducible para auditoría y tests de propiedades (5.000 semillas verificadas sin ambigüedad).
**Consecuencias:** cuando exista historial (LRN-001) se guardará `(tipo, seed, difficulty, elección, acierto, tiempo)`.

## ADR-013 · Funciones de administración sobre auth.users (2026-11-02)

El email del alumno vive en `auth.users`, no expuesto por la API. El panel lo consulta mediante funciones SECURITY DEFINER (`admin_list_users`, `admin_get_user`, `admin_set_user_status`) que exigen `is_admin()` y registran en `audit_log`. Sin service role en la app.

## ADR-014 · Resultados de práctica escritos solo por el servidor (2026-11-02)

**Decisión:** el alumno solo lee sus resultados (RLS). Las escrituras pasan por funciones SQL ejecutables solo por `service_role`, llamadas desde Server Actions después de corregir regenerando el ítem desde la semilla y comprobar que lo mostrado coincide (`samePresentation`). El tiempo lo mide la BD.
**Motivo:** con escritura directa o RPC accesible al alumno se podrían falsear aciertos y tiempos (y en el futuro rankings).
**Consecuencias:** primer uso del cliente service role (`src/lib/supabase/service.ts`, `server-only`), limitado a esas dos funciones. Los resultados anónimos de la demo nunca se guardan ni se asocian a una cuenta.

## ADR-015 · La titular aprueba el contenido (DEC-002) (2026-11-02)

Aprobar, rechazar, publicar y archivar exigen rol `owner` en la base de datos, no solo en la interfaz. Editores y admins redactan, importan (siempre como borrador) y envían a revisión. Los generadores de psicotécnicos no pasan por este flujo porque su solución es verificable automáticamente (ADR-012).

## ADR-016 · Tienda basada en concesiones de acceso (2026-11-02)

**Decisión:** todo acceso a contenido de pago se resuelve con `has_product_access()` sobre `access_grants` y `subscriptions`. Compras (Stripe, cuando se autorice), suscripción Premium y concesiones manuales crean concesiones; la app no conoce la pasarela.
**Motivo:** un único punto de control, pruebas sin pagos reales y cambio de pasarela sin tocar el contenido. Un único banco de preguntas alimenta packs, simulacros y PDF (`product_items`).
**Consecuencias:** los pedidos se conservan sin datos personales al borrar la cuenta (obligaciones contables). Los precios se guardan en céntimos con histórico.

## ADR-017 · Registro de generadores de psicotécnicos (2026-11-02)

Contrato común `PsychoGenerator { generate, verify }` con presentación genérica (`sequence`, `text`, `analogy`, `matrix`, `figure`, `grid`) y tokens (`w:` palabra traducible, `g:` figura SVG, `p:` pieza). Siete tipos: series, letras (27 letras con Ñ), numérico, analogías (vocabulario curado es/ca), matrices (reglas por atributo con detección de ambigüedad), espacial (piezas quirales sin simetría) y atención. Cada verificador recalcula la solución y rechaza ítems ambiguos u opciones duplicadas; los tests manipulan soluciones para comprobar que se detectan.

## ADR-018 · Identidad visual «cuaderno con método» y panel en dos niveles (2026-11-03)

**Decisión:** a petición de joel, rediseño de portada y panel del alumno sin dependencias nuevas: tokens `highlight` (marcador) e `ink` (franjas marinas), fondo cuadriculado, componentes `Section`/`SectionHeader`, `IconBadge`, `ProgressRing`/`Meter`/`DayBars` y `AppNav`. El panel prioriza «Continuar practicando», progreso y repaso de errores; lo demás pasa a «Más opciones». El turquesa se oscurece a #0A7A70 para cumplir AA.
**Motivo:** todo eran tarjetas iguales con texto; no quedaba claro dónde mirar ni qué hacer.
**Consecuencias:** las demás pantallas se migrarán al mismo sistema tras la revisión de joel. La rama del rediseño no se despliega sola en Vercel (`vercel.json`, `git.deploymentEnabled` para `claude/**`). La portada no muestra testimonios ni cifras; los valores de ejemplo van marcados como tales.

## ADR-019 · Fichas de estudio literales por tema (2026-11-03)

**Decisión:** cada tema tiene una ficha (`topic_notes`) con el índice, las «Idees força», el glosario y las esmenes oficiales, **copiados literalmente** de la Guia d'estudi con sus páginas. Se extraen con `scripts/content/extract-topic-notes.mjs` y se comprueban contra el texto con `verify-excerpts.mjs`. No hay redacción propia, salvo el texto de las esmenes, que resume el PDF oficial de correcciones. Entran en borrador y solo la titular las aprueba y publica (`review_topic_notes`, también dentro de «Aprobar y publicar todo»). Cualquier cambio de contenido en una ficha aprobada o publicada la devuelve a revisión. Las publicadas son gratuitas para cualquier alumno registrado (`/app/temario`).
**Motivo:** el alumnado solo tenía preguntas y nada para estudiar. Copiar el resumen oficial no inventa nada y se verifica de forma automática.
**Consecuencias:** las fichas muestran el texto en catalán (`lang="ca"`). Si joel quiere ponerlas de pago, basta con cambiar la política RLS por `has_product_access`. La guía completa no se reproduce: la ficha enlaza al PDF oficial con la página exacta.

## ADR-020 · Segunda oposición: Auxiliar Administrativo del Estado con fuentes del BOE (2026-11-04)

**Decisión:** tras Mossos, se abre **Auxiliar Administrativo del Estado** (ingreso libre, C2). Es la de más demanda estable entre las candidatas (46.798-54.136 convocados al año frente a 27.614 de Guardia Civil y ~37.000 solicitudes de Policía Nacional). Correos junta más gente cuando convoca, pero no convoca desde 2022 y su temario es material interno, difícil de verificar. Además, el examen incluye 30 psicotécnicas y el temario son leyes del BOE, citables literalmente. Fuentes y cifras en `docs/research/auxiliar-estado-fuentes.md`.
Como `boe.es` no es accesible desde el contenedor, el texto consolidado se toma de la réplica `legalize-dev/legalize-es` (API de datos abiertos del BOE). Cada pregunta y cada ficha enlazan al texto oficial `boe.es/buscar/act.php?id=…`. El formato compacto, `build.py` (que comprueba las citas literales) y las leyes están en `/mnt/project-files/aprobia/fuentes-oficiales/auxiliar-estado/`. Los slugs de los temas son `age-aux-b1-NN-…` (Bloque II: `age-aux-b2-`), así los packs y simulacros filtran por prefijo.
Los simulacros entrenan la parte 1 del ejercicio único por separado (30 Bloque I y 30 psicotécnicas, −1/3, 25 min cada uno). `config.item_types` limita los tipos de psicotécnico al formato de cada oposición.
**Publicación:** joel pidió expresamente publicarlo («súbelos y publícalos»). `supabase/preview/15-publicar-auxiliar-estado.sql` hace lo mismo que el botón de lotes, a nombre de la titular y con auditoría, y deja fuera las dudosas.
**Consecuencias:** faltan los temas 6 y 10 y el Bloque II (CNT-013). Las fichas de la AGE son artículos literales sin glosario. La pantalla de temario agrupa por «Bloque» fuera de Mossos.

## ADR-021 · Fuentes web oficiales para la ofimática y la UE (2026-11-04)

**Decisión:** el Bloque II (Windows 11 y Microsoft 365) y el tema de la UE no tienen texto en el BOE. Se usan solo páginas oficiales: soporte de Microsoft en español (support.microsoft.com/es-es y learn.microsoft.com/es-es), EUR-Lex (TUE y TFUE consolidados, DOUE C 202 de 2016) y la página de la ONU sobre los ODS. Se registran en `fuentes-web.json` y se citan literalmente, igual que las leyes (`build.py --check`).
**Límite conocido:** el contenedor no puede descargar esas webs. La herramienta de lectura solo devuelve fragmentos literales cortos, así que `web/<CLAVE>.md` guarda extractos, no la página entera. La comprobación garantiza que cada cita coincide con lo capturado, pero no sustituye a cotejarla con la página. Las preguntas que dependen de la versión, del idioma del teclado o de datos de los Tratados ya cambiados llevan nota y no se publican sin revisión.
**Consecuencias:** las preguntas de ofimática evitan los atajos con letra, que cambian con el idioma, y preguntan por cintas, menús, conceptos y teclas de función. Cuando Microsoft cambie una página, hay que capturarla de nuevo y regenerar con `build.py`.

## ADR-022 · Calibración con los exámenes reales del INAP y simulacro por partes (2026-11-04)

**Decisión:** se leyeron los exámenes de ingreso libre 2025 y 2024 en el Chrome de joel. El análisis está en `docs/research/auxiliar-estado-examenes.md`. Las psicotécnicas reales no se parecían a nuestro simulacro: había verbales (sinónimos, antónimos, ortografía), numéricas con importes (porcentajes, ecuaciones, probabilidad, series, códigos binarios) y 12 de tablas. Por eso:
(1) Se añaden 5 generadores: `percentages`, `equations`, `probability`, `codes` y `tables`. Con ellos llega la presentación `table`, opciones con coma decimal y tests con los casos del examen real.
(2) `config.item_types` admite un objeto `{tipo: cantidad}`: bloques por tipo, dificultad creciente dentro de cada bloque y orden fijo del registro, porque jsonb no conserva el orden de las claves. Sin `item_types`, los simulacros siguen con los 7 tipos generales (Mossos no cambia).
(3) Nuevo `mock_exam` con `kind: "sections"`. Recibe `config.parts` (banco por prefijo de temas o psicotécnicos generados) y `config.cutoffs`. Se abre con `mock_start_sections` y `mock_submit` guarda `part_results`: directa, corte y calificación de 0 a 50 según la fórmula del INAP. Se supera si cada parte llega a su corte.
**Consecuencias:** el pack de Auxiliar incluye el simulacro completo del ejercicio único (110 preguntas, 90 min, cortes de 2025: 29 y 21,33). Los cortes cambian cada año, así que hay que actualizarlos en el producto. Siguen pendientes las verbales, que necesitan un banco revisado con el DLE en el Chrome de joel.

## ADR-023 · Marca OPOSAPRUEBA y titulares con serifa (2026-11-04)

**Decisión:** a petición de joel, la marca pasa de «Aprobia» a **OPOSAPRUEBA** en la interfaz, los títulos, los metadatos, el manifiesto, los correos locales y la documentación activa. Se mantienen los identificadores técnicos (`package.json`, el proyecto `aprobia-preview` de Supabase, los correos `@aprobia.test`, el dominio de Vercel y las migraciones). Los titulares pasan a Source Serif 4 para un formato más serio. El diseño de ADR-018 se mantiene.
**Motivo:** joel probó una portada más interactiva y prefirió el diseño anterior; solo quería el nombre nuevo y una letra más seria.
**Consecuencias:** el nombre del remitente y las plantillas de correo de Supabase cloud se cambian en su panel, fuera del repositorio. Queda pendiente verificar el registro de marca y el dominio (DEC-005).

## ADR-024 · Portada a todo el ancho con apariciones al desplazarse (2026-11-04)

**Decisión:** a petición de joel, la web usa un contenedor ancho (`.wrap`, hasta 1600 px). La portada anima cada sección al bajar con efectos variados, inspirados en speak.com. Se usa IntersectionObserver para las apariciones y scroll-driven animations para la deriva y el crecimiento de la franja. El diseño y el contenido de ADR-018 no cambian.
**Motivo:** que la página no se vea siempre igual al recorrerla y aproveche las pantallas grandes.
**Consecuencias:** `html` y `body` llevan `overflow-x: clip` para que los efectos laterales no generen scroll horizontal. Todo queda estático con «reducir movimiento».

## ADR-025 · SEO y GEO: rastreable solo en producción y con datos oficiales verificados (2026-11-04)

**Decisión:** a petición de joel, la web se prepara para buscadores y asistentes de IA (ChatGPT, Gemini, Perplexity) sin cambiar funciones existentes:
(1) `robots.txt`, `sitemap.xml` (con hreflang es/ca) y etiquetas `robots` dependen de `isIndexable()`: solo se indexa en producción, con `https` y **sin** `PREVIEW_PASSWORD`. Mientras haya contraseña, robots.txt bloquea todo y todas las páginas son `noindex`, así que al quitarla (y redesplegar) se abre sola.
(2) Cada página pública tiene canonical, hreflang (es, ca, x-default), Open Graph e imagen para compartir. Zonas privadas, acceso, legales en borrador, búsquedas del catálogo y fichas «próximamente» sin guía son `noindex`.
(3) Guías públicas en `/oposiciones/[slug]` (Mossos y Auxiliar del Estado) y 12 páginas `/psicotecnicos/[tipo]` con entrenador gratuito, método y preguntas frecuentes. Los datos de examen salen de `docs/research/` (fuentes oficiales leídas el 03-04/11/2026) y llevan fecha de verificación y enlaces. El contenido largo vive en `src/lib/seo/*.ts` con sus dos idiomas; las etiquetas de la interfaz, en `messages`.
(4) Schema.org: EducationalOrganization, WebSite, FAQPage, BreadcrumbList, WebPage con `citation` y LearningResource/Quiz. Sin valoraciones, testimonios, precios ni cifras de alumnos.
(5) `/llms.txt` resume la academia para asistentes de IA.
(6) Analítica propia de captación: el proxy clasifica la página de entrada por origen (buscador, IA, red social, otra web, directo) y los rastreadores por User-Agent, y suma contadores diarios en `traffic_daily` con la clave de servicio (`track_traffic`, solo service_role). Sin cookies, IP ni identificadores: no requiere consentimiento. Se consulta en `/admin/trafico`.
(7) Verificación de Google Search Console y Bing por variables de entorno (`GOOGLE_SITE_VERIFICATION`, `BING_SITE_VERIFICATION`) e IndexNow (`INDEXNOW_KEY`, `/indexnow.txt`, `scripts/seo/indexnow.mjs`).
**Motivo:** aumentar la visibilidad orgánica y las opciones de aparecer como fuente citada por asistentes de IA, sin inventar nada (CONTENT_POLICY) y sin exponer la preview privada.
**Consecuencias:** al cambiar una convocatoria hay que actualizar `src/lib/seo/exam-guides.ts` y su documento de investigación. Los rastreadores de entrenamiento (GPTBot, ClaudeBot, CCBot, Google-Extended) están permitidos por la regla general: bloquearlos es una decisión de negocio pendiente de joel. Google no distingue en el origen las visitas de AI Overviews o del modo IA.

## ADR-026 · Dominio oposaprueba.com y correos con Resend (2026-11-04)

**Decisión:** joel conectó `oposaprueba.com` (Cloudflare, DNS en gris) a Vercel y cambió `NEXT_PUBLIC_SITE_URL` y las URLs de Supabase Auth. Los correos de la web (confirmación, contraseña, enlaces) saldrán de `no-responder@oposaprueba.com` mediante el SMTP de Resend (gratis hasta 3.000 al mes, región UE). Las plantillas con la marca están en `supabase/email-templates/` y se pegan en el panel de Supabase. Los enlaces usan `/auth/confirm` con `token_hash`. Para el contacto, `hola@oposaprueba.com` reenvía a un Gmail con Cloudflare Email Routing.
**Motivo:** el SMTP de serie de Supabase solo envía unos pocos correos por hora a direcciones del equipo, así que no sirve para alumnos reales.
**Consecuencias:** los correos de promoción solo se enviarán a quien lo acepte de forma explícita y siempre con enlace de baja (LSSI y RGPD). La casilla de consentimiento ya existe en _Mi perfil_ (`marketing_consent`); el envío de promociones está pendiente. Las plantillas se generan con `scripts/email/build-templates.mjs` y llevan el logo `public/brand/email-logo.png`. _Mi perfil_ permite cambiar la contraseña y el correo; ambos piden la contraseña actual y el cambio de correo se confirma por enlace.

## ADR-027 · Cobros con Stripe Checkout y webhook idempotente (2026-11-03)

**Decisión:** a petición de joel («¿puedes hacerlo tú todo?»), pagos en modo de pruebas con Stripe Checkout alojado y `price_data` (el importe sale de `product_prices`; no hay que crear productos en Stripe). El acceso lo dan el webhook firmado y la confirmación al volver de Stripe, ambos idempotentes, mediante funciones `billing_*` ejecutables solo por `service_role`. Las suscripciones se releen en Stripe en cada aviso. Portal de clientes de Stripe para tarjeta, facturas y baja. Casilla obligatoria de acceso inmediato y renuncia al desistimiento.
**Motivo:** la tarjeta nunca toca Aprobia (fuera de PCI), un único sitio donde se fija el precio (el panel) y pruebas completas sin cuenta de Stripe.
**Consecuencias:** sin `STRIPE_SECRET_KEY` todo sigue desactivado. Una clave `sk_live_` se ignora salvo `STRIPE_LIVE_ENABLED=true` (DEC-003: cobros reales solo con autorización). Las compras únicas dan acceso sin caducidad (`ends_at` nulo) mientras joel no decida otra cosa. Pasos de joel en docs/PAGOS.md.

## ADR-028 · Administrativo del Estado, Justicia y Policía Nacional con el flujo de Auxiliar (2026-11-04)

**Decisión:** a petición de joel («ves buscando temarios de otras opos, para ir preparando, verificando y publicando» y «Revisa y rellenas todas las opos posibles»), se abren tres oposiciones más con el mismo flujo que Auxiliar (ADR-020): preguntas originales con artículo y cita literal comprobada por `build.py --check`, fichas literales y publicación por SQL de la preview.
(1) **Administrativo del Estado** (BOE-A-2025-26262, Anexo III, 2.512 plazas): solo se redactan los temas propios (`age-adm-*`, bloques III-V); los temas de Auxiliar (`age-aux-*`) se enlazan a esta oposición (`exam_body_topics` y `question_exam_bodies`), porque el programa los incluye.
(2) **Auxilio Judicial y Tramitación Procesal** (Orden PJC/1549/2025, BOE-A-2025-27053): un banco común `jus-*` para las dos (`meta.also_exams`, nuevo en `to-sql`, `notes-to-sql` y `load-questions`) y `justra-24-recursos` solo para Tramitación; la ofimática de Tramitación (temas 32-37) es la de Auxiliar.
(3) **Policía Nacional, Escala Básica** (BOE-A-2026-15055): temas 1-26 (Ciencias Jurídicas) con preguntas de **3 opciones** y error −1/2, como el examen. Ciencias Sociales y Técnico-Científicas quedan pendientes hasta tener una fuente oficial citable.
**Motivo:** son las oposiciones con más aspirantes que reutilizan las leyes ya preparadas. Guardia Civil va después porque su examen de 2026 ya se hizo.
**Consecuencias:** las convocatorias se leyeron en el Chrome de joel (WebFetch corta el BOE a ~100.000 caracteres y `boe.es` no es accesible desde el contenedor). Programas literales en `docs/research/*-programa.md`; leyes y formato compacto en `/mnt/project-files/aprobia/fuentes-oficiales/{administrativo-estado,justicia,policia-nacional}/`. Los simulacros por partes admiten 9 bloques de temas como máximo.

## ADR-029 · Guardia Civil con el mismo flujo de fuentes oficiales (2026-11-05)

**Decisión:** a petición de joel («Sigue», tras «Sube todo y verifica las dudosas»), Guardia Civil (Escala de Cabos y Guardias) se prepara como las anteriores: convocatoria leída en el BOE (Resolución 160/38243/2026, BOE-A-2026-9982) y temario oficial de la web de la Guardia Civil (actualizado 2024), 25 bloques (`gc-*`) con preguntas de **4 opciones** y cita literal de 41 normas del BOE (réplica legalize-es) comprobada por `build.py --check`. Productos: pack de test, simulacro de 100 preguntas (90 min, −1/3, nota 0-100, aprobado 50) y pack completo; `33-` publica.
**Motivo:** es la oposición con más plazas pendiente (3.240) y reutiliza buena parte de las leyes ya preparadas.
**Consecuencias:** la penalización −1/3 se deduce de la fórmula oficial (variables A, E y N=4; la fórmula es una imagen en el BOE). Los temas sin norma oficial publicada (instituciones internacionales, topografía, historia, CCN-CERT, inglés y lengua) y las normas que no están en el BOE consolidado quedan fuera y se anuncian así en el pack. Las pruebas E2E de ficha «próximamente» pasan a Guardia Urbana de Barcelona.

## ADR-030 · Guardia Civil: todo el temario, también lo que no está en el BOE consolidado (2026-11-05)

**Decisión:** a petición de joel («No dejes fuera nada que pueda entrar en examen»), se cubren todos los apartados del temario oficial 2024 (PDF de la web de la Guardia Civil) con fuentes oficiales no consolidadas: BOE diario (Convención contra la tortura, Protocolo, Estatuto del Consejo de Europa, Tratado del Atlántico Norte, RD 421/2004), EUR-Lex (TUE, TFUE, Carta de Derechos Fundamentales, Directiva 2012/27/UE, Reglamento 952/2013 en los títulos que fija el temario), webs oficiales (ONU, ACNUDH, organismos internacionales, guardiacivil.es, CCN-CERT, IGN) y la RAE (DPD). Cada fuente web se guarda con texto literal en `web/CLAVE.md` + `web/CLAVE.json` y `build.py --check` comprueba las citas. 22 bloques nuevos (+430 preguntas; 928 de Guardia Civil en la BD).
**Motivo:** el examen puede preguntar cualquier apartado del temario; dejarlo fuera restaba valor al pack.
**Consecuencias:** inglés, ortografía y gramática son pruebas aparte y usan el prefijo `gcl-` (no entran en el simulacro de conocimientos `gc-`); tienen su pack y un simulacro de inglés de 20 preguntas (mínimo 8). Las preguntas de inglés no tienen norma que citar (`excerpt_status = sin_cita`); explican la regla. Avisos de vigencia en las explicaciones: la Directiva 2012/27/UE está derogada desde el 12/10/2025 por la 2023/1791, el Reglamento 952/2013 vale hasta el 20/09/2027, y de la Orden PRE/422/2013 y del RD 1649/1998 solo se pregunta lo que sigue vigente tras el RD 207/2024 y la LO 12/1995. Sin fuente oficial abierta: unidades centesimales y milésimas, y planos acotados como sistema (solo puntos acotados).

## ADR-031 · Psicotécnicos solo donde la convocatoria los incluye (2026-11-05)

**Decisión:** joel vio psicotécnicos en Auxilio Judicial, que no tiene esa prueba. La lista `examHasPsycho` (src/lib/catalog/exam-format.ts) marca las oposiciones con prueba psicotécnica oficial (Mossos, Auxiliar del Estado, Policía Nacional, Guardia Civil y policías locales). En las demás, el plan semanal pasa ese tiempo al temario y no propone sesiones ni simulacros de psicotécnicos, y la ficha de la oposición no los anuncia.
**Motivo:** no prometer ni planificar pruebas que el examen real no tiene.
**Consecuencias:** al añadir una oposición hay que decidir si va en la lista según su convocatoria. La sección general /psicotecnicos sigue abierta para todos.

## ADR-032 · Prisiones de Cataluña: oposición autonómica en catalán (2026-11-05)

**Decisión:** a petición de joel («Hazla tambn y añade la»), se añade el cos tècnic d'especialistes, escala de serveis penitenciaris de la Generalitat (C1), con la convocatoria JU033 (Resolució JUS/2335/2025, DOGC 9439) como referencia. No es Ayudantes de II.PP. del Estado: en Cataluña las prisiones están transferidas. Las preguntas y fichas se redactan en **catalán** (locale `ca`), como el examen; la cita `X:` queda literal en el idioma de la norma (castellano en el BOE, catalán en DOGC y circulares). Prefijos `pcat-` (test de coneixements, 25 temas) y `pcatsup-` (supòsit pràctic, 3 bloques de casos). 595 preguntas y 25 fichas; 4 con nota de duda quedan en borrador.
**Motivo:** el examen real es en catalán y mezcla normativa estatal (LOGP, RP, CP, LECrim) con la propia de la Generalitat (Decret 329/2006, circulares de Justícia, RisCanvi).
**Consecuencias:** dos simulacros con el formato oficial: 60 preguntas (−1/4, nota 0-15, mínimo 7,5) y 25 de supuesto (−1/4, nota 0-20, mínimo 10). No hay psicotécnico puntuable, así que no entra en `examHasPsycho`. El simulacro de 60 reparte 15 preguntas de la parte general y 45 de la específica con `config.quotas` (ADR-033). Las webs de gencat bloquean robots: se leyeron en el Chrome de joel.

## ADR-033 · Simulacros calcados a los exámenes reales: cupos por tema y cortes reales (2026-11-05)

**Decisión:** joel pidió revisar «oposición por oposición… lo que realmente ha entrado» para que los alumnos practiquen con eso. Se leyeron los exámenes oficiales publicados de cada oposición (informes en `/mnt/project-files/aprobia/examenes-reales/`) y:

- Nuevo `config.quotas` en los simulacros normales (`[{topic_prefix, questions}]`, migración `20261105000100_mock_quotas`): saca de cada tema el número de preguntas del examen real, sin repetir, y baraja el orden. Los simulacros por partes admiten hasta 60 entradas para repartir tema a tema.
- Cortes reales donde el nuestro engañaba: Policía Nacional 7 sobre 10 (corte 2026: 7,05) y Administrativo parte 1, 23 sobre 50.
- Simulacros nuevos: segunda parte de Administrativo (tipo supuesto, corte 33/50), ofimática de Tramitación (tercer ejercicio, 20 preguntas, mínimo 10) y completo de Policía Nacional (temas 1-45).
  **Motivo:** el sorteo uniforme por prefijo sobrerrepresentaba temas que apenas caen (p. ej. organización en Tramitación) y un aprobado en 5 daba falsa seguridad.
  **Consecuencias:** los repartos son la media de los exámenes publicados (en Guardia Civil y Policía Nacional, una estimación porque no se publican los cuadernillos) y hay que revisarlos con cada convocatoria. Cada cupo exige preguntas publicadas suficientes (`mock_quotas_ready`). No se reproducen los casos prácticos con enunciado común, las rejillas de ortografía de Guardia Civil ni las preguntas de reserva.

## ADR-034 · Exámenes réplica en lugar de reproducir los cuadernillos oficiales (2026-11-05)

**Decisión:** joel pidió poder practicar con «test reales de exámenes anteriores o algunos hechos pero que sean iguales». Los cuadernillos no se reproducen (el tribunal de Mossos los declara sujetos a propiedad intelectual y la regla del proyecto es redacción original): se hace una **réplica pregunta a pregunta** de cada examen oficial publicado (misma norma, mismo artículo, mismo tipo y orden, redacción y distractores propios; si la norma cambió, la versión vigente) en un tema propio (`*-examen-*`), con un simulacro que saca todas sus preguntas publicadas con el formato y los cortes reales (ajustados en proporción si alguna réplica sigue en revisión) y enlaza el examen oficial.
**Motivo:** practicar con lo mismo que cayó sin copiar texto protegido.
**Consecuencias:** cada convocatoria nueva con cuestionario publicado pide su réplica. Policía Nacional y Guardia Civil no publican cuestionarios: siguen con el simulacro por reparto. Un prefijo de tema no puede ser prefijo de otro tema que no deba entrar en el mismo cupo (por eso `jus-examen-2026-auxilio-test` y `justra-examen-2026-test`). La actualidad de Mossos (`mossos-d-actualitat`) caduca y hay que renovarla cada trimestre.

## ADR-035 · Premium por oposición, 3 temas gratis y packs de intentos (2026-11-05)

**Decisión:** joel vio que el alumno gratis no podía probar ni una pregunta de test y pidió «de cada oposición dejar 3 temas gratuitos», «solo una suscripción por oposición» y productos sueltos «rollo pack de 10 psicotécnicos» o más exámenes de una oposición concreta. Migración `20261105000200_exam_premium` (preview `47-`):

- **Premium por oposición:** una suscripción con `exam_body_id` da acceso solo a lo `included_in_premium` de esa oposición. El Premium global antiguo (`premium`, sin oposición) se archiva y deja de venderse, pero quien lo tenga conserva el acceso a todo.
- **3 temas gratis:** un pack `is_free` por oposición (`<prefijo>-temas-gratis`) con `config.topic_slugs`; `product_question_ids` reparte las preguntas publicadas de esos temas, también las que se publiquen después. Son los 3 primeros temas del programa oficial. El plan semanal los pone primero y los abre sin candado.
- **Packs de intentos:** un bundle con `config.attempts = N` (`<prefijo>-10-simulacros`, `<prefijo>-10-psicotecnicos`) da N intentos compartidos entre sus simulacros (`mock_credits_left`). Cada intento empezado cuenta; agotados, no hay acceso por esa vía. Se puede comprar otra vez y suma. No da acceso ilimitado a sus hijos como un pack normal.
- Se retiran los precios de pago único anteriores (pack completo de Mossos 59 €, àmbits 19 € y simulacros 9 €): los productos siguen existiendo como contenido del Premium.

**Motivo:** que el alumno pruebe el producto (el test con explicación y fuente) antes de pagar, y una oferta fácil de entender: una suscripción por oposición más packs sueltos de simulacros.
**Consecuencias:** precios confirmados por joel (Premium 12,99 €/mes, 10 simulacros 9,99 €, 10 de psicotécnicos 6,99 €); se cobran desde la base de datos (Checkout con `price_data`), sin crear nada en Stripe. Los psicotécnicos de práctica siguen gratis e ilimitados; lo que se vende es el simulacro con formato oficial (solo Mossos y Auxiliar lo tienen). Quien prepara dos oposiciones que comparten temario paga dos suscripciones. Un intento hecho con Premium activo también gasta intentos de un pack comprado antes.

## ADR-036 · El plan lleva directo al test del tema, calendario de estudio y adiós a «Mis productos» (2026-11-05)

**Decisión:** joel vio que, tras configurar sus horas, «Comenzar primer test» del plan le mandaba a «Mis productos». Pidió que le lleve directamente a los tests de ese tema, quitar la pestaña de productos («productos como tal no son») y un calendario en el panel con lo hecho, cuándo, cómo y lo pendiente. Migración `20261105000300_topic_practice_calendar` (preview `48-`):

- **Test por tema:** `practice_start_topic(user, tema, n)` saca preguntas publicadas del tema de entre los packs de preguntas a los que el alumno tiene acceso (`accessible_topic_questions`, que reutiliza `has_product_access`: 3 temas gratis, Premium de su oposición o pack comprado). `my_open_topics` dice qué temas puede practicar. Sin acceso, error 42501 y el plan los muestra con candado hacia la ficha de la oposición.
- **Tareas del plan:** cada tema lleva «Ficha» (si está publicada) y «Empezar test» con las preguntas que le quedan esta semana; psicotécnicos a «Práctica» y simulacros a «Simulacros». El panel ofrece la siguiente tarea sin terminar.
- **Calendario:** `my_study_log(desde, hasta)` devuelve prácticas y simulacros propios con tema y resultado. El panel muestra la semana de lunes a domingo (hora peninsular), resumen, tareas del plan pendientes y semanas anteriores (`?semana=-N`). El avance de cada tarea se calcula con lo hecho en la semana natural.
- **Sin «Mis productos»:** la pestaña pasa a ser «Simulacros» (empezar, historial y packs de intentos a la venta) y la suscripción, la gestión del pago y las compras van a «Mi perfil». `/app/productos` redirige conservando la consulta. Stripe vuelve tras pagar a la página de la zona del alumno desde la que se compró (o al perfil).

**Motivo:** el plan es el camino del alumno; tiene que llevar a estudiar, no a una tienda.
**Consecuencias:** ya no se practica un producto entero (la acción `startProductPracticeAction` desaparece; su función SQL se queda). El plan no guarda el histórico de semanas pasadas: en semanas anteriores el calendario muestra lo hecho, no lo planificado. Las condiciones de venta cambian «Mis productos» por «Mi perfil».

## ADR-037 · Medir visitas y cuentas: Vercel Web Analytics y cifras en el panel (2026-11-05)

**Decisión:** joel quiere saber cuánta gente visita la web y cuántos han entrado. Dos piezas:

- **Vercel Web Analytics** (`@vercel/analytics`, componente `WebAnalytics` en el layout): páginas vistas, visitantes, países y dispositivos en la pestaña Analytics del proyecto en Vercel. No usa cookies ni guarda la IP. Solo se carga en Vercel (`process.env.VERCEL`), no en local ni en las pruebas. `beforeSend` quita los parámetros de la URL (códigos de acceso, `next`, correos) salvo los `utm_*`. Hay que activarlo una vez en Vercel → proyecto → Analytics → Enable.
- **Panel de administración:** `admin_audience_metrics()` (SECURITY DEFINER, solo `is_admin`) devuelve agregados de hoy, 7 y 30 días: visitas de `traffic_daily` (ADR-025), registros nuevos y personas que han entrado (inicio de sesión o sesión renovada en `auth.audit_log_entries`, solo cuentas que siguen existiendo), más el total de cuentas y las confirmadas. `admin_audience_daily(días)` da la serie por día (hora de Madrid, máx. 90) para tres gráficas de barras de 30 días en el panel (`components/admin/daily-chart.tsx`, sin dependencias, con tabla accesible). Migración `20261105000400_admin_audience_metrics` (preview `49-`).

**Motivo:** el contador propio solo cuenta la página de entrada y no las navegaciones internas, y «Activos (7 días)» depende de `last_active_at`, que hoy solo actualizan los simulacros. Vercel da la cifra completa de visitas sin montar nada más, y el registro de auditoría de Auth dice quién ha entrado de verdad cada día, también quien ya tenía la sesión abierta (`last_sign_in_at` solo guarda la última vez).
**Consecuencias:** «Han entrado» cuenta a cada persona una vez por periodo (o por día en la gráfica), no cada entrada; si algún día se desactiva el registro de auditoría de Auth, esa cifra se quedará en 0. La política de privacidad y la de cookies nombran a Vercel como proveedor de la estadística de visitas sin cookies. El plan gratuito de Vercel tiene un límite mensual de eventos.

## ADR-038 · Ficha completa del alumno: accesos, regalos, códigos promocionales y uso (2026-11-06)

**Decisión:** joel quiere ver en `/admin` la información de cada alumno: qué packs y Premium tiene, asignarle packs, aplicarle códigos promocionales y ver el tiempo que está dentro, entradas y salidas y lo que va haciendo. Todo en la ficha `/admin/alumnos/[id]`, con la migración `20261106000100_admin_user_insights` (preview `50-`):

- **Accesos:** `admin_user_insights()` (SECURITY DEFINER, solo `is_admin`, auditada como `user.insights_viewed`) devuelve suscripciones, concesiones, pedidos, códigos, entradas/salidas, tiempo dentro y tests/simulacros.
- **Asignar:** un pack usa `admin_grant_access` (ya existía); un Premium por oposición usa `admin_grant_premium()`, que crea una suscripción `provider = 'none'` (así todo lo que ya mira `subscriptions` lo reconoce). `admin_end_premium()` solo termina las regaladas; las de Stripe se cancelan en Stripe.
- **Códigos promocionales:** desde la ficha se crea en Stripe un cupón (porcentaje o importe; una vez, varios meses o siempre) y un código ligado al cliente de Stripe del alumno, de un solo uso y con caducidad opcional; se apunta en `admin_promo_codes`. El Checkout pasa a `allow_promotion_codes: true` (también sirven los códigos creados en el panel de Stripe) y una compra a 0 € (`no_payment_required`) también da acceso.
- **Tiempo dentro:** `PresenceBeacon` en la zona del alumno llama cada minuto a `/api/account/presence` → `track_presence()` si la pestaña está visible y hubo actividad en los últimos 5 minutos. Se guarda solo el total diario (`user_presence_daily`), 12 meses, sin páginas, IP ni dispositivo.
- **Entradas y salidas:** del registro de Auth (`login`, `logout`, registro, recuperación…), sin IP.

**Motivo:** reutilizar lo que ya existe (concesiones, suscripciones, registro de Auth, sesiones de práctica) y medir solo lo mínimo para dar soporte y regalos (RGPD: minimización, interés legítimo informado en la política de privacidad, incluido en la exportación de datos y borrado con la cuenta).
**Consecuencias:** con Stripe en modo real, los códigos creados desde la ficha son descuentos reales. La salida no siempre aparece (cerrar la pestaña no es «Salir»). El tiempo es aproximado (minutos de uso, no de estudio; el tiempo respondiendo sale de `practice_sessions.total_time_ms`).

## ADR-039 · Cuatro oposiciones nuevas: Guardia Urbana, policía local de Cataluña, Bombers y Ayudantes IIPP (2026-11-06)

**Decisión:** joel pidió completar las cuatro oposiciones que seguían en «próximamente» leyendo sus bases y sus exámenes anteriores: temario completo con test por tema, simulacro con el formato real y psicotécnicos solo donde los haya. Para cada una: fuentes, `build.py` e `INFORME.md` en `/mnt/project-files/aprobia/fuentes-oficiales/<carpeta>/` y contenido en `content/<carpeta>` (preview `51-` a `54-`), productos en `55-` y publicación en `56-` (dudosas en borrador).

- **Guardia Urbana de Barcelona** (`gub-`, catalán): convocatoria 29/2025, 38 temas; simulacro de la parte de temario (54 preguntas, 63 min, −1/4, 0-21) y réplicas de 2025, 2023 y 2022. Psicotécnico sí (base 4.2).
- **Policía local de Cataluña** (`plcat-`, catalán): no hay convocatoria única. Temario tipo de 23 temas con lo que se repite en Terrassa, Mataró, Sabadell y Badalona sobre el marco de la Ley 16/1991 y el Decreto 233/2002; simulacro como la parte teórica de Terrassa (50, 60 min, −1/4, 0-12) y réplicas de Terrassa 2025/2026 y Badalona 2022. Psicotécnico sí (art. 18.1.a).
- **Bombers de la Generalitat** (`bomb-`, catalán): desde la 81/23 se entra como bombero/a de primera (C1); temario nuevo de 34 temas (ISP/2428/2026) con los manuales oficiales de la guía de estudio; simulacro de 70 preguntas en 80 min (−1/4, 0-8). Réplica parcial de la 81/25 (solo materias que siguen). Sin psicotécnico: la evaluación psicológica es de competencias.
- **Ayudantes de Instituciones Penitenciarias** (`iipp-`, castellano): BOE-A-2026-13226; bloques A, B y C (D, conducta humana, sin fuente oficial citable); simulacro de 120 preguntas con el reparto de 2026 (37/31/52, −1/3, corte 67 puntos directos), supuestos (`iippsup-`) y réplica del examen de 2026 (test y supuestos, cortes reales ajustados). Sin psicotécnico (base 6.3).
- Los temas réplica de estas oposiciones se llaman `<prefijo>examen-…` (sin guion intermedio): el programa de la ficha y el plan de estudio excluyen ahora cualquier slug con `examen-`.
- Modelo de venta de ADR-035 para las cuatro: Premium de la oposición, 3 primeros temas gratis y pack de 10 simulacros.

**Motivo:** que cada oposición publicada explique y practique lo que de verdad entra en su examen.
**Consecuencias:** cultura general y actualidad (Guardia Urbana, policía local), conocimiento de Barcelona, el bloque D de IIPP y las partes de desarrollo no se pueden practicar. La policía local depende de las bases de cada ayuntamiento: la ficha lo dice. Todo el contenido es redacción propia con cita literal de la fuente y lo puede revisar joel desde `/admin`.

## ADR-040 · Entrar con Google (2026-11-06)

**Decisión:** joel propuso que los alumnos puedan entrar con su cuenta de Google. Se usa el proveedor Google de Supabase Auth (OAuth con PKCE), sin librerías nuevas:

- **Botón «Continuar con Google»** en `/entrar` y `/registro` (`GoogleSignIn`, `googleSignInAction`). La acción pide a Supabase la URL de Google (`signInWithOAuth`, `skipBrowserRedirect`, `prompt=select_account`) y redirige; el verificador PKCE queda en una cookie. Google vuelve a `/auth/callback?via=google&next=…`, que canjea el código, registra `auth.sign_in` y, si la cuenta no ha hecho el onboarding, guarda el idioma con el que llegó y la manda a `/app/onboarding`.
- **El botón solo aparece si Google está activado en Supabase** (`isGoogleAuthEnabled()` lee `/auth/v1/settings`, caché 5 min, se oculta ante cualquier fallo). No hace falta variable de entorno: al activar el proveedor en Supabase aparece solo.
- **Alta:** si el correo no existe se crea la cuenta; el aviso bajo el botón dice que se aceptan condiciones y privacidad. Migración `20261106000200_google_display_name` (preview `57-`): el perfil toma `full_name`/`name` de Google si no hay `display_name`. Si el correo ya existía con contraseña, Supabase enlaza las dos identidades (el correo de Google está verificado).
- **Cuentas solo Google (sin contraseña, `hasPassword()`):** «Mi perfil» oculta cambiar contraseña y correo (se gestionan en Google) y borrar la cuenta no pide contraseña sino haber entrado hace ≤ 10 minutos (`signedInRecently()`).
- **Errores:** si el alumno cancela en Google o el código no vale, vuelve a `/entrar?error=oauth` con un aviso propio.
- Privacidad: Google como proveedor de identificación y datos que nos da (correo, nombre, enlace a la foto).
- Pila local: GoTrue con Google activado y credenciales falsas; el e2e comprueba el salto a Google, no el login completo.

**Motivo:** menos fricción en el registro (sin contraseña ni correo de confirmación) usando lo que Supabase ya trae.
**Consecuencias:** joel tiene que crear el cliente OAuth en Google Cloud y activarlo en Supabase (pasos en `docs/DEPLOYMENT.md`). La pantalla de Google muestra el dominio `tnenqdecvenfbqjgubbf.supabase.co` salvo que se contrate un dominio propio en Supabase (de pago). Para mostrar el logo en la pantalla de consentimiento Google pide verificar la marca.

## ADR-041 · Test gratis sin registro por oposición (2026-11-07)

**Decisión:** para posicionar en búsquedas genéricas como «test oposiciones Mossos», cada oposición con preguntas gratis tiene una página pública `/oposiciones/<slug>/test` (es y ca) con un test que se hace sin cuenta:

- **Qué preguntas:** solo publicadas (`status = 'published'`, `is_test = false`) de los temas gratis de la oposición (los de su pack gratuito, `config.topic_slugs`). Es contenido que ya es gratis con cuenta; no se abre nada de pago.
- **Muestra del día:** 10 preguntas ordenadas por `md5(id || fecha de Madrid)`; cambian cada día y son estables durante el día.
- **Sin solución en la página:** `exam_sample_questions` (SECURITY DEFINER, anon) devuelve enunciado, opciones, referencia, idioma y tema. `check_exam_sample_answer` corrige una pregunta de esa muestra posible y devuelve la buena y la explicación. No se guarda nada; la cuenta de aciertos vive en el navegador (como la demo de psicotécnicos).
- **SEO:** título «Test <oposición> gratis online: N preguntas con solución», Quiz/LearningResource en JSON-LD, migas, enlace desde la ficha y entrada en el sitemap (`changeFrequency: daily`). Con menos de 5 preguntas la página es `noindex` y no sale en la ficha ni en el sitemap; sin preguntas, 404.
- Al acabar invita a crear cuenta gratis (3 temas completos, progreso y repaso de fallos).

Migración `20261107000100_public_sample_test` (preview `58-`).

**Motivo:** quien busca «test <oposición>» quiere hacer un test ya; si hay que registrarse antes, Google prefiere otras páginas.
**Consecuencias:** cualquiera puede ir viendo, día a día, las preguntas de los temas gratis con su solución. Es asumible porque ya eran gratis con una cuenta.

## ADR-042 · Lo que no se podía practicar: cultura general, actualidad, Barcelona y conducta humana (2026-11-06)

**Decisión:** joel pidió preparar «algo similar o muy parecido» para lo que ADR-039 dejaba fuera. Preview `59-` a `62-`:

- **Cultura general y actualidad** (Guardia Urbana y policía local, en catalán): temas compartidos `cultcat-01` a `cultcat-09` (historia, geografía, arte, literatura, lengua, ciencias, matemáticas, instituciones y economía) y `actcat-01-actualitat` (40 hechos de los últimos 12 meses con notas de prensa oficiales). Solo fuentes oficiales (Generalitat, IEC, Idescat, Ajuntament, Moncloa, UE, ONU, UNESCO; la Fundación Nobel se anota como excepción). Packs `gub-` y `plcat-cultura-actualitat-2026` con `config.topic_slugs`.
- **Simulacros completos:** Guardia Urbana, la primera prueba entera (54 + 18 + 18, 105 min, 0-21); policía local, las dos partes de Terrassa (50 + 50, 120 min, 0-24, aprobado 12); las réplicas de Guardia Urbana y Terrassa incluyen ya la parte cultural (la actualidad antigua se cambia por un hecho reciente del mismo tipo).
- **Conocimiento de Barcelona** (`gub-t39`), Convivència consolidada y Pla d'igualtat: la réplica de 2022 queda completa.
- **Ayudantes IIPP:** bloque D con los documentos oficiales de la SGIP (Documentos Penitenciarios 16, 17 y 22 y el manual de Módulos de Respeto), simulacro de test con el reparto real 37/31/48/4, supuestos ampliados a 60 con simulacro de 40 (corte 26,67) y réplica de 2026 con las 123 preguntas.

**Motivo:** que el alumno practique todas las partes tipo test de su examen.
**Consecuencias:** `actcat-01-actualitat` caduca: hay que renovarlo cada trimestre (como `mossos-d`). Las preguntas que sustituyen un concepto sin fuente oficial llevan nota y quedan en borrador. La réplica de 2025 de IIPP queda pendiente porque el cuadernillo oficial es un PDF escaneado.

## ADR-043 · Psicotécnicos verbales de la AGE: sinónimos, antónimos y ortografía desde el DLE (2026-11-06)

**Decisión:** tres generadores nuevos (`spelling`, `synonyms`, `antonyms`, en `src/lib/learning/psycho/verbal.ts`) sobre un banco comprobado en dle.rae.es desde el Chrome de joel (`verbal-bank.ts`): 171 entradas con sus listas de sinónimos y antónimos del DLE y 70 pares de ortografía (cada forma correcta existe en el DLE y cada errónea da «no está en el Diccionario»).

- La respuesta es uno de los primeros sinónimos/antónimos del DLE (sentido principal; más hondos con la dificultad). Los distractores no tienen relación en el DLE con la palabra ni con sus sinónimos/antónimos; como en el examen, uno es del sentido contrario. Al corregir se comprueba que solo la respuesta está en la lista del DLE.
- Lista de exclusión para acepciones raras o regionales (p. ej. «manso» → «finca») y palabras de los exámenes reales del INAP fuera del banco.
- El simulacro de psicotécnicos de la AGE pasa al reparto real: ortografía 3, sinónimos 3, antónimos 3, series 2, porcentajes 3, ecuaciones 2, probabilidad 1, codificación 1 y tablas 12 (preview `63-`). El simulacro completo y las réplicas siguen con las 8 verbales del tema `age-aux-psicotecnicos-verbales` (ADR de las réplicas).
- Guías públicas `/psicotecnicos/ortografia`, `/sinonimos` y `/antonimos`. En catalán el enunciado se traduce y las palabras siguen en castellano (el examen es en castellano).

**Motivo:** cubrir las ~9 de 30 psicotécnicas verbales del examen real con variedad ilimitada y sin inventar: todo sale del diccionario de la RAE.
**Consecuencias:** el banco es estático; ampliarlo exige volver a consultar el DLE. Las preguntas de uso (sino/si no, DPD) siguen solo en el tema de preguntas fijas.

## ADR-044 · Conversión: registro con la oposición elegida y test gratis que engancha (2026-11-09)

**Decisión:** tras la auditoría del 9/11/2026 (959 visitas y 8 registros en 6 días), cambios pequeños en el embudo:

- `src/proxy.ts`: sin sesión, `/app/onboarding` lleva a `/registro` (no a `/entrar`) y el `next` conserva la consulta (`?exam=`). `/registro` acepta `?exam=` o lo saca de `next` (`examFromNext`) y lo pasa al formulario y a Google; tras confirmar el correo se llega al onboarding con la oposición elegida. Los «Crear cuenta» de la ficha y del test gratis usan `signUpPath(slug)`. Solo se aceptan slugs `[a-z0-9-]` y el destino pasa por `safeNextPath`.
- Test gratis: al terminar muestra la nota sobre 10 y el repaso de las preguntas falladas (tu respuesta, la correcta, explicación y referencia), sin pedir nada más al servidor.
- Portada: bloque «Haz un test gratis de tu oposición» con todas las oposiciones disponibles.
- Ficha: la oferta (gratis, Premium y packs) va justo después de «Cómo es el examen» (`#oferta`), el temario va plegado y en móvil hay una barra fija con «Test gratis» y «Ver precios».
- /admin: «Han entrado» contaba solo `auth.audit_log_entries`, que en Supabase Cloud llegaba vacío. Ahora une auditoría, `last_sign_in_at`, el latido (`user_presence_daily`) y `activity_events` (`admin_login_days`, preview `64-`). Se quita el aviso «se activarán con Stripe (Hito 5)».
- `/otros` (indexada por Google, daba 404) redirige a `/oposiciones`.

**Motivo:** el botón principal de la ficha mandaba al visitante nuevo a «Entrar» y perdía la oposición; el test gratis acababa sin nada que enganchara; la oferta estaba al final de una ficha de ~7 pantallas en móvil.
**Consecuencias:** quien ya tiene cuenta y pulsa «Preparar esta oposición» sin sesión ve «Crear cuenta» con el enlace «Entra», que conserva el destino. Medir el registro (objetivo 3 %) con UTM en redes antes de cambiar más.

## ADR-045 · Test por tema sin repeticiones (2026-11-10)

**Decisión:** una alumna de Prisiones de Cataluña se quejó (vía joel) de que el test de un tema repetía siempre las mismas preguntas. `practice_start_topic` ya sorteaba, pero con unas 20 preguntas por tema dos tests de 10 compartían la mitad. Ahora ordena: 1) las que el alumno nunca ha respondido; 2) las que falló la última vez; 3) el resto, por la que respondió hace más tiempo; al azar dentro de cada grupo. Las preguntas de un test que se deja a medias y no se contestan siguen contando como nuevas.
**Motivo:** que cada test aporte preguntas nuevas hasta agotar el tema y que los fallos vuelvan antes que los aciertos.
**Consecuencias:** índice nuevo `practice_items (user_id, question_id)`. No sustituye a tener más preguntas por tema: con 20, al tercer test ya se repiten. Por eso Prisiones de Cataluña pasa a 50 preguntas por tema (+730, preview `66-` y `67-`): cinco tests de 10 seguidos no repiten ninguna.

## ADR-046 · Apuntes por tema y tests de tema en tandas de 10 (2026-11-10)

**Decisión:** joel pidió que quien va directo a los test tenga de dónde estudiar y que el test de un tema salga siempre de 10, con «otras 10» hasta dominarlo.

- `topic_notes.lessons` (jsonb): apuntes por apartados del epígrafe oficial. Cada párrafo es texto propio y lleva al menos una cita literal de la norma (`ref`, `law`, `url`, `quote`), comprobada por `build.py` contra el texto oficial. Se muestran en la ficha del tema, antes del resumen.
- Muro de pago por columna: `authenticated` ya no puede leer `lessons` directamente; solo `topic_lessons(slug)` (SECURITY DEFINER), que los devuelve al personal o a quien puede practicar el tema (`accessible_topic_questions`). Los gratuitos ven los apuntes de los 3 primeros temas.
- El cambio de `lessons` cuenta como cambio de contenido en `tg_topic_note_guard` (vuelve a revisión).
- Plan semanal: el test de tema pide como mucho 10 preguntas (`TOPIC_BATCH`); antes pedía todo lo que quedaba de la cuota (hasta 40).
- Resultado de un test de un solo tema (`my_session_topic`): progreso en el tema (respondidas, % de acierto, publicadas), objetivo de dominio (15 respuestas y 70 %, `TOPIC_DONE`), botón «Otras 10 preguntas de este tema» y enlace a los apuntes.
- Prisiones de Cataluña: apuntes de los 25 temas en catalán (preview `70-`, que vuelve a publicar las fichas como titular). Formato fuente en `fuente-apunts/*.txt` (ver APUNTS.md en la carpeta de fuentes).
- Cultura general y actualidad de Cataluña (bloque compartido de Policía local de Cataluña y Guardia Urbana de Barcelona, 2026-11-11): apuntes de los 10 temas `cultcat-01…09` y `actcat-01` en catalán (preview `81-`). Fuentes solo las oficiales ya cargadas en `cultura-cat/web/` (DIEC, Generalitat, Ajuntament, Idescat, BOE, UE, ONU, UNESCO…), sin red para añadir más: C05 (literatura) queda en ~1.300 palabras en vez de 1.500 para no inventar; huecos en `cultura-cat/fuente-apunts/DUBTES-*.md`. Son temas de pago (pack de cultura y actualidad): ningún alumno gratuito ve estos apuntes. A01 caduca: revisar cada trimestre.
- Auxiliar Administrativo del Estado (2026-11-11): apuntes de los 29 temas con ficha (16 del Bloque I, 12 del Bloque II y psicotécnicos verbales), en castellano, con citas del BOE consolidado y de las fuentes web oficiales de la carpeta (Microsoft, EUR-Lex, INCIBE, RAE). Preview `72-`. Formato en `APUNTES.md` de `fuentes-oficiales/auxiliar-estado/`; huecos de fuentes en `DUDAS-APUNTES.md` de esa carpeta.
- Policía local de Cataluña (2026-11-11): apuntes de los 23 temas tipo (`plcat-t01` … `t23`) en catalán, preview `78-`. Las réplicas de examen no tienen ficha ni apuntes. Huecos y normas desactualizadas señalados en el propio texto (Decret 179/2015, LO 9/1983 y LO 4/1981 no están en las fuentes; Llei 4/2003, 16/1991 y 19/2020 marcadas «Desactualizado» en el BOE).
- Ayudantes de Instituciones Penitenciarias (2026-11-11): apuntes de los 50 temas con ficha (A01-A17, B01-B10, C01-C20, D01-D03) en castellano, unas 91.000 palabras, preview `73-`. Formato en `fuentes-oficiales/ayudantes-iipp/APUNTES.md`; huecos de fuentes en `INFORME-APUNTES.md` de esa carpeta (p. ej. Tratados de la UE, LOTC, RD 33/1986, Reglamento de extranjería, contabilidad de los centros y gran parte del bloque D de conducta humana). Se corrigieron dos referencias de ficha (C03: deberes en el art. 4 LOGP; C17: art. 278.3 RP).
- Bombers de la Generalitat (2026-11-11): apuntes de los 34 temas en catalán (preview `74-`, filtra `bomb-t%`). Temas 1-6 con las leyes completas (unas 2.200 palabras); temas 7-34 solo con los extractos de los manuales oficiales que hay en la carpeta (800-1.600 palabras), sin rellenar: cada hueco del epígrafe se dice en el texto y remite al manual. Ampliación (2026-11-11, preview `83-`): joel pidió leer los PDF completos en su Chrome; el texto de los 27 manuales se añadió a `web/MANxx.md` (y el D276 consolidado) y los temas 7-34 se reescribieron con 1.500-2.200 palabras, misma regla de cita literal. Lo que en el PDF es imagen (fórmulas, tablas de valores) no se cita y se dice en el texto; dudas en `bombers/DUDAS-APUNTES.md`.
- Policía Nacional, Escala Básica: apuntes de los 45 temas (P01-P45) en castellano (preview `79-`, filtro `pn-%`). build.py de la carpeta lleva el mismo `parse_lessons`. Huecos de fuentes (RD 2/2006, RD 67/2010, Reglamento de extranjería y de Seguridad Privada, teoría de Ciencias Sociales, partes de gramática y redes) se dicen en el texto y están en `DUDAS-APUNTES.md` de la carpeta de fuentes.
- Justicia (Auxilio Judicial y Tramitación Procesal, 2026-11-11): apuntes de los 35 temas con ficha (J01-J35: los 26 comunes `jus-*` y los 9 solo de Tramitación `justra-*`) en castellano, preview `77-`. Mismo formato; `build.py` de la carpeta `justicia` comprueba cada cita y ahora quita también los asteriscos sueltos del markdown al comparar. Las denominaciones antiguas que la LEC, la LECrim, la LJCA, la LRJS y otras aún no han adaptado a la LO 1/2025 se avisan en el propio texto. Huecos de fuentes (p. ej. Tribunal de Cuentas europeo, Secretaría de Estado de Justicia, Código de Conducta informático) quedan para revisión de joel.
- Mossos d'Esquadra (2026-11-11): apuntes de los 21 temas (A.1–C.5 y D) en catalán (preview `80-`). Aquí la fuente de cada cita es la Guia d'estudi de junio de 2026 (la referencia del examen), sus esmenes de septiembre o, en D, las notas de prensa del Govern; `contenido-mossos/build.py` comprueba que cada cita es literal, calcula su página y solo reescribe el campo `lessons` de las fichas. Dudas de fuentes en `contenido-mossos/DUDAS-APUNTS.md`.
- Administrativo del Estado (2026-11-11): apuntes de los 26 temas propios (`age-adm-*`) en castellano, preview `71-`. Los temas comunes con Auxiliar (`age-aux-*`, entre ellos los 3 gratuitos) reciben sus apuntes con la preview `72-` de Auxiliar (PR #42): con las dos fusionadas, un alumno gratis de Administrativo ve los apuntes de sus 3 temas gratis.
- Guardia Civil (2026-11-11): apuntes de los 42 temas con ficha en castellano (`gc-*` y `gcl-*`, ~75.800 palabras; G24 inglés no tiene ficha), preview `75-`. Formato en `fuentes-oficiales/guardia-civil/APUNTES.md`; las normas desfasadas se avisan con «Ojo» en el texto.
- Guardia Urbana de Barcelona (2026-11-11): apuntes de los 39 temas (T01-T39) en catalán, preview `76-` (vuelve a publicar las fichas `gub-t*` como titular). Dudas de fuentes en `DUDAS-APUNTS.md` de la carpeta de fuentes.

**Motivo:** estudiar sin temario era el bloqueo principal; los tests de 40 cansaban y no daban sensación de avance.
**Consecuencias:** migración `20261110000200` y preview `69-`. Los apuntes de otras oposiciones se pueden añadir con el mismo formato. Huecos de fuentes señalados en el texto (p. ej. seguridad estática y dinámica en E14) quedan para revisión de joel.

## ADR-047 · Embudo de conversión en el panel (2026-11-11)

**Decisión:** la auditoría (ADR-044, punto 5) pedía ver dónde se pierde la gente. El panel `/admin` tiene ahora una sección «Embudo de conversión» con 7 pasos y periodo de 7 o 30 días (`?embudo=7|30`):

1. Visitas (`traffic_daily`, sin robots).
2. Empiezan el test gratis y 3. lo terminan: tabla nueva `funnel_daily (day, step, exam, hits)`, solo contadores diarios por oposición, sin IP, cookies ni usuario (como ADR-025, sin consentimiento). La escribe `track_funnel()` (solo `service_role`) desde la acción `trackSampleStepAction`, con límite de 40 pasos por IP cada 10 minutos. El reproductor la llama al responder la primera pregunta y al ver el resultado.
3. Crean cuenta, 5. completan la bienvenida, 6. practican (sesión con alguna respuesta o simulacro) y 7. pagan (pedido pagado o suscripción con `provider = 'stripe'`; los regalos `none` no cuentan). Los pasos 4–7 son de la cohorte de cuentas creadas en el periodo, para que los porcentajes no pasen del 100 %.

Cada paso muestra el % respecto al anterior, salvo «Crean cuenta», que se compara con las visitas porque registrarse no exige el test. Se marca la mayor caída y se listan las 10 oposiciones con más tests gratis. `admin_funnel(p_days)` es SECURITY DEFINER con `is_admin()`.

**Motivo:** saber qué paso mejorar primero con datos y no a ojo.
**Consecuencias:** migración `20261111000100` y preview `83-`. El test gratis solo se cuenta desde el despliegue; antes sale 0 (se avisa en el panel). Con varias instancias el límite por IP es por instancia (SEC-004).

## ADR-048 · Mejoras de la oferta por oposición (2026-11-11)

**Decisión:** tras revisar qué es gratis y qué de pago en cada oposición, joel aprobó:

1. **Simulacro de psicotécnicos y pack de 10 (6,99 €)** también en Guardia Civil, Policía Nacional, Guardia Urbana y Policía local (lista `examHasPsychoMock`). Guardia Civil con el formato oficial (BOE-A-2026-9982, bases 7.3 y 7.6: 80 preguntas, 55 min, 0–30, mínimo 12, error −1/3). Las otras tres no publican preguntas ni tiempo: **formato orientativo** (60 ejercicios, 30 min, sin penalización; Guardia Urbana puntúa 0–21 con mínimo 10,50 por la base 4.2), con `config.orientative` y aviso en la ficha. Bombers no: su base 6.1.4 es una evaluación de competencias, no un test de aptitudes (ADR-031). Los de GC y PN entran también en su pack completo.
2. **Plan anual de Premium: 79,99 € al año** (6,67 €/mes, un 49 % menos que 12 meses). `product_prices` con `billing_interval = 'year'`; `exam_offer` devuelve `premium.price` (mensual) y `premium.price_year`; la compra lleva `interval` (`month` por defecto) y la ficha y «Mi perfil» dejan elegir.
3. **Primer simulacro gratis por oposición:** `mock_trial_available(producto, alumno)` y `has_product_access` lo abren si el alumno no ha hecho ningún simulacro de esa oposición (o si es el que tiene en curso, para retomarlo). `my_library` lo lista con `source = 'trial'` y «Simulacros» lo explica.
4. **Packs de 10 simulacros solo con simulacros que cambian:** se quitan las réplicas de exámenes (`slug` con `-examen-`), que repiten siempre las mismas preguntas, siempre que el pack conserve otro simulacro. Las réplicas siguen en Premium.
5. **Fichas:** `exam_offer` no cuenta como temas los exámenes réplica (Administrativo decía 58 temas y son 54; Mossos 23 y 21). Mossos avisa de que la primera prueba de la 46/26 ya se hizo y que se prepara la próxima convocatoria.

Más preguntas y simulacros (réplicas oficiales de PN y GC, examen de Bombers 2025 completo, ~40 preguntas por tema en Bombers, Policía local y Auxiliar) van en hilos de contenido aparte, con preview desde `85-`.

**Motivo:** las oposiciones policiales tienen un psicotécnico eliminatorio sin simulacro; quien prepara un año pagaba más aquí que en la competencia (OpositaTest anual 7,99 €/mes); ver la nota de un simulacro es lo que más engancha; un pack de 10 intentos de una réplica fija no tenía sentido.
**Consecuencias:** migración `20261111000200`, preview `84-`. Quien ya tuviera un pack de 10 simulacros pierde con él el acceso a las réplicas (se comprueba en /admin antes de fusionar). El precio anual se cobra desde la BD como el mensual (price_data); se cambia en /admin/productos.

## ADR-049 · Simulacros de examen de Guardia Civil y Policía Nacional (2026-11-11)

**Decisión:** joel aprobó «más simulacros» en Policía Nacional y Guardia Civil (ADR-048: «solo tenemos que generar preguntas y simulacros nosotros. dale adelante»).

- **Guardia Civil sí publica sus cuadernillos** (ADR-034 decía lo contrario): la Jefatura de Enseñanza tiene en web.guardiacivil.es el de 2026 (modelos A y B, con plantilla definitiva) y los tres ejercicios de 2022; el de 2025 ya da 404. Se hace una **réplica pregunta a pregunta** de los cuatro, como en ADR-034: misma norma, mismo artículo y mismo tipo, redacción propia y la versión vigente de la norma. Temas `gcexamen-2026`, `gcexamen-2022-1/2/3` (sin `gc-` delante para no entrar en el simulacro por reparto); mapas sin enunciados en `fuentes-oficiales/guardia-civil/replicas/`. Las preguntas de 2022 de materias que ya no están en el temario de 2024 (historia general, literatura, ciencias, estadística) se cambian por el punto más cercano del temario actual. Un script compara cada réplica con el cuadernillo: ninguna línea comparte frases que no vengan de la propia norma.
- **Policía Nacional no publica cuestionarios**: 2 **exámenes tipo** de 100 preguntas NUEVAS (no repiten las del banco ni entre sí) con el formato real (3 opciones, −1/2, 50 min) y el reparto del temario: 2 por tema y 3 en los 10 de más peso. Temas `pnexamen-tipo-1/2`. Se anuncian como no oficiales.
- Productos `gc-simulacro-examen-2026`, `gc-simulacro-examen-2022-1/2/3` (90 min, −1/3, 0-100, aprobado 50) y `pn-simulacro-examen-tipo-1/2` (50 min, −1/2, 0-10, aprobado 7), con todas las preguntas publicadas de su tema. Entran en el Premium; no en el pack de 10 simulacros, porque son fijos (ADR-048, punto 4).

**Motivo:** las dos oposiciones con más demanda tenían 2 simulacros por reparto y ningún examen real.
**Consecuencias:** preview `87-` (preguntas) y `88-` (publicación y productos). Siguen en borrador 7 dudosas: GC 2026 n.º 72-73 (la Orden PRE/422/2013 de la carpeta no tiene la estructura de Servicios Centrales que da por supuesta el cuadernillo), 2022-2 n.º 85-86 y 2022-3 n.º 83-84 (Directiva 2012/27/UE, derogada por la 2023/1791 y aún en el temario) y PN tipo 2 n.º 77 (dato de la encuesta EDADES). Cada convocatoria nueva de Guardia Civil pide su réplica (el cuadernillo se publica tras la prueba).

## ADR-050 · Más alcance en buscadores: enlaces internos, ejemplos resueltos e IndexNow automático (2026-11-10)

**Contexto.** A los 6 días de abrir la web, Search Console marcaba 21 apariciones y 2 visitas en 28 días, de media en la 3.ª página. Las búsquedas que ya asoman son de psicotécnicos («test psicotécnicos gratis», «psicotécnicos online»). Auditoría de las 58 URL del sitemap: títulos, descripciones y h1 correctos, pero las fichas de oposición solo recibían 12 enlaces internos, las páginas de psicotécnico tenían 220-370 palabras y Bing seguía sin alta (IndexNow dependía de una variable en Vercel).

**Decisión.**

- El pie de todas las páginas enlaza las 11 fichas de oposición y los 15 tipos de psicotécnico (nombre corto con `examShortName`, sacado del h1 verificado).
- Cada página `/psicotecnicos/<tipo>` muestra tres **ejemplos resueltos** con semillas fijas (contenido estable en el HTML) generados por el mismo motor determinista: enunciado, opciones, solución y explicación. Son ítems distintos de los del entrenador, que siguen sin enviar la solución al cliente.
- Títulos de los tipos con «gratis» (lo que se busca), sin pasar de ~60 caracteres.
- «Oposiciones en las que se trabaja» usa el nombre de cada oposición; antes mostraba el slug en 9 de 11.
- IndexNow sin depender de Vercel: clave pública por defecto en `/indexnow.txt` y GitHub Action `indexnow.yml` que envía el sitemap tras cada push a `main` (espera 4 min al despliegue).

**Consecuencias.** Bing, Yandex y Seznam reciben las URL en cada publicación sin pasos manuales. No se añade ningún dato de examen nuevo: solo se reutiliza contenido verificado y ejercicios generados.

## ADR-051 · Fichas con oferta siempre visible: mock_pool rápido y arreglos de la auditoría del 12/11 (2026-11-12)

**Contexto.** Auditoría del 12/11/2026 en producción: sin sesión, 11 de las 12 fichas de oposición salían **sin «Qué incluye» ni precios** y tardaban 3,6-4,2 s; con sesión, 5-9 s, y Mi panel, Mi plan, Simulacros y Perfil 7-8 s. Reproducido en local con todo el contenido de la preview (13.138 preguntas): `exam_offer` tardaba 3-3,7 s, por encima del `statement_timeout` del rol `anon` en Supabase (3 s), y `examOffer` ignoraba el error. La causa era `mock_pool`: calculaba `mock_config(p.config)` dentro del JOIN y Postgres la reevaluaba por cada tema y pregunta candidata (un simulacro de 920 preguntas, 1,5 s). `exam_offer` y `my_library` cuentan las preguntas de cada producto con `product_question_ids`, que llama a `mock_pool`.

**Decisión.**

- `mock_pool` calcula la configuración una vez en CTE materializadas (migración `20261112000100`, preview `89-`). Resultado idéntico al anterior, comprobado producto a producto (13.717 filas). `exam_offer` pasa de ~3,5 s a ~20 ms y `my_library` de 2,7 s a ~70 ms; también se aceleran `mock_start` y el resto de usos.
- `examOffer` registra en los logs el error de la RPC (antes la ficha salía sin oferta en silencio).
- Ficha de Guardia Civil: ya no dice que no se publican los cuestionarios (hay réplicas de los cuadernillos de 2026 y 2022 desde ADR-049); se añade el cuadernillo de 2026 a las fuentes.
- Catálogo: el filtro solo ofrece categorías con alguna oposición publicada.
- Títulos y descripciones más cortos en el test gratis, la portada, el catálogo y psicotécnicos (que pasa a decir 15 tipos).

**Consecuencias.** La oferta vuelve a verse sin cuenta. No se cachean todavía las fichas (siguen siendo dinámicas); si vuelven a crecer los tiempos, el siguiente paso es guardar los recuentos por producto.

## ADR-052 · Guía de la prueba física con baremos oficiales y calculadora (2026-11-12)

**Contexto.** Mossos 46/26 publica los resultados de la 1.ª prueba el 17/11/2026 y hace la prueba física del 23/11 al 21/12. Es lo que buscarán miles de aspirantes esas semanas, y la web no tenía nada sobre ella (pendiente 3 de Mossos desde el 3/11).

**Decisión.**

- Página `/oposiciones/<slug>/prueba-fisica` (es/ca) solo para las oposiciones con guía en `src/lib/seo/physical-tests.ts`. Primera: Mossos, con la base 6.1.2 y el anexo 2 de la Resolución ISP/1763/2026 leídos en el DOGC el 12/11/2026 (copia en `fuentes-oficiales/mossos-prova-fisica-46-26.md`).
- Ejercicios, normas, intentos, baremos de hombres y mujeres tal cual, cómo se puntúa, qué viene después, FAQ (JSON-LD) y fuentes.
- Calculadora en cliente (`physicalScore`): puntos por ejercicio, media de los tres (33,33 % cada uno), mínimo 1 por ejercicio y 5 en total. Una marca entre dos filas se queda con la fila alcanzada; los «<» y «>» de la fila 10 son estrictos. Se avisa de que es orientativa.
- Enlace desde la ficha y entrada en el sitemap. Sin plan de entrenamiento: no hay fuente oficial para eso.

**Consecuencias.** Añadir otra oposición (Bombers, Guardia Urbana, PN, GC) es añadir su guía al módulo con datos verificados de sus bases.

## ADR-053 · Servidor de Vercel en Fráncfort y carga instantánea en la zona del alumno (2026-11-13)

**Contexto.** joel nota que algunos enlaces tardan. Medido el 13/11/2026 desde su navegador (Barcelona) en www.oposaprueba.com: páginas públicas 0,5-1 s (incluso `/legal/privacidad` o `/entrar`, que casi no consultan nada) y zona del alumno 0,7-1,8 s (Mi panel 1,75 s). La cabecera `x-vercel-id` (`cdg1::iad1::…`) muestra que las funciones de Vercel se ejecutan en **iad1 (Washington, EE. UU.)**, la región por defecto, mientras que Supabase está en **Fráncfort**. Cada consulta cruza el Atlántico dos veces (~90 ms ida y vuelta) y una página hace varias en serie: `getUser()` en el proxy, `getUser()` + perfil en la cabecera, y las de la página. Además, en `/app` solo Mi panel tenía `loading.tsx`: al pulsar Mi plan, Simulacros, Progreso, etc., la pantalla no reaccionaba hasta tener la página entera.

**Decisión.**

- `vercel.json` fija `"regions": ["fra1"]` (Fráncfort, junto a Supabase). Es una sola región (válido en el plan Hobby).
- `loading.tsx` genérico (`PageLoading`) en Mi plan, Temario, Práctica, Simulacros, Progreso, Perfil y Productos (y en Tráfico, Revisión y Compras de `/admin`): al pulsar el menú se ve el esqueleto al instante (el layout compartido ya está pintado). Mi panel conserva el suyo.
- Nunca por encima de una página que llame a `notFound()`: el esqueleto empieza a enviar la respuesta y el 404 pasaría a ser 200 (lo comprueba `practice.spec.ts`: la sesión de otra persona debe dar 404). Por eso las portadas de Temario, Práctica y Simulacros pasan a un grupo `(index)/` con su `loading.tsx`, y `[slug]`/`[id]` quedan fuera. Por lo mismo, tampoco en las páginas públicas (las fichas inexistentes deben seguir dando 404).

**Consecuencias.** Tras desplegar, `x-vercel-id` debe acabar en `::fra1::`. Si Supabase estuviera en otra región, cambiar `fra1` por la más cercana. Siguiente paso posible (PERF-001): sacar la sesión de la cabecera para que las páginas públicas puedan ser estáticas o cacheadas.

## ADR-054 · Programa de embajadoras: enlace propio y registros atribuidos sin cookies (2026-11-13)

**Contexto.** Casi todas las opositoras con seguidores en Instagram y TikTok llevan un código de afiliada de OpositaTest. joel aprobó el 13/11/2026 un programa de embajadoras con la opción A: la embajadora recibe gratis el Premium de su oposición (se regala a mano desde la ficha del alumno, 90 días renovables) a cambio de una mención al mes con su enlace; sin comisión de momento. Hacía falta saber cuántos registros trae cada una: /admin contaba visitas por origen, pero no de dónde venía cada cuenta.

**Decisión.**

- Tablas `ambassadors` (código único `^[a-z0-9-]{2,32}$`, nombre, red, cuenta, oposición, notas, activa), `ambassador_visits_daily` (contador diario agregado, como `traffic_daily`) y `ambassador_referrals` (cuenta → embajadora, se borra con la cuenta). RLS: solo admin lee; nadie escribe atribuciones directamente.
- Enlace `oposaprueba.com/r/<código>` (y `/ca/r/<código>`): lo resuelve el proxy, suma la visita con service_role (`track_ambassador_visit`, solo si el proxy la clasifica como visita, no las vistas previas de las redes) y redirige a `/registro?ref=<código>`. **Sin cookies**: el código viaja en la URL y en el formulario, así no hace falta banner de consentimiento.
- Registro: campo opcional «Código de invitación» (plegado, abierto si llega `?ref=`), útil también para quien lo ve en un reel y lo escribe a mano. Alta por correo: el código va en los metadatos y `handle_new_user` lo apunta con `record_referral`. Con Google: va en la URL de vuelta y `/auth/callback` llama a `claim_referral`, que solo vale para cuentas de menos de 24 h. Un código inexistente o pausado se ignora sin romper el alta.
- `/admin/embajadoras`: alta, pausar/reactivar y, por embajadora, visitas, registros y alumnos con Premium cobrado (Stripe; los regalados no cuentan), últimos 30 días / total (`admin_ambassador_stats`).
- Política de privacidad: se informa de que se guarda el código usado.

**Consecuencias.** Si más adelante se paga comisión (opción B), las altas de pago por embajadora ya se cuentan; faltaría el importe. El Premium de la embajadora sigue siendo manual («Regalar Premium»).

## ADR-055 · Tutorial de bienvenida la primera vez y vídeos cortos de ayuda (2026-11-13)

**Contexto.** joel quiere que quien entra por primera vez tenga un tutorial de uso, que «Cómo funciona» resuelva dudas con vídeos y que cada oposición tenga un vídeo con lo suyo (la academia es común, pero cada examen tiene sus cosas).

**Decisión.**

- **Tutorial** (`components/welcome-tour.tsx`): 8 pasos en Mi panel que resaltan cada sección del menú del alumno (`data-tour` en `AppNav`), con «Ahora no», Atrás/Siguiente, Escape y foco atrapado en el diálogo. Sale solo si `profiles.tour_completed_at` es null; al terminarlo o cerrarlo se llama a `complete_welcome_tour()` (SECURITY DEFINER, solo el perfil de `auth.uid()`; la columna no se puede escribir por la API). Se guarda en la BD, no en el navegador, para que no reaparezca en otro dispositivo. Los perfiles anteriores a la migración se marcan como vistos. «Mi perfil → Ver el tutorial otra vez» abre `/app?tutorial=1` sin guardar nada. Si la columna aún no existe (código antes que SQL), no se enseña.
- **Vídeos** (`lib/help/videos.ts`, `components/help`): verticales 720 × 1280 en `public/videos/ayuda/` (~1 MB cada uno, H.264 + AAC, `faststart`). Hasta que se pulsa solo se carga la portada. Cada vídeo lleva subtítulos incrustados y transcripción desplegable; en catalán se avisa de que el vídeo está en castellano.
  - Portada, sección «Cómo funciona»: 6 dudas comunes reutilizando vídeos ya aprobados por joel para redes (03, 04, 05, 06, 12 y 20).
  - Ficha de cada oposición con guía (11): vídeo nuevo de ~23 s con la voz de siempre (ElevenLabs «Sofia», eleven_v4, una toma, ~4.000 créditos en total) y datos tomados solo de `lib/seo/exam-guides.ts` (bases oficiales verificadas). Motor: `TIKTOK_OPOSAPRUEBA/_motor/motor-videos-5.tar.gz` (`video4.html?v=<slug>`, `build4.sh`).
  - Las 4 oposiciones catalanas (Mossos, Guardia Urbana, policía local, Bombers) van narradas en catalán por petición de joel (13/11): voz ElevenLabs «Ona - Atenció al Client Català Fluid», textos en pantalla en catalán (`v=<slug>-ca`). `HelpVideo.lang` marca el idioma; la ficha avisa «Vídeo en catalán» en es y «Vídeo en castellà» en ca cuando no coincide con el de la página.

**Consecuencias.** Si cambia una convocatoria, además de la guía hay que rehacer su vídeo (guion en `videos.ts`). Las fichas sin guía (Prisiones de Cataluña, Correos) no tienen vídeo todavía. El repositorio crece ~20 MB por los vídeos; si hicieran falta muchos más, moverlos a un almacenamiento externo (requiere autorización de joel).

## ADR-056 · El test gratis como acción principal de la portada y registro más corto (2026-11-14)

**Contexto.** En el embudo de /admin (30 días a 14/11/2026): 1.651 visitas, 1 test gratis empezado (0,1 %), 0 terminados y 11 cuentas (0,7 %). Casi todo el tráfico es directo y entra por la portada. El test gratis sin registro (ADR-041) existía, pero en la portada era una lista de enlaces debajo del botón «Crear cuenta gratis» y de «Prueba un psicotécnico»: el visitante tenía que registrarse antes de ver nada. El registro pedía nombre, correo, contraseña y una casilla.

**Decisión.**

- Portada: la acción principal es «Haz un test gratis de tu oposición» con un desplegable de las oposiciones disponibles y el botón «Empezar test gratis» (`components/landing/hero-test-picker.tsx`), que lleva a `/oposiciones/<slug>/test`. «Crear cuenta gratis» pasa a botón secundario y el psicotécnico a enlace de texto. Si no hay ninguna oposición disponible, «Crear cuenta gratis» vuelve a ser el botón destacado.
- Test gratis: desde la 3.ª pregunta, bajo el aviso «no se guarda nada», enlace «Crea tu cuenta gratis para guardar tu progreso» con la oposición puesta.
- Registro: solo correo y contraseña (más el código de invitación plegado, ADR-054). Sin casilla: bajo el botón, «Al crear la cuenta aceptas las condiciones de uso y la política de privacidad», como ya pasaba con «Continuar con Google». La base del tratamiento es la ejecución del contrato, no el consentimiento, así que no hace falta casilla.
- El nombre se pide en la bienvenida, opcional («¿Cómo te llamas?»), y solo se guarda si se escribe (no se borra el que llega de Google).

**Consecuencias.** Se mide con el embudo de /admin: deberían subir «Empiezan un test gratis» y «Crean cuenta». Algunas cuentas nuevas quedarán sin nombre si se lo saltan en la bienvenida. Sin cambios de base de datos.

## ADR-057 · Guía paso a paso para visitantes sin cuenta (2026-11-15)

**Contexto.** El tutorial de ADR-055 solo existe dentro de Mi panel (`/app`), que exige sesión: quien entra por primera vez sin cuenta (o joel en incógnito) no ve ninguna guía. joel pidió que un visitante nuevo vea dónde pulsar para empezar, con una breve descripción, y que la información vaya apareciendo a medida que avanza.

**Decisión.**

- Núcleo común `components/tour/spotlight-tour.tsx` (oscurece la página, resalta un elemento por `data-tour`, tarjeta con Atrás/Siguiente, Escape, foco). `WelcomeTour` (alumnos) pasa a usarlo sin cambiar su comportamiento ni su guardado en el perfil.
- Portada sin sesión: `VisitorTour` de 6 pasos (bienvenida → test gratis → buscador → Cómo funciona → precios → crear cuenta). Sale sola la primera vez, recordado en `localStorage` (`opa.visitorTour`), sin base de datos ni cookies; se vuelve a abrir con «¿Primera vez aquí? Mira la guía rápida» o con `/?guia=1`. El paso del test es interactivo: el visitante puede elegir su oposición y pulsar «Empezar test gratis» sin cerrar la guía. Los alumnos con sesión no la ven.
- La tarjeta se coloca debajo, encima o al lado del elemento resaltado para no taparlo nunca, y sigue al elemento mientras dura el desplazamiento suave.
- Test gratis: pistas no bloqueantes la primera vez (`opa.testGuide`): qué pulsar, cómo se lee la corrección (junto a la corrección), seguir hasta el final y, al acabar, crear la cuenta. Se pueden ocultar.

**Consecuencias.** Sin cambios de base de datos. En navegación privada vuelve a salir en cada ventana nueva (es lo esperado para un visitante nuevo). Los E2E marcan ambas guías como vistas por defecto (`storageState` en `playwright.config.ts`); `visitor-tour.spec.ts` las prueba desde cero.

## ADR-058 · Menú móvil de la cabecera que se cierra solo (2026-11-15)

**Contexto.** El menú desplegable de la cabecera en móvil era un `<details>` nativo. Con la navegación del lado del cliente la cabecera no se vuelve a montar, así que tras pulsar una opción el menú seguía abierto y había que volver a tocar el botón; tampoco se marcaba la página actual ni había respuesta visual al pulsar. joel lo notó «bugueado».

**Decisión.** Componente cliente `components/mobile-menu.tsx` (`MobileMenu`) con estado propio: se cierra al pulsar cualquier opción (enlace, «Salir», idioma), al pulsar fuera, con Escape (devuelve el foco al botón) y al cambiar de ruta. El botón alterna icono menú/X con `aria-expanded`. La página actual va marcada (`aria-current="page"`, fondo oscuro) y las opciones tienen estado pulsado. El panel se oculta con `hidden` en lugar de desmontarse para que el formulario de «Salir» se envíe aunque el menú se cierre en el mismo clic. Los enlaces de escritorio (`DesktopNavLinks`) también marcan la página actual. Para administradores, el menú móvil incluye «Admin» (antes no había forma de llegar desde un móvil).

**Consecuencias.** Sin cambios de base de datos. Nueva clave `nav.closeMenu` (es/ca). E2E móvil en `public.spec.ts`.

## ADR-059 · Ficha SEO de prisiones de Cataluña (2026-11-15)

- **Contexto:** Search Console (datos hasta el 12/11) ya muestra impresiones para «oposiciones prisiones cataluña» (posición 63), pero `serveis-penitenciaris-catalunya` no tenía guía en `exam-guides.ts`: la ficha quedaba sin contenido propio y, al estar «próximamente», en `noindex`.
- **Decisión:** añadir su guía con datos de `docs/research/prisiones-catalunya-programa.md` (consultado el 05/11/2026): JU033, oferta de 2026 (133 plazas), formato de las pruebas, pruebas físicas, calendario, FAQ (no es Ayudantes del Estado, examen en catalán, sin psicotécnico puntuable) y fuentes del DOGC. Sin psicotécnicos relacionados.
- **Consecuencias:** la ficha pasa a ser indexable (`isExamIndexable`), entra en el pie y en el sitemap, y suma una búsqueda con demanda real. Cuando salga la convocatoria de la oferta de 2026 hay que actualizar plazas, calendario y `verifiedOn`.

## ADR-060 · Páginas públicas estáticas: la sesión se mira en el navegador (2026-11-15)

**Contexto.** Tras ADR-053 las páginas tardaban 0,3-0,6 s, pero todas las públicas se generaban de nuevo en cada visita: la cabecera leía la sesión con cookies en el servidor (`getSession`), y la portada, el catálogo y la ficha leían además `searchParams`. Nada de su contenido depende de quién mira.

**Decisión.**

- `SiteHeader` ya no lee la sesión. `HeaderAccount` (cliente) usa `useAuth()` (`src/components/auth/use-auth.ts`): lee la cookie de Supabase en el navegador, consulta el rol para el enlace de Administración y vuelve a mirar al cambiar de página. Mientras no lo sabe, reserva el hueco de «Entrar / Crear cuenta» sin mostrarlo. «Salir» cierra la sesión en el navegador y recarga la portada. Solo decide qué botones se ven: los permisos siguen en RLS y `requireUser`.
- Lo que dependía de la URL pasa al navegador dentro de `<Suspense>`: guía del visitante (`?guia=1`) y aviso de cuenta borrada en la portada, aviso de compra (`?compra=`) en la ficha, búsqueda y filtro del catálogo (`CatalogBrowser`, misma limpieza que `sanitizeSearch`). El HTML estático lleva el catálogo completo. Las búsquedas siguen sin indexarse: el proxy les pone `X-Robots-Tag: noindex`.
- Las consultas públicas (`listExamBodies`, `getExamBody`, `listExamTopics`, `premiumInfo`, `examOffer`) usan el cliente anónimo sin cookies (solo leen datos publicados).
- Portada, catálogo, fichas, test gratis, prueba física y legales son estáticas con `revalidate = 600`. Las fichas se generan en la primera visita (`generateStaticParams` vacío), así el build no depende de la base de datos. Publicar contenido o guardar un producto en /admin las renueva al momento (`revalidatePath("/[locale]", "layout")`).
- Los psicotécnicos siguen dinámicos (ejercicios nuevos en cada visita, `connection()`), pero ya no consultan la sesión. Entrar, registro y restablecer siguen dinámicos.

**Consecuencias.** Vercel sirve esas páginas desde su caché, sin ejecutar código ni consultar Supabase. Un precio cambiado directamente en la base de datos tarda como mucho 10 minutos en verse. Quien tiene sesión ve un instante el hueco vacío de los botones de la cabecera.

## ADR-062 · «Cómo funciona» con capturas reales y botón «Ver la guía» (2026-11-16)

- **Contexto:** joel quería que «Cómo funciona» de la portada fuera más dinámica y visual, y que diera la opción de ver la guía. Eran tres textos con icono.
- **Decisión:** `HowItWorksShowcase`: los tres pasos son pestañas que avanzan solas cada 5,5 s mientras la sección está a la vista (barra de tiempo), con la captura real de la web de cada paso dentro de un móvil (catálogo, plan semanal, pregunta corregida), un toque animado donde pulsaría el alumno y una etiqueta flotante. Pulsar un paso lo fija; flechas del teclado; con «reducir movimiento» no avanza ni anima. Para visitantes sin sesión, botón «Ver la guía paso a paso» que abre la guía de ADR-057.
- **Guía:** abierta a propósito empieza en el primer paso útil (sin la bienvenida); el paso «Cómo funciona» es interactivo (se pueden tocar los pasos con la guía abierta); → y ← avanzan y vuelven.
- **Capturas:** `public/como-funciona/paso-{1,2,3}.webp` (660 px, ~45 KB cada una, carga diferida con `next/image`), hechas con la pila local y el contenido de `supabase/preview`, móvil 390×800. Si cambia mucho la interfaz, rehacerlas igual.
- **Consecuencias:** sin SQL ni dependencias nuevas; la portada sigue estática (ADR-060).

## ADR-063 · Página «Psicotécnicos de <oposición> gratis» (2026-11-17)

**Decisión:** en Search Console ya aparecen búsquedas como «psicotécnicos Mossos gratis» y no había una página para ellas. Cada oposición con psicotécnico en su convocatoria (`examHasPsycho`) y con tipos enlazados en su guía tiene `/oposiciones/<slug>/psicotecnicos` (es y ca): Mossos, Auxiliar del Estado, Guardia Urbana y policía local de Cataluña.

- **Formato oficial:** la parte de la guía que describe la prueba (`PSYCHO_PART` en `src/lib/seo/exam-psycho.ts`), con la fecha de verificación. No se añade ninguna cifra nueva.
- **Práctica:** 10 ejercicios generados al momento que mezclan los tipos de la oposición, con dificultad creciente, corregidos sin registro (modo demo del entrenador).
- Tarjetas a la guía de cada tipo, invitación al simulacro de psicotécnicos (si la oposición lo tiene) y enlace a la ficha.
- SEO: título «Psicotécnicos <oposición> gratis: test online con solución», Quiz en JSON-LD, migas, tarjeta en la ficha y entrada en el sitemap.
- Policía Nacional y Guardia Civil quedan fuera hasta que su guía tenga tipos verificados.

**Motivo:** captar búsquedas «psicotécnicos <oposición>» con una página propia en lugar de la genérica `/psicotecnicos`.

## ADR-061 · Favicon para Google: favicon.ico, icono de Apple y PNG del manifiesto (2026-11-16)

- **Contexto:** en los resultados de Google, OPOSAPRUEBA salía con la bola del mundo genérica. La web solo tenía `icon.svg`: no había `/favicon.ico` (daba 404) ni versiones en PNG.
- **Decisión:** generar desde el mismo `icon.svg` un `src/app/favicon.ico` (16, 32 y 48 px, tamaño múltiplo de 48 como pide Google), `src/app/apple-icon.png` (180 px) y `public/icon-192.png` y `icon-512.png` para el manifiesto. Next añade los `<link rel="icon">` solo.
- **Consecuencias:** Google necesita volver a rastrear la portada para cambiar el icono (de días a semanas). Se puede acelerar pidiendo «Solicitar indexación» de la portada en Search Console.

## ADR-064 · Oscuro por defecto y modo claro con fondo azul grisáceo (2026-11-17)

**Contexto:** a joel no le gusta la web en modo claro (fondo blanco, el del sol); el azul oscuro sí. Con `defaultTheme="system"` quien tiene el móvil en claro veía la versión blanca.
**Decisión:** `next-themes` arranca en oscuro para todos (`defaultTheme="dark"`, sin seguir al sistema); el botón sol/luna sigue y recuerda la elección. El modo claro deja de ser todo blanco: token nuevo `page` (#E3EAF4) para el fondo de la página y las secciones `plain`, tarjetas y campos en blanco (`background`), `surface`/`surface-2`/bordes más marcados. Turquesa, éxito, aviso y peligro se oscurecen un poco en claro para mantener 4,5:1 sobre los fondos nuevos. `themeColor` fijo en marino.
**Consecuencias:** el modo oscuro no cambia. Quien ya eligió claro con el botón lo conserva. Para volver a seguir al sistema basta con `defaultTheme="system" enableSystem`.

## ADR-065 · Embudo: el test gratis en la primera pantalla del móvil y la guía ya no sale sola (2026-11-17)

**Contexto:** embudo de /admin, últimos 30 días (17/11/2026): 2.036 visitas → 14 empiezan el test gratis (0,7 %; el contador empezó el 11/11, así que en esos 7 días es 1,8 %) → 9 lo terminan (64 %); 15 cuentas (0,7 % de las visitas) → 12 terminan la bienvenida (80 %) → 7 practican (58 %) → 1 paga (14 %). La caída más grande es el primer paso: más del 98 % de las visitas se va sin hacer nada. La mayoría llega de redes por enlace directo, en el móvil. En la portada móvil el botón «Empezar test gratis» quedaba hacia los 650-700 px (por debajo de lo que se ve en el navegador de Instagram/TikTok) y a los 0,7 s salía sola la guía de visitantes (ADR-057), que lo tapaba con una bienvenida de 6 pasos. Además, /admin/trafico leía una sola consulta (Supabase corta en 1000 filas: faltaban días) y no enseñaba a qué página llegan las visitas directas; y las subpáginas de cada ficha (`/oposiciones/<x>/test`…) contaban como «/otros».
**Decisión:** el selector del test gratis va justo bajo el título (antes del subtítulo) y el título es algo menor en móvil, para que el botón se vea sin desplazarse a 390×640. La guía de visitantes ya no se abre sola: sigue con «¿Primera vez aquí?», «Ver la guía» y `?guia=1`. /admin/trafico lee por páginas de 1000 filas y añade «Páginas de entrada (todas las visitas)»; `normalizePath` guarda `/oposiciones/<x>/test|psicotecnicos|prueba-fisica`. Sin SQL.
**Consecuencias:** medir a la semana en el embudo de /admin (meta: más de un 3 % de visitas que empiezan el test). Si joel quiere la guía automática de vuelta, basta con restaurar `!readDone()` en `visitor-tour.tsx`. Pendiente para otra PR: contar también los psicotécnicos de prueba sin cuenta como «primer paso» (necesita SQL en `funnel_daily`).

## ADR-066 · Dejar preguntas en blanco en tests y simulacros (2026-11-18)

**Contexto:** un alumno real: «a la hora de hacer los test no hay opción de dejar una pregunta en blanco». En los simulacros ya se podía (botón «Dejar en blanco», solo activo tras marcar algo), pero en los test de temas, los psicotécnicos y el test gratis cada pulsación corrige al momento y no había forma de saltar una pregunta.
**Decisión:** botón «Dejar en blanco» bajo las opciones en los tres reproductores de corrección inmediata. Enseña la solución y la explicación con aviso neutro («En blanco. La respuesta correcta es la B.»). Se guarda con `chosen_index = null` e `is_correct = false`: no suma acierto ni resta (la práctica no penaliza), entra en el repaso de fallos (no se supo) y en estadísticas cuenta como no acertada. El resultado de la práctica añade «Aciertos · Fallos · En blanco» cuando hay alguna en blanco; el test gratis dice cuántas quedaron en blanco y las incluye en «Repasa las preguntas que no has acertado». En simulacros, volver a pulsar la opción marcada la desmarca y las normas lo explican; la nota oficial ya no penalizaba las en blanco (`is_correct = null`). SQL: `practice_answer_question` y `check_exam_sample_answer` aceptan `null` (migración `20261118000100_blank_answers.sql`); los psicotécnicos no necesitan SQL.
**Consecuencias:** el % de acierto de /app/progreso trata una en blanco como no acertada (igual que antes una saltada no existía). Si se prefiere que no cuenten en el %, habría que filtrar `chosen_index is not null` en `my_practice_stats`.

## ADR-067 · Psicotécnicos: muestra gratis de 5 por tipo e ilimitados en Premium (2026-11-18)

**Contexto:** desde ADR-035 la práctica de psicotécnicos era gratis e ilimitada, y la ficha de cada oposición lo anunciaba en la columna Gratis. joel (18/11/2026): es algo por lo que la gente paga, hay que limitarlo según lo que hacen otros y dejar alguno gratis que toque de todo. Lo que dan otros (consultado el 18/11/2026): Red Opositor, 3 tests sin registro y práctica ilimitada por 36 € (packs por cuerpo a 16,95 €); Test Policía Nacional, 7 días de prueba y luego 8,32–12,90 €/mes; OpositaTest, psicotécnicos dentro de la suscripción (7,99–15,99 €/mes); OpoFácil, unas 25 preguntas a la semana gratis según una reseña; Prepara Oposiciones y Patrio, un test suelto o uno al día a cambio del correo. Nadie da la práctica ilimitada gratis.
**Decisión:** con cuenta y sin Premium, 5 ejercicios de cada uno de los 15 tipos (75 en total), una sola vez (`FREE_PSYCHO_PER_TYPE` en `src/lib/learning/practice/free-quota.ts`). Cuenta lo ya empezado en sesiones de práctica (`practice_items` de sesiones `mode = 'psycho'`), no el repaso de fallos, que sigue gratis. `startPracticeAction` recorta la sesión a lo que quede del tipo y, si no queda, vuelve con `?error=limit`. Con un Premium real (bundle sin límite de intentos, no de prueba ni gratuito; también el regalado o el pack completo) no hay límite. En /app/practica sale una tarjeta «Muestra gratis» con lo que queda y un enlace al Premium de su oposición, y cada tipo muestra «quedan N» o «solo Premium» (desactivado). En el plan, la tarea de psicotécnicos sale con candado cuando se agota la muestra. Las páginas públicas `/psicotecnicos` (10 de muestra, sin registro) no cambian: son la entrada desde Google. Textos: «Muestra de psicotécnicos: 5 de cada tipo» en Gratis (portada y ficha) y «Psicotécnicos ilimitados» en Premium. Sin SQL.
**Consecuencias:** para cambiar la cifra basta con tocar `FREE_PSYCHO_PER_TYPE` y el «5» literal de `landing.free.items` (es/ca). Si en el embudo baja la práctica de psicotécnicos de los gratuitos, valorar un cupo semanal en lugar de uno único.

## ADR-068 · Pruebas físicas de Bombers de la Generalitat (2026-11-18)

- **Contexto:** Search Console no muestra ninguna impresión para búsquedas de bomberos de Cataluña. «Proves físiques bombers» es una búsqueda habitual y el primer examen de la 81/26 está previsto para el 30/01/2027.
- **Decisión:** se reutiliza la guía de la prueba física (ADR-052) para `/oposiciones/bombers-generalitat/prueba-fisica`, con los datos de la base 6.1.2 y el annex 3 de la Resolució ISP/3218/2026, leídos en el DOGC el 18/11/2026. La guía genérica admite ahora baremos de medio punto (`Scale.pointStep`), marcas de tiempo en minutos y segundos (`time`, `parseTime` y `formatTime`), nombres de baremo propios (`groups`: «Mujeres» y «Resto de personas») y guías sin mínimo por ejercicio (`minPerExercise: 0`).
- **Consecuencias:** la ficha enlaza la guía y el sitemap la incluye sin cambios. Los textos de la guía de Mossos no cambian.

## ADR-069 · Títulos SEO de las guías empiezan por «Oposiciones …» (2026-11-18)

- **Contexto:** Search Console (28 días a 16/11/2026): 159 impresiones, 12 clics, posición media 41,9. Las búsquedas reales empiezan por «oposiciones …» (la primera, «oposiciones guardia urbana barcelona», 16 impresiones en la posición 64), pero muchos títulos empezaban por el nombre del cuerpo.
- **Decisión:** los `seoTitle` (es/ca) de las guías empiezan por «Oposiciones/Oposicions + cuerpo» seguido de lo que se busca (examen, temario, pruebas, cortes), con 70 caracteres como máximo (test unitario). No cambian h1, textos ni datos.
- **Consecuencias:** mejor coincidencia con la búsqueda y más CTR esperado; medir en Search Console a las 2-3 semanas.

## ADR-070 · Embudo: psicotécnicos de prueba y clics en «Crear cuenta» (2026-11-18)

**Contexto:** el embudo de /admin (ADR-047, ADR-065) solo contaba como primer paso el test gratis. Quien hacía un psicotécnico de prueba sin cuenta no aparecía, aunque /psicotecnicos es la página a la que más se llega desde ChatGPT. Tampoco se sabía cuántos de los que hacen el test gratis pulsan «Crear cuenta», así que no se podía separar «el final del test no convence» de «el registro asusta».
**Decisión:** `funnel_daily` admite `psycho_start` (primer ejercicio respondido de un psicotécnico de prueba, una vez por prueba, por tipo), `sample_signup` (clic en «Crear cuenta» dentro del test gratis, por oposición) y `psycho_signup` (clic en «Crear cuenta» al acabar un psicotécnico de prueba). Siguen siendo contadores diarios sin IP ni usuario, escritos solo por el servidor con límite por IP. `admin_funnel()` añade `psycho_start`, `signup_clicks`, los clics por oposición y `by_psycho`. El embudo del panel pasa a 9 pasos: los dos nuevos se comparan con las visitas. Migración `20261118000200_funnel_more_steps.sql` y copia en `supabase/preview/92-embudo-mas-pasos.sql`.
**Consecuencias:** los pasos nuevos salen a 0 antes del 18/11/2026. Si los clics son altos y las cuentas bajas, el problema está en el registro; si son bajos, en el final del test.

## ADR-071 · Más contenido y enlaces internos en las fichas con más impresiones (2026-11-20)

- **Contexto:** Search Console (3–18/11/2026): 343 impresiones, 16 clics, posición media 46,4. Las fichas con más impresiones están entre la posición 50 y la 76: Administrativo del Estado (47 impresiones, 69,4), Guardia Urbana (34, 53,5) y Tramitación Procesal (27, 76,4). Además, `/psicotecnicos?tipo=synonyms` salía en Google aunque su canónica es `/psicotecnicos/<tipo>`, porque los chips enlazaban con `?tipo=`.
- **Decisión:** (1) bloque «Otras oposiciones parecidas» en cada ficha con 3 enlaces fijos (`relatedExamGuides`); (2) 8 preguntas frecuentes nuevas en esas tres fichas (plazas, temario, pruebas, fecha, nota de la última plaza), solo con datos ya verificados en la guía; (3) los chips de `/psicotecnicos` enlazan a la página canónica de cada tipo.
- **Consecuencias:** más texto que responde a lo que se busca, FAQPage más completo y enlaces internos entre fichas. Medir posición de esas tres fichas en 2-3 semanas.

## ADR-072 · Resumen del panel con comparativa y selector de periodo (2026-11-25)

- **Contexto:** joel quiere ver mejor los datos en /admin. La portada mezclaba cifras de hoy, 7 y 30 días en tarjetas separadas, el embudo tenía su propio selector y no se veía si algo subía o bajaba.
- **Decisión:** selector único 7/30/90 días (`?periodo=`, acepta el antiguo `?embudo=`) que mueve resumen, gráficas y embudo. Arriba, 6 cifras clave con flecha y % frente a los mismos días justo antes: visitas, cuentas nuevas, visitas que crean cuenta (en puntos), alumnos que practican, ingresos (packs pagados + primer pago de Premium nuevos, solo Stripe real) y Premium de pago activos (con ingreso mensual estimado a precio de lista y regalados aparte). Línea «Hoy, hasta ahora». Las gráficas diarias marcan la media con una línea discontinua y tienen fecha también en medio. Nueva función `admin_overview(p_days)` (SECURITY DEFINER + `is_admin()`, solo agregados, 1–90 días); migración `20261125000100_admin_overview.sql` y copia en `supabase/preview/93-resumen-panel.sql`. Cálculos puros en `src/lib/admin/overview.ts`. Añadido a petición de joel: bloque «Alumnos» con los 10 que más lo usan en el periodo (tiempo dentro, preguntas respondidas, días) y los 10 últimos en usarlo (lo más reciente entre latido, respuesta, inicio de sesión y actividad), sin cuentas de administración y con enlace a su ficha; función `admin_user_ranking(p_days, p_limit)` en la misma migración.
- **Consecuencias:** las renovaciones de Premium no se guardan como pedido, así que «Ingresos» no es el total cobrado (lo dice el texto de ayuda; el exacto está en Stripe). Si se quiere el total exacto, guardar `invoice.paid` del webhook.

## ADR-073 · Final del test gratis y de los psicotécnicos de prueba: qué ganas con la cuenta (2026-11-28)

**Contexto:** con los contadores de ADR-070, en la semana del 14 al 20/11 terminaron el test gratis 12 personas y ninguna pulsó «Crear cuenta». En los psicotécnicos de prueba, 2 de 29. El resultado solo tenía un botón y una frase gris; no quedaba claro para qué crear la cuenta.
**Decisión:** componente `SignupPitch` (`src/components/signup-pitch.tsx`) al acabar el test gratis y al acabar un psicotécnico de prueba sin sesión: «Sigue con tu cuenta gratis» con las cuatro cosas reales del plan gratuito (plan semanal, test de los 3 primeros temas con repaso de fallos, primer simulacro gratis, muestra de psicotécnicos de 5 por tipo), botón destacado «Crear cuenta gratis» y la nota «Sin tarjeta. En menos de un minuto, también con Google». En el test gratis se repite en corto al final del repaso de fallos, donde termina la página. «Repetir el test» queda como botón secundario. No se promete guardar el resultado anónimo (ADR-041). Los clics siguen contando en el embudo (`sample_signup`, `psycho_signup`). Textos en es y ca (`signupPitch`). Sin SQL.
**Consecuencias:** medir en /admin los clics en «Crear cuenta» frente a los que terminan el test. Si cambia el plan gratuito (ADR-035, ADR-048, ADR-067), actualizar `signupPitch.items`.

## ADR-074 · Ampliación de Mossos y Auxilio Judicial, las oposiciones con menos contenido (2026-11-29)

**Contexto:** al calcular el tiempo para terminar todo el contenido de cada oposición, Mossos salía con 22 h (336 preguntas de temario) y Auxilio Judicial con 36 h (702), frente a 47-62 h del resto. joel pidió «Mejora los que menos tienen».
**Decisión:** subir sus temas a unas 40 preguntas, como el resto. Mossos: 283 preguntas nuevas en 17 temas (lote `-lot3`, fuente `fuente-preguntas/lot3/*.txt` y `build_lot3.py` en fuentes-oficiales, que comprueba la cita literal contra `guia-2026/<T>.txt` y que el enunciado no repita uno existente). Justicia: 20 nuevas en J01-J04, J06-J08, J11-J14, J16, J19-J22 y J25 (340), añadidas a `fuente-preguntas/<J>.txt`, comprobadas con `justicia/nuevas-2026-11-29/check.py` y `build.py`; suman también a Tramitación porque comparten temario. Preview 94- carga en borrador y 95- publica como titular solo las de este lote (por `content_hash`), salvo las 2 dudosas (arts. 143.1 LEC y 67.3 LRC), que quedan en borrador para joel. Packs y simulacros las toman solos por prefijo de tema.
**Consecuencias:** Mossos pasa de 336 a 619 preguntas de temario y Auxilio de 702 a 1.040 (Tramitación, de 1.132 a 1.470). En B8 y A5 se evitaron las cifras que cambian las esmenes de setembre de 2026.

## ADR-075 · Auditoría SEO/GEO: datos estructurados, «Cómo trabajamos» y convocatoria AGE 2026 (2026-12-02)

**Contexto:** joel pidió una auditoría SEO/GEO/AEO completa sin cambiar diseño ni funciones. La base técnica (robots, sitemap con hreflang, canonicals, llms.txt, IndexNow, FAQ/Breadcrumb/Quiz) ya estaba bien. Faltaban: Course/Offer con precios, listas en catálogo e índice de psicotécnicos, perfiles de la marca en Organization, una página de confianza (fuentes, revisión, errores, precios, contacto) y precios en llms.txt. Los títulos de «Psicotécnicos de <oposición>» pasaban de 70 caracteres. El 26/11/2026 salió la convocatoria AGE 2026 (BOE-A-2026-24839) y las guías de Auxiliar y Administrativo quedaban desfasadas.
**Decisión:** `courseLd` en cada ficha con Premium a la venta (oferta gratis si hay temas gratis y Premium mensual/anual de la BD; sin horas, valoraciones ni cifras de alumnos); `itemListLd` + migas en `/oposiciones` y `/psicotecnicos`; `sameAs` (Instagram, TikTok) y correo en Organization; página `/como-trabajamos` (AboutPage) con precios leídos de `exam_offer`, enlazada en el pie, sitemap y llms.txt; llms.txt con planes y precio de Premium por oposición; títulos de psicotécnicos por oposición sin el paréntesis final y con la plantilla «Psicotécnicos {exam} gratis con solución». Guías de Auxiliar y Administrativo actualizadas con lo leído en el BOE (`docs/research/age-convocatoria-2026.md`), conservando las notas de corte de 2025 como histórico.
**Consecuencias:** sin cambios de BD, diseño ni flujos. La página «Cómo trabajamos» dice que el proyecto lo gestiona una persona con ayuda de IA (joel lo revisa en la PR). La duración del simulacro de Auxiliar en la app (BD) queda pendiente de joel. Nuevas páginas de contenido (tests por ley, comparativas, guías) se proponen aparte para aprobación.

## ADR-076 · Test por ley, calculadora de nota y simulacro de Auxiliar a 110 minutos (2026-12-02)

**Contexto:** tras la auditoría (ADR-075) joel pidió aplicar las mejoras y saber por qué la competencia sale delante. Los que ganan tienen una página exacta por búsqueda («test Constitución», «calcular nota Auxiliar»). La convocatoria AGE 2026 pasa el ejercicio único de Auxiliar a 110 minutos.
**Decisión:** `/test/[ley]` (registro en `src/lib/seo/law-tests.ts`) con preguntas del día de los temas YA gratis de una oposición de origen (las 10 segundas de 20, para no repetir las del test gratis de esa oposición), estructura de la norma según el BOE, oposiciones en las que entra y FAQ; primera: Constitución Española (temas gratis de Auxiliar/Administrativo). `/oposiciones/[slug]/calcular-nota` (registro en `score-calculators.ts`) para Auxiliar y Administrativo: netas = aciertos − errores/3 por parte, frente a la última nota de corte de la guía; se calcula en el navegador. Ambos en sitemap, llms.txt y enlazados desde la ficha y el test gratis. Preview 97- pone el simulacro completo de Auxiliar a 110 minutos.
**Consecuencias:** sin preguntas Premium expuestas. El test de la Ley 39/2015 no se hace aún: sus preguntas no están en ningún tema gratis y abrirlas cambia la oferta (decisión de joel).

## ADR-077 · Test de la Ley 39/2015 con un pack gratis propio (2026-12-02)

**Contexto:** joel aprobó hacer el test de la Ley 39/2015 «dejando gratis unas pocas preguntas, como con la Constitución». Sus preguntas estaban todas en el tema I.11 de Auxiliar, que es Premium.
**Decisión:** pack GRATIS `age-aux-ley-39-2015-gratis` en Auxiliar del Estado con 20 preguntas publicadas del tema I.11 cuya fuente es la Ley 39/2015 (BOE-A-2015-10565), elegidas de forma estable (preview 98-). Función `pack_sample_questions(slug, limit)` (migración 20261202000100, SECURITY DEFINER, solo packs gratis publicados) para que `/test/[ley]` enseñe solo las de ese pack; la corrección sigue en `check_exam_sample_answer`. `LawTest.packSlug` y `shortName` (títulos ≤70).
**Consecuencias:** el resto del tema I.11 sigue siendo Premium. Esas 20 preguntas también salen en el test gratis de Auxiliar y en la biblioteca de quien la prepara. Para otra ley, mismo patrón: un pack gratis pequeño y una entrada en `law-tests.ts`.

## ADR-078 · Tests de Ley 40/2015, Word y Excel, e índice /test (2026-12-02)

**Contexto:** joel pidió «subir posiciones». Las búsquedas «test ley 40/2015», «test word oposiciones» y «test excel oposiciones» tienen mucho volumen y competidores con una página por norma; nosotros solo teníamos Constitución y Ley 39.
**Decisión:** mismo patrón que ADR-077: tres packs GRATIS de Auxiliar del Estado con 20 preguntas publicadas cada uno, elegidas de forma estable (preview 99-): `age-aux-ley-40-2015-gratis` (tema I.8, solo preguntas cuya fuente es BOE-A-2015-10566), `age-aux-word-gratis` (tema II.8) y `age-aux-excel-gratis` (tema II.9). `LawTest.kind` distingue «law» (artículos del BOE, textos `seo.lawTest`) de «office» (qué entra del programa de la convocatoria, textos `seo.officeTest`). Índice `/test` (ItemList) que lista solo los tests con preguntas suficientes, enlazado desde el pie y en el sitemap. `lawQuestions` pasa a `src/lib/seo/law-test-questions.ts` para compartirlo.
**Consecuencias:** el resto de los temas I.8, II.8 y II.9 sigue siendo Premium. Una página sin preguntas da 404 y no sale ni en el índice ni en el sitemap.

## ADR-079 · Del psicotécnico de prueba al registro, con el tipo elegido (2026-12-06)

**Contexto:** medición de la semana 30/11–6/12 tras ADR-073: el test gratis casi no se usa (2 empiezan, 0 terminan), pero 83 personas prueban un psicotécnico, sobre todo llegadas desde ChatGPT a /psicotecnicos, y solo 2 pulsan «Crear cuenta» (2,4 %). La invitación solo salía al acabar los 10 ejercicios, hablaba de temario y simulacros, y tras registrarse la persona perdía el psicotécnico que estaba haciendo.
**Decisión:** (1) desde el 4.º ejercicio de un psicotécnico de prueba sin sesión sale bajo la tarjeta una invitación breve («psycho-nudge») que no interrumpe el ejercicio; (2) `SignupPitch` tiene `variant="psycho"` con lo que gana quien entrena psicotécnicos (resultados guardados, repaso de fallos, plan, test y primer simulacro); (3) los enlaces llevan `?psico=<tipo>` (`signUpPath(exam, psycho)`), el registro lo pasa al onboarding (`onboardingPath`, también vía `next` del proxy y de Google), el onboarding marca el objetivo «Mejorar en psicotécnicos» y, al guardar, lleva a `/app/practica?tipo=<tipo>&welcome=1` con ese tipo ya elegido (si le queda cupo gratis) y un aviso de bienvenida. Ambos clics cuentan como `psycho_signup`. Sin SQL.
**Consecuencias:** quien llega por un psicotécnico ya no va al panel tras el onboarding (el tutorial de bienvenida sale la primera vez que entra en él). Un `psico` inválido se ignora en todos los pasos. Medir en una semana: clics en «Crear cuenta» / psicotécnicos de prueba (antes 2,4 %).

## ADR-080 · Visitas por campaña de oposición (utm_campaign) (2026-12-07)

**Contexto:** el plan de visitas por oposición (7/12/2026) pone enlaces con `?utm_source=<canal>&utm_campaign=<oposición>` en Telegram, historias y la bio, pero la web solo guardaba el origen: no se podía saber qué oposición traía visitas. Además, `/test/*`, las calculadoras de nota y `/como-trabajamos` contaban como «/otros» en las páginas de entrada, y `utm_source=telegram` no se reconocía.
**Decisión:** tabla nueva `campaign_daily` (día, campaña, origen, visitas), igual de anónima que `traffic_daily`, escrita solo por `service_role` con `track_campaign()` y leída por el personal (RLS `is_staff`). El servidor normaliza `utm_campaign` a una lista cerrada (`bombers`, `age`, `auxiliar`, `administrativo`, `justicia`, `tramitacion`, `auxilio`, `mossos`, `pn`, `gc`, `iipp`, `presons`, `gub`, `policia-local`, `psicotecnicos`, `general`; acepta también los slugs largos) y cualquier otro valor cuenta como `otra`. /admin/trafico muestra «Visitas por oposición» y «Oposición · origen». `normalizePath` admite `/test`, `/test/<ley>`, `/oposiciones/<x>/calcular-nota` y `/como-trabajamos`; `UTM_ALIASES` suma telegram, whatsapp, youtube y x. No toca `traffic_daily`.
**Consecuencias:** migración 20261207000100 y preview 100-. Los enlaces sin `utm_campaign` siguen contando igual que antes. Las cifras por campaña empiezan a contar desde el despliegue.

## ADR-081 · Tarjetas regalo de Premium (2026-12-10)

**Contexto:** joel quiere un regalo navideño para que familia o amigos regalen OPOSAPRUEBA a un opositor. Eligió (10/12/2026) dos tarjetas: 1 mes por 9,99 € y 3 meses por 24,99 €, y que se pueda imprimir una tarjeta o mandar un correo con el código. Aprobó que la web mande ese correo con Resend desde no-responder@oposaprueba.com.
**Decisión:** un regalo es un producto de pago único (`bundle`) con `config.gift.months`. Al pagar, `billing_record_payment()` crea el pedido y un código `OPOS-XXXX-XXXX-XXXX` (60 bits, tabla `gift_codes`, RLS: solo comprador, quien lo canjea y admin) en vez de dar acceso a quien paga. El reembolso anula el código y termina el Premium si ya se canjeó. `/regalo` (pública) vende; `/app/regalos` muestra los códigos, «Para/De/mensaje», la tarjeta A5 imprimible (`/app/regalos/<id>/tarjeta`, regla `.gift-print` en globals.css), el correo de la web (Resend, ahora o programado para Nochebuena/Reyes a las 9:00, máximo 3 envíos, sin guardar la dirección) y un mailto de respaldo; `/canjear` → `/app/canjear`, donde `redeem_gift_code()` da una suscripción `provider 'none'` de N meses del Premium elegido (alarga uno regalado; rechaza si ya paga Premium de esa oposición). Los códigos se activan en 12 meses. Casilla legal propia: devolución en 14 días mientras no se haya canjeado.
**Consecuencias:** migración 20261210000100 y preview 101- (también crea los dos productos y precios). Variable nueva `RESEND_API_KEY` en Vercel (sin ella no aparece el formulario de envío). Conviene que joel revise que las Condiciones recojan la devolución de regalos sin canjear.

## ADR-082 · Psicotécnicos por oposición más completos y calculadora de probabilidad de temas (2026-12-10)

**Contexto:** joel pidió mejorar el SEO. En Search Console (28 días al 8/12) el grupo de búsquedas más grande es «psicotécnicos Mossos» (gratis, online, test, en catalán: unas 500 impresiones entre las posiciones 50 y 65), seguido de «pruebas/proves físicas Mossos» (unas 250, posiciones 60 a 86) y de «psicotécnicos» (posición 31). Además salen búsquedas de «calcular probabilidad temas oposiciones» que caen en /psicotecnicos/probabilidad (posición 98), que no responde a esa intención. ChatGPT trae visitas a /psicotecnicos.
**Decisión:** (1) `/oposiciones/[slug]/psicotecnicos`: FAQ visible con FAQPage hecha solo con datos de la guía (formato oficial y tipos), «test aptitudinal» en la entrada y enlaces a los psicotécnicos de las demás oposiciones. (2) `/psicotecnicos`: sección «Psicotécnicos por oposición». (3) Mossos: título y H1 de la prueba física en plural («Pruebas físicas» / «Proves físiques»), como se busca. (4) Página nueva `/calculadora-probabilidad-temas` (hipergeométrica, en el navegador, sin datos de convocatorias), enlazada desde el pie, el sitemap y llms.txt. (5) llms.txt lista los psicotécnicos de cada oposición.
**Consecuencias:** no cambia el diseño ni la base de datos. La URL de la prueba física sigue siendo `/prueba-fisica`.

## ADR-083 · Mejoras tras revisar quién sale por delante (2026-12-11)

**Contexto:** joel pidió revisar por qué otras webs salen por delante. En «psicotécnicos Mossos gratis» las primeras ponen en el título el formato del examen (80 preguntas, 35 minutos) y tienen ejercicios resueltos escritos en la página; la nuestra solo mostraba un ejercicio interactivo (unas 450 palabras en el HTML). En «pruebas físicas Mossos» las primeras abren con una respuesta corta, dicen cuándo es la prueba y marcan su calculadora como herramienta.
**Decisión:** (1) Título propio de `/oposiciones/mossos-esquadra/psicotecnicos` con el formato oficial que ya está en la guía (`PSYCHO_TITLE` en `exam-psycho.ts`). (2) En todas las páginas de psicotécnicos por oposición: tipos que entrenan la prueba en el bloque «En resumen» y un ejemplo resuelto fijo por tipo (semilla fija, el mismo componente que las páginas por tipo). (3) En `/prueba-fisica`: bloque «En resumen» generado de los datos de la guía (ejercicios, nota mínima), sección «Cuándo es la prueba física» con las fechas del calendario de la guía de la oposición (solo si las hay) y `calculatorLd` (WebApplication). Título de Mossos con «fechas».
**Consecuencias:** no cambia la base de datos ni el diseño (mismos componentes y estilos). Ninguna cifra nueva: todo sale de `exam-guides.ts` y `physical-tests.ts`. No se copia texto de la competencia.

## ADR-084 · Guía paso a paso en la ficha de cada oposición (2026-12-11)

**Contexto:** joel prepara una historia por oposición para la destacada «Oposiciones» de Instagram con un sticker de enlace. No quiere mandar directamente al test: prefiere una página de bienvenida con un tutorial que se vaya pasando.
**Decisión:** la ficha `/oposiciones/[slug]` abre una guía con `?guia=1` para visitantes sin sesión (`ExamTourGate`, mismo `SpotlightTour` que la portada, ADR-057). Pasos: bienvenida, vídeo de la oposición, datos clave, test gratis (interactivo), qué tienes gratis y «Empieza a prepararla» (interactivo). Los pasos cuyo elemento no existe en esa ficha se saltan; los títulos no llevan número por eso.
**Consecuencias:** sin `?guia=1` la ficha no cambia y sigue en caché (ISR). Sin SQL. Enlaces de las historias: `https://www.oposaprueba.com/oposiciones/<slug>?guia=1`.

## ADR-085 · Efectos en las guías paso a paso (2026-12-11)

**Contexto:** joel pidió que la guía «ilumine» la zona que hay que leer (que se amplíe y reduzca) y que, al cabo de un rato, el botón de avanzar llame la atención.
**Decisión:** en `SpotlightTour` (vale para las tres guías: alumno, portada y ficha) el marco resaltado late con brillo turquesa y un 2,5 % de escala (`.tour-spot`); la tarjeta entra con un fundido corto en cada paso (`.tour-card`); si en 4 s nadie pulsa, el botón «Empezar/Siguiente/Entendido» late (`.tour-nudge`, `data-nudge`). En la ficha se resalta solo el reproductor del vídeo, que cabe en la pantalla del móvil.
**Consecuencias:** con «reducir movimiento» del sistema no hay animación (regla global de `globals.css`). En E2E, el botón que late no está «quieto»: se pulsa con `force` cuando el test espera a que lata.

## ADR-086 · Portada: «Gratis y sin registro» (2026-12-12)

**Contexto:** joel pidió seguir mejorando el SEO y la portada. Las páginas gratuitas que mejor posicionan (psicotécnicos por oposición, pruebas físicas, calculadoras, tests por ley) solo se enlazaban desde el pie o desde otras páginas internas; la portada, que es la página con más autoridad, no las enlazaba desde el contenido, y quien llega a la portada no veía que puede practicar sin cuenta.
**Decisión:** sección nueva en la portada, antes del catálogo, con cuatro tarjetas (tests de leyes y ofimática, psicotécnicos por oposición, pruebas físicas, calculadoras). Se genera de los datos que ya existen (`lawTests` con preguntas publicadas, `examPsychoSlugs`, `physicalGuides`, `scoreCalculators`): al añadir una página gratuita nueva aparece sola. Mismos componentes y estilos de la portada (`Section`, `SectionHeader`, `Card`, `IconBadge`).
**Consecuencias:** sin cambios de base de datos. Los textos van en `landing.freeTools` (`landing.free` ya era el plan gratuito de precios).

## ADR-087 · Portada: título con palabras clave, catálogo completo y plazos oficiales (2026-12-12)

**Contexto:** propuesta a joel tras la sección «Gratis y sin registro» (ADR-086); respondió «Si, lo que tú veas». El H1 de la portada («Prepara tu oposición con método, no a ciegas») no decía lo que se busca; el catálogo solo mostraba 6 de las oposiciones; y la portada no mostraba fechas, que es lo primero que busca un opositor.
**Decisión:** (1) H1 «Test de oposiciones y psicotécnicos con método» (ca «Tests d'oposicions i psicotècnics amb mètode»), con el mismo resaltado. (2) El catálogo de la portada muestra todas las oposiciones. (3) Franja «Plazos y fechas oficiales» bajo el hero: `src/lib/seo/upcoming-dates.ts` apunta a entradas del calendario de cada guía (por su etiqueta) con una fecha `until` hasta la que se muestran; no escribe fechas nuevas y se oculta sola cuando no queda ninguna vigente.
**Consecuencias:** sin cambios de base de datos. Hay que añadir entradas a `UPCOMING` cuando una guía tenga una fecha oficial nueva (la revisión SEO semanal lo revisa).

## ADR-088 · Menos «/otros» en el panel de tráfico (2026-12-12)

**Contexto:** joel compartió /admin/trafico (30 días): «/otros» es la 2.ª página de entrada (455 visitas, 29 desde Google) y no se sabe qué hay dentro. `normalizePath` mandaba ahí la zona privada (`/app/*`, `/admin/*`), la calculadora de temas y `/canjear`.
**Decisión:** la zona privada se agrupa en `/app` y `/admin` (sin ids ni subrutas, para no crear cardinalidad ni guardar nada personal); `/calculadora-probabilidad-temas` y `/canjear` cuentan con su ruta.
**Consecuencias:** sin migración (la columna ya admite esas rutas). Las cifras anteriores no cambian.

## ADR-089 · Embudo tras la entrada: correo de confirmación y test gratis a medias (2026-12-12)

**Contexto:** embudo de 30 días a 12/12/2026: 3.038 visitas → 65 empiezan el test gratis y solo 14 lo terminan (21,5 %); 407 prueban un psicotécnico → 8 clics en «Crear cuenta»; 23 cuentas → 16 terminan la bienvenida (69,6 %) → 10 practican → 0 pagan. Varias cuentas no llegan a entrar nunca. Además, las plantillas de correo de producción (ADR-022) llevan siempre a `/app/onboarding` sin consulta, así que la oposición (`?exam=`, «Preparar esta oposición») y el psicotécnico (`?psico=`, ADR-079) elegidos antes del registro se perdían al confirmar el correo; solo funcionaba en local y con Google.
**Decisión:** (1) `signUpAction` guarda `signup_exam` y `signup_psycho` (validados con `examFromNext`/`psychoFromNext`) en los metadatos de la cuenta, y el onboarding los usa si la URL no trae `?exam`/`?psico` (solo preseleccionan; se validan contra el catálogo y `PSYCHO_TYPES`). (2) `/verifica-tu-correo`: botón «Abrir Gmail/Outlook/Yahoo/iCloud» según el dominio (`mailAppFor`; Gmail abre la búsqueda del remitente también en spam), «Reenviar el correo» (`resendSignupAction`, mismo límite por IP que el acceso y respuesta idéntica exista o no la cuenta) y enlace para registrarse de nuevo si el correo estaba mal; la dirección se valida con `emailSchema`. (3) Test gratis: desde la 5.ª pregunta, «Terminar y ver mi nota» enseña el resultado y la invitación con lo respondido (nota sobre las respondidas y aviso de cuántas fueron). Sin SQL.
**Consecuencias:** `sample_finish` cuenta también a quien termina antes; al comparar con semanas anteriores, el paso 3 sube por definición. El paso a pago (0 de 10) no cambia aquí: el plan ya marca con candado las tareas Premium; queda como propuesta a joel (prueba gratis del Premium o descuento de primer mes, decisión de precio).

## ADR-090 · 50 % el primer mes del Premium mensual (2026-12-13)

**Contexto:** de 10 cuentas que practican en 30 días, 0 pagan. joel eligió el 13/12/2026 un descuento del 50 % en el primer mes («nada de gratis», sin días de prueba).
**Decisión:** `firstMonthEligible`: solo Premium mensual y solo si el alumno no tiene ninguna fila en `subscriptions` (ni activa, ni cancelada, ni regalada). En el pago, `ensureFirstMonthCoupon` crea una vez el cupón de Stripe `oposaprueba-primer-mes-50` (50 %, `duration: once`) y lo reutiliza; la sesión de Checkout lleva `discounts` y, como Stripe no los combina, sin `allow_promotion_codes`. Si Stripe no deja leer o crear el cupón, la compra falla como cualquier error de Stripe en vez de cobrar el precio completo a quien espera el 50 %. Se anuncia junto al precio en «Qué incluye» (para todos, con la condición) y en Mi perfil (solo si cumple). `FIRST_MONTH_PERCENT = 0` lo quita.
**Consecuencias:** la clave restringida de Stripe en producción necesita permiso de escritura en Cupones. El anual no cambia. Quien tenga el cupón no puede usar además un código promocional en ese pago.

## ADR-091 · Límite de intentos compartido en Postgres (2026-12-13)

**Contexto:** `createRateLimiter` guardaba los intentos en un `Map` del proceso. En Vercel cada instancia tiene el suyo, así que el tope de 10 intentos por IP en entrar, registrarse y el resto de acciones de acceso no se cumple (SEC-002). No hace falta un servicio nuevo.
**Decisión:** Tabla `rate_limit_buckets` y función `consume_rate_limit`, llamada con la service role. La función bloquea el cubo, aplica la misma ventana deslizante de antes y borra los cubos caducados. Lo que se guarda es el HMAC-SHA256 de la clave entera (acción e IP, o usuario); el pepper es `SUPABASE_SERVICE_ROLE_KEY`, que ya está en el servidor. RLS activada, sin políticas, y sin permisos de tabla para `anon`, `authenticated` ni `service_role`. Solo `service_role` ejecuta la función.
Si la función todavía no existe, se usa el mapa en memoria de esa instancia para no dejar a nadie fuera mientras la migración no está aplicada. Cualquier otro fallo del almacén cierra el intento en acceso, cuenta (borrar, contraseña, correo) y regalos (canje y correo): si no, la fuerza bruta, el spam de correos o la prueba de códigos quedarían abiertos mientras GoTrue o el canje siguieran respondiendo. El contador del embudo (test gratis y psicotécnico de prueba) se deja pasar, porque solo evita inflar una métrica. Los topes no cambian. `AUTH_RATE_LIMIT_MAX` sigue valiendo solo en local.
**Consecuencias:** Migración `20261213201000_shared_rate_limit.sql`. En producción se aplica a mano (`supabase db push`) antes de que el código nuevo atienda tráfico; Vercel no aplica migraciones. Si el código llega antes, el límite sigue siendo por instancia y el acceso no se corta. Sin dependencias nuevas.

## ADR-092 · Banco de /entrevista revisado y ampliado (2026-12-13)

**Contexto:** /entrevista (#105, del otro asistente) salió publicada con 8 preguntas y 12 frases generadas por IA sin revisión humana, y con poco contenido para ser Premium. joel pidió el 13/12/2026 que Claude lo revisara y ampliara «según su conocimiento»: esa es su aprobación para publicarlo.
**Decisión:** se revisan las 20 piezas (válidas, redacción propia). Se añaden 15 preguntas ligadas a las competencias que citan las bases (GC: normas, responsabilidad y madurez, sacrificio, autocontrol, habilidades sociales, adaptación; PN: socialización, comunicación, orientación a metas…) y a la policía de proximidad para Mossos, Guardia Urbana y policías locales: 16-18 por cuerpo. La pregunta «biodata» solo va a GC y PN (Mossos no tiene cuestionario biográfico). La personalidad pasa a 28 frases: 10 pares de coherencia y 8 de sinceridad; los nuevos pares van separados entre sí. La muestra gratis no cambia (las 2 primeras preguntas y las 3 primeras frases).
**Consecuencias:** sigue siendo práctica orientativa, no el test oficial. Si una convocatoria cambia sus competencias, revisar `src/lib/interview/questions.ts`.

## ADR-093 · Índice de psicotécnicos con guía breve y FAQ (2026-12-14)

**Contexto:** revisión SEO semanal. Search Console no estaba disponible ese día porque el Chrome de joel estaba desconectado. Según el panel de tráfico de joel (30 días a 12/12), /psicotecnicos es la página que más visitas trae de ChatGPT (207). Además, «psicotecnicos» estaba en la posición 31 de Google. Las webs que salen por delante (opositatest, redopositor) explican qué es un psicotécnico y cómo prepararlo, con tipos y ejemplos. Nuestro índice tenía de H1 solo «Psicotécnicos», sin texto explicativo y sin FAQ.
**Decisión:**

- H1 «Test psicotécnicos gratis para oposiciones».
- Sección «Qué es un psicotécnico de oposiciones» y «Cómo prepararlo».
- 4 preguntas frecuentes con FAQPage.
- Todo con texto propio y genérico. Lo que depende de cada convocatoria (preguntas, tiempo, penalización) remite a la página de cada oposición, que sale de la guía verificada.
  **Consecuencias:** no cambia la base de datos ni el diseño. Los textos están en `seo.psychoHub`.

## ADR-094 · Promo de Navidad y correo de campaña a los alumnos (2026-12-15)

**Contexto:** joel pidió el 15/12/2026 mandar el miércoles 16/12 a las 10:00 un correo a todas las cuentas con el 50 % del Premium hasta el 25/12 y la opción de regalarlo, y dar a la web un aire navideño. El 50 % del primer mes ya se aplicaba solo (ADR-090), y Stripe no deja meter además un código, así que el correo dice «sin código». joel eligió enviar a todas las cuentas con enlace de baja (no solo a quien marcó «recibir novedades») y que la oferta termine de verdad el 25/12.
**Decisión:**

- `FIRST_MONTH_ENDS_AT` = 25/12/2026 23:59 de Madrid: `firstMonthEligible` y los avisos de precio dejan de ofrecerlo después.
- `/admin/correos`: cuenta la audiencia, vista previa, copia de prueba y «Programar envío» con Resend (`scheduled_at`, de uno en uno por el límite de Resend, clave de idempotencia por alumno). No van cuentas internas (`oposaprueba@gmail.com` y sus alias +, dominios `.test`), personal, sin confirmar, suspendidas, dadas de baja ni quien ya tuvo Premium (la oferta no le vale).
- Baja: enlace firmado (HMAC del id con la service role) a `/baja`, que pide un clic, y `List-Unsubscribe` de un clic a `/api/baja`. Marca `app_metadata.promo_opt_out` en Auth y quita `marketing_consent`; sin migración. Si luego vuelve a marcar «novedades», las recibe.
- Política de privacidad: correos ocasionales con ofertas parecidas a lo que ya usa (art. 21.2 LSSI-CE), con baja en cada correo.
- Portada y web: franja de la promo en todas las páginas públicas, píldora en el hero, nieve CSS (quieta con movimiento reducido) y bloque «Promo de Navidad» con cuenta atrás y «Regalar Premium». Se ocultan solos al terminar (también en el navegador, por la caché de 10 min).
  **Consecuencias:** al pasar el 25/12 se puede borrar `src/components/christmas` y la franja. El registro no ofrece todavía rechazar las ofertas al crear la cuenta: añadirlo antes de otra campaña a todas las cuentas.

## ADR-095 · Requisitos de Guardia Urbana y «matrices visuales» (2026-12-18)

**Contexto:** Search Console, del 3/11 al 16/12: «oposiciones guardia urbana barcelona», «oposiciones guardia urbana» y «app oposiciones para guardia urbana barcelona» suman unas 155 impresiones, entre las posiciones 48 y 61. «matrices visuales» está en la posición 9,3. A la guía de Guardia Urbana le faltaban los requisitos, que la web oficial del cuerpo publica.
**Decisión:**

- Nueva FAQ «¿Qué requisitos hay para ser Guardia Urbana de Barcelona?», con los requisitos de la página oficial «Cómo se accede al cuerpo» (comprobada el 18/12/2026) y esa página añadida a las fuentes.
- seoTitle «… requisitos, examen y temario».
- «matrices visuales» en el título y la descripción de /psicotecnicos/matrices.
  **Consecuencias:** ninguna cifra nueva. La oferta de 67 plazas de 2026 que citan academias no se añade hasta leerla en el DOGC.

## ADR-096 · Tropa y Marinería: oposición sin temario, mecánica y memoria (2026-12-18)

**Contexto:** joel pidió buscar oposiciones con mucha demanda y eligió Tropa y Marinería (unas 4.500 plazas por ciclo, dos ciclos al año). Según las bases del primer ciclo de 2026 (Resolución 452/38557/2025, BOE-A-2026-436), la primera fase es concurso de méritos (30 %) más una prueba de aptitudes (70 %) que mide siete factores: verbal, numérico, espacial, mecánico, perceptivo, memoria y razonamiento abstracto. No hay temario. Las bases no publican el número de preguntas ni el tiempo.
**Decisión:**

- Ficha `tropa-marineria` (Ministerio de Defensa, categoría seguridad) con guía de los datos del BOE: requisitos, nota final (7·aptitudes + 3·méritos)/10, baremo, segunda fase y marcas físicas de ingreso. Sin calculadora de prueba física: es apto/no apto.
- Dos generadores nuevos y verificables: `mechanical` (engranajes, tren de engranajes, palanca, poleas móviles y plano inclinado ideales) y `memory` (cuadro de figuras o códigos que se ve 10 s y se oculta; casilla pedida u opción ausente). La presentación `memory` oculta el cuadro tras la cuenta atrás o con «Ya lo tengo» y lo vuelve a enseñar al corregir y en el repaso.
- Simulacro `tropa-simulacro-aptitudes-2027` con el formato que describen las academias (105 ejercicios, 15 por aptitud, 49 min, 4 opciones, sin penalización), marcado como orientativo. `pass_mark: 0` significa «sin nota mínima»: la oferta, la biblioteca y el resultado lo dicen así en vez de aprobado/suspendido.
- Plan sin temario: si la oposición tiene simulacro de psicotécnicos y ningún tema, el tiempo del temario va a psicotécnicos, hay al menos un simulacro por semana y la fase inicial se llama «de práctica».
- Pack de 10 simulacros (6,99 €) y Premium (12,99 €/mes, 79,99 €/año) como el resto. Datos en preview 102- (abre la ficha como disponible); en el seed queda «próximamente».
  **Consecuencias:** 17 tipos de psicotécnico (85 ejercicios gratis sin Premium). Cuando salga la convocatoria de 2027 hay que actualizar plazas y fechas de la guía.

## ADR-097 · Tropa y Marinería: simulacros por aptitud en Premium (2026-12-18)

- Contexto: joel pidió más tests y ejercicios para que el Premium de Tropa compense. La oposición no tiene temario oficial (concurso de méritos + prueba de aptitudes), así que el valor está en los psicotécnicos y los simulacros.
- Decisión: 8 simulacros más, solo configuración (`supabase/preview/103-tropa-simulacros-aptitud.sql`): uno corto de 35 (5 por aptitud, 17 min) y uno por cada aptitud de las bases (15 ejercicios en 7 min, el mismo bloque que el simulacro completo). Sin penalización ni nota mínima, orientativos, `included_in_premium`. El pack de 10 sigue cubriendo solo el completo.
- Los slugs (`tropa-simulacro-corto-35`, `tropa-simulacro-parte-N-…`) fijan el orden en la oferta, que ordena por slug.
- Test: `tests/unit/tropa-mocks.test.ts` comprueba que las 7 partes suman el simulacro completo y que los minutos siguen 7 por cada 15.

## ADR-098 · Tropa y Marinería: 20 exámenes tipo fijos (2026-12-18)

- Contexto: joel pidió «15 o 20» exámenes con el formato oficial de la prueba de aptitudes.
- Decisión: 20 productos `tropa-simulacro-examen-01…20` (preview 104-) con el formato del completo (105 / 49 min) y `config.fixed_seed`: `startMockAction` genera las semillas con `fixedSeeds` (mulberry32) en vez de al azar, así que cada examen es igual para todos y en cada intento (se puede repetir y comparar). `config.set` agrupa la serie en una línea de la oferta («20 exámenes tipo fijos»). Solo Premium.
- Ojo: si cambia la versión de un generador, cambian las preguntas de los exámenes tipo.

## ADR-099 · Tropa y Marinería: Premium con 4 exámenes tipo y pack de 20 a 35,99 € (2026-12-19)

- Decisión de joel: el Premium abre solo los exámenes tipo 1 a 4 (~420 ejercicios); quien quiera los 20 (2.100 ejercicios, ~15 h) paga 35,99 € de pago único.
- Preview 105-: `included_in_premium` solo en 01–04; títulos con dos cifras; bundle `tropa-20-examenes-tipo` (config.set, sin attempts → acceso para siempre a sus 20 hijos vía `has_product_access`), precio único 3599.
- UI: la oferta no trata un bundle con `config.set` como pack principal, lo muestra en «Packs sueltos» («20 exámenes para siempre, pago único») y la lista del Premium solo cuenta los simulacros con `included_in_premium`. En /app/simulacros el pack se ofrece también a quien tiene Premium, mientras no lo haya comprado.
- Nota: el primer simulacro gratis puede ser cualquiera de los exámenes tipo (regla general de mock_trial_available).

## ADR-100 · Productos como libros de temario en 3D que flotan (2026-12-19)

- Pedido de joel: ver los productos de cada oposición «como un libro de temario flotando». Le pasamos 3 borradores (libro 3D, pila de tomos, libro abierto) y eligió el libro 3D.
- `ProductBook` (src/components/store/product-book.tsx): libro de tapa dura girado con lomo, cantos de páginas y sombra que flota (solo CSS en globals.css, clases `pbook-*`; sin imágenes ni JS). Color por producto: gratis = cuaderno cuadriculado claro, Premium = azul marino con banda dorada, simulacros = turquesa, psicotécnicos = mostaza, exámenes tipo = azul pizarra. Colores fijos: es un objeto físico, igual en claro y oscuro.
- La portada lleva OPOSAPRUEBA, el nombre corto de la oposición (`bookExamTitle`: el de la guía, con el paréntesis final como subtítulo; sin guía, el título del Premium sin «Premium») y el tipo de producto.
- Dónde: ficha de oposición («Qué incluye»: gratis, Premium y packs sueltos), oferta de Premium en Mi perfil y packs a la venta en Simulacros (en tamaño pequeño, sustituye al candado).
- Decorativo (`aria-hidden`): el texto de la tarjeta ya dice qué es y cuánto cuesta. Con «reducir movimiento» no flota.
- 22/12/2026 (joel: «hazlo así»): también en «Precios» de la portada, un libro por plan (gratis y Premium) con «Tu oposición» en la portada.

## ADR-101 · Sitemap con /entrevista y x-default, canonical limpio de ?tipo= y CTR de prisiones y GUB (2026-12-20)

- Contexto: revisión de joel con datos de Search Console. Google indexaba variantes `/psicotecnicos?tipo=…`, el sitemap no tenía `/entrevista` ni `x-default` y dos páginas que ya están en la página 1 tenían poco CTR (prisiones de Cataluña: pos. 7,4, 351 impr., 1,4 %; psicotécnicos de Guardia Urbana: pos. 3,0, 3,2 %).
- Decisión: el sitemap añade `/entrevista` y las 5 fichas de `INTERVIEW_CORPS` en es/ca, y cada entrada lleva `x-default` (es) igual que el HTML. `/psicotecnicos?tipo=<tipo>` devuelve los metadatos completos de la URL limpia del tipo (canonical y hreflang juntos; antes solo cambiaba el canonical y no cubría series); un tipo desconocido apunta a `/psicotecnicos`.
- CTR: prisiones con «2026: 133 plazas y test gratis» (oferta 2026, Acord GOV/61/2026, ya en la guía); GUB psicotécnicos con título propio en `PSYCHO_TITLE` y descripción en el nuevo `PSYCHO_DESCRIPTION` (`exam-psycho.ts`), solo con datos de la guía (2.ª prueba, 0-21, mínimo 10,50).
- No se tocan `/entrevista/**` ni `legal/[doc]`: los cambia otra PR en paralelo.

## ADR-103 · Fichas «próximamente» con aviso por correo (2026-12-21)

- Tres oposiciones de mucha demanda que aún no tienen temario: Auxiliar Administrativo de la Generalitat (C2), Administrativo de la Generalitat (C1) y Gestión Procesal y Administrativa. Fichas públicas en es y ca con los datos de la Resolución PRE/212/2026 (DOGC 9595) y de las órdenes PJC/1549/2025 y PJC/1572/2025. Sin plazas ni fechas que no estén en esas fuentes; la fecha del ejercicio no se afirma si el anuncio que la fija no está citado.
- La ficha y el aviso son gratis. No hay producto de pago de estas tres. Las parecidas que ya están abiertas siguen con test gratis y Premium.
- Los textos van en `src/lib/coming-soon/`, no en `messages/*.json`. Las rutas estáticas conviven con `/oposiciones/[slug]`. Entran en el sitemap solo cuando la migración las publica como `coming_soon` (`isExamIndexable`).
- Correos en `exam_availability_alerts`, solo con consentimiento, vía `subscribe_exam_alert()` (service role). El formulario usa el límite compartido (5 intentos / 10 min por IP) y un campo señuelo. Si la migración no está aplicada, la ficha sigue y el formulario dice que no puede guardar el aviso.

## ADR-102 · Más ejercicios resueltos fijos en las páginas de psicotécnicos (2026-12-21)

- Contexto (revisión semanal): en «psicotécnicos Mossos gratis» seguimos en la posición 50-57; las tres primeras webs (mossolabacademy, testpolicia, redopositor) enseñan muchas preguntas resueltas en el HTML (p. ej. 40, con FAQPage y Quiz). Nuestras páginas tenían un ejemplo fijo por tipo y el resto se genera en cada visita, así que el rastreador ve poco contenido estable.
- Decisión: las páginas de psicotécnicos por oposición pasan a dos ejemplos resueltos por tipo (dificultad 3 y 4, semillas fijas), y `/psicotecnicos` gana una sección «Ejemplos resueltos» con 8 tipos habituales. Mismo componente `WorkedExamples`, sin cambios de diseño. Ejercicios propios de nuestros generadores, nada copiado.
- Fechas de la portada: la entrada de la prueba física de Mossos caduca hoy sola; quedan las solicitudes de AGE.

## ADR-104 · Simulacros en vivo con ránking por oposición (2026-12-21)

- Contexto: el simulacro actual (`mock_start` / `mock_submit`) es individual, baraja preguntas y enseña la solución al entregar. Un simulacro en vivo tiene que ser el mismo para todos y no puede filtrar respuestas mientras la ventana sigue abierta.
- Decisión: edición por oposición (`live_mock_editions`) con el examen congelado en `live_mock_items` y la clave solo en `live_mock_keys` (sin GRANT). La nota se calcula al entregar y se guarda en `live_mock_results`, pero `live_mock_result`, `live_mock_ranking` y `live_mock_review` no la devuelven hasta `closes_at`. El ránking usa un alias (nunca el `display_name`).
- Gratis: una participación por oposición. Al cerrar, nota, aciertos/fallos/blancos, puesto, percentil, la nota mínima habitual del ejercicio y el umbral del 30 % mejor de esa edición (dato del grupo, no una nota de corte oficial). Premium de la oposición, o el Premium global: el resto de ediciones, el desglose por temas, la revisión de fallos y el historial completo. Esas piezas no salen de SQL si no hay Premium; el servidor vuelve a comprobarlo antes de pintar.
- Rutas: `/app/en-vivo` y `/admin/en-vivo` (sin entrada nueva en la navegación). Textos es/ca en `src/lib/live-mock/copy.ts`.
- Migración `20261221220300`. Hay que aplicarla en Supabase (`supabase db push`) antes de usar la pantalla en producción.

## ADR-105 · Alertas de convocatoria por correo y plan anclado a la fecha real (2026-12-21)

- Contexto: quien sigue una oposición no tiene forma de enterarse de las bases, los plazos, la lista de admitidos o la fecha de examen, y la fecha del plan de estudio es solo la que escribe el alumno.
- Decisión: suscripción por oposición y correo, con la frase de consentimiento guardada, para visitantes de la ficha y para alumnos. El alta usa el mismo límite de intentos que el acceso (`authLimiter`) y el mismo envío de Resend que los regalos (`RESEND_API_KEY`, remitente `no-responder@oposaprueba.com`). Sin clave, la suscripción se guarda y no se finge el envío. Cada correo lleva baja firmada (un clic en la página, para que un antivirus no dé de baja a nadie, y `List-Unsubscribe` en un clic para el gestor). El cron diario `/api/cron/call-alerts` solo responde si llega `Authorization: Bearer $CRON_SECRET`.
- Los avisos de plazos y de fecha salen de `calls` publicadas, con día de hoy o futuro (hora de Madrid). Si la fecha cambia, el aviso anterior queda sustituido y no se envía. Bases y lista de admitidos se insertan a mano en `call_alert_events` (`dedupe_key` `manual:…`): el catálogo no tiene esas columnas. Quien se apunta después no recibe avisos ya publicados.
- El plan no cambia la fecha solo. Si hay `calls.exam_date` publicada (oficial, o prevista si el estado es `expected`) o, si no, un día de examen solo en el calendario de la guía, el plan muestra el botón «Anclar». Guardar el formulario con otra fecha deja la del alumno (`target_date_source = manual`).
- Es gratis: no abre temario ni simulacros de pago. Migración `20261221220200` (preview del mismo nombre). RLS: el alumno solo lee las suyas; anon no lee nada; escribir es `service_role`. La exportación de la cuenta incluye estas alertas. Borrar la cuenta las borra si estaban ligadas al usuario.
- La migración `20261221220300` (ADR-104) vuelve a definir `export_my_data()` sin las alertas. `20261221220400` deja la exportación con las alertas de convocatoria y con los simulacros en vivo.

## ADR-106 · Filtros por resultado en la corrección de tests y simulacros (2026-12-22)

- Contexto: al terminar un simulacro o una sesión de práctica, la corrección lista todas las preguntas y obliga a hacer scroll para repasar solo los fallos o las dejadas en blanco.
- Decisión: barra de filtros Todas / Fallos / En blanco / Aciertos en `QuestionReview` y `PracticeReview`. La lógica pura vive en `src/lib/learning/review-filter.ts`. El filtro por defecto es «Todas», para no cambiar el recuento de `data-testid="review-item"` de los E2E. Al filtrar se conserva el número original de cada pregunta. La barra solo aparece si hay al menos dos resultados distintos. Los textos van en el propio módulo (es/ca), sin tocar `messages/*.json`.

## ADR-107 · Psicotécnicos de Guardia Civil y Policía Nacional con página propia (2026-12-22)

- Contexto: «escala básica policía nacional» y las búsquedas de psicotécnicos por cuerpo traen impresiones, pero Guardia Civil y Policía Nacional no tenían página «Psicotécnicos de <oposición>» (sus guías tenían `psychoTypes` vacío).
- Decisión: las dos guías enlazan 7 tipos (series, letras, numérico, analogías, matrices, espacial y atención). `psychoNote` dice que las bases no publican los tipos de pregunta. `PSYCHO_PART`: GC «Aptitudes intelectuales» (80 preguntas en 55 minutos, base 7.6 de BOE-A-2026-9982) y PN «El mismo día». GC lleva título propio con ese formato. Las páginas salen solas en el sitemap, el índice de psicotécnicos, la portada y llms.txt.
- No se añade ninguna cifra que no estuviera ya verificada en la guía.

## ADR-108 · Marcar preguntas para revisar en simulacros (2026-12-22)

- Contexto: en un examen con penalización por fallo, el opositor necesita marcar dudas y repasarlas antes de entregar. El simulacro y el simulacro en vivo no tenían esa marca.
- Decisión: las marcas viven solo en el cliente, en `sessionStorage` por intento (`attemptId` / `entryId`), sin migración. La lógica pura está en `src/lib/learning/exam-flags.ts` (alternar, ciclar a la siguiente marcada, sanear índices y persistir con carga segura en SSR o navegación privada). El botón «Marcar para revisar» y la tecla `M` se integran en `MockExamPlayer` y `LiveMockPlayer`; el navegador muestra un punto ámbar y el aviso de entrega permite saltar a las marcadas. Al entregar se limpian las marcas de ese intento. Los textos van en el propio módulo (es/ca), sin tocar `messages/*.json`. El simulacro en vivo gana también los atajos de teclado que ya tenía el simulacro.

## ADR-109 · Test psicotécnico en PDF con soluciones, sin correo (2026-12-23)

- Contexto: joel pidió ver qué tienen las webs que salen por delante para hacer lo mismo. Las primeras en psicotécnicos (redopositor, mossolabacademy, testpolicia, opositatest) atacan «test psicotécnico PDF con soluciones», pero el PDF se consigue dejando el correo. También tienen muchas preguntas resueltas, FAQ y señales de año.
- Decisión: nueva página `/psicotecnicos/pdf` con 40 ejercicios fijos (semilla fija, 16 tipos; la memoria visual no va porque en papel no funciona). Dificultad creciente y plantilla de soluciones con su explicación al final. El botón «Imprimir o guardar en PDF» usa el diálogo del navegador: sin registro, correo ni archivo en el servidor. Quiz + FAQPage. Está enlazada desde «Ejemplos resueltos» de `/psicotecnicos`, el sitemap y llms.txt.
- Componente `PrintableSheet` (src/components/psycho/printable-sheet.tsx), con `print:hidden` y `break-inside-avoid` para que se imprima bien. No cambia el diseño del resto de la web.

## ADR-110 · Aviso del simulacro en vivo gratis y ranking público por oposición (2026-12-23)

- Contexto: tras crear la primera edición en vivo, joel vio que nadie se enteraría (solo había un recuadro fijo en Simulacros) y pidió un aviso de que es gratis y una pestaña de ranking en cada oposición. También pidió rellenar la clasificación con nombres inventados: no se hace, porque serían participantes falsos presentados como reales (CONTENT_POLICY y práctica comercial engañosa).
- Decisión: aviso destacado en el panel (`/app`) para cada oposición del alumno con una edición abierta o que abre en 7 días y en la que no se ha apuntado («Gratis y con clasificación» si es su primera de esa oposición), y el mismo aviso en la ficha pública, con «Apuntarme gratis» → `/registro?exam=`. En la ficha, sección «Ranking del último simulacro en vivo»: top 10 de la última edición cerrada (alias, nota y puesto), aviso honesto si hay menos de 10 participantes y la nota de corte como línea de «referencia», no como participante.
- BD: migración `20261223190000_live_mock_editions_public` (+ preview): anon lee solo columnas de aviso de `live_mock_editions` (sin `topic_prefix`), y `live_mock_public_top(slug)` (SECURITY DEFINER, cierra la edición antes) devuelve el top sin ids de usuario. El texto del alias avisa de que el top 10 se ve en la web; el alias no puede ser el nombre del perfil (ya lo impedía `live_mock_join`).

## ADR-111 · Cloudflare Web Analytics en producción (2026-12-23)

- Contexto: joel quiere ver las visitas reales en Cloudflare, pero oposaprueba.com está en «solo DNS» (Vercel sirve la web), así que Cloudflare no ve el tráfico HTTP.
- Decisión: sitio de Web Analytics creado en la cuenta de Cloudflare (sin instalación automática) y baliza `static.cloudflareinsights.com/beacon.min.js` en `src/components/cloudflare-analytics.tsx`, cargada solo con `VERCEL_ENV=production` para que las previews no sumen. `spa: true` para contar navegaciones internas. El token es público por diseño.
- Privacidad: sin cookies ni IP; Cloudflare añadido a privacidad y cookies en `legal-docs.tsx`. No hay CSP que bloquee el script.

## ADR-112 · Previsión de ingresos a 30 días en el resumen de /admin (2026-12-23)

- Contexto: joel quiere ver cuánto puede ingresar teniendo en cuenta los suscritos y los que podrían pagar. Los cobros recientes de Premium fueron con el 50 % del primer mes, así que no sirven como base de lo que pagarán al renovar.
- Decisión: función `admin_revenue_forecast()` (SECURITY DEFINER, is_admin) que da los datos de partida y cálculo en `src/lib/admin/forecast.ts`. Tres cifras: **seguro** = Premium de pago sin baja programada que renuevan en 30 días, a precio de lista; **probable** = seguro + packs al ritmo de los últimos 30 días + posibles pagadores (alumnos que practicaron en 30 días sin Premium + regalos que caducan) × tasa histórica (de los que alguna vez practicaron, cuántos han pagado Premium) × precio mensual; **techo** = si pagaran todos los posibles pagadores. El descuento del primer mes se aplica a las altas nuevas solo si la oferta sigue en marcha a mitad del periodo. Sin cuentas de administración.
- Límites: no cuenta bajas sin aviso, impagos ni las cuentas nuevas que lleguen; la tasa histórica es pequeña y cambiará mucho con pocos pagos. Copia idempotente en `supabase/preview/20261223200000-prevision-ingresos.sql`.

## ADR-113 · «Ingresos» cuenta lo cobrado en el primer pago de Premium (2026-12-23)

- Contexto: la tarjeta «Ingresos» del resumen sumaba los Premium nuevos a precio de lista (12,99 €), pero desde el 13/12/2026 el primer mes del mensual se cobra al 50 % (ADR-090): marcaba de más.
- Decisión: columna `subscriptions.first_amount_cents` con lo que cobró Stripe en el Checkout (`amount_total`, con descuentos). `fulfillCheckoutSession` la guarda con `billing_set_first_amount()` (solo service_role, solo si está vacía). Relleno de las existentes con la regla de `firstMonthEligible`: mensual de pago real, creada entre el 13/12/2026 y el 25/12 23:59 Madrid y primera suscripción del alumno = 50 %. `admin_overview` usa `coalesce(first_amount_cents, precio de lista)`.
- Límites: suscripciones anteriores al 13/12 con códigos promocionales (Black Friday por privado) siguen a precio de lista. Copia idempotente en `supabase/preview/20261223210000-ingresos-primer-pago.sql`.

## ADR-114 · Tres microanimaciones inspiradas en React Bits, sin dependencias (2026-12-23)

- **Contexto:** joel preguntó si reactbits.dev mejoraría el diseño. Muchos de sus componentes traen GSAP, Motion u OGL/Three (WebGL), pesan y no respetan «reducir movimiento» de serie.
- **Decisión:** se adaptan solo tres ideas, escritas a mano en `src/components/fx/` sin librerías: foco turquesa que sigue al puntero en las tarjetas de oposiciones (`SpotlightCard`, dentro de `ExamCard`), cifras que suben al verse (`CountUp`: anillo de la portada, nota del simulacro y % del test) y una ráfaga corta de confeti al aprobar un simulacro (`Celebration`, una vez por intento y navegador). joel eligió los tres tras ver un vídeo de borradores.
- **Reglas:** el HTML del servidor trae siempre la cifra final; con «reducir movimiento» nada se anima; nada de animaciones dentro del test, temario o apuntes; sin animaciones de letras en titulares ni fondos WebGL.

## ADR-115 · Revisión de diseño: fecha clave, una acción principal y portada más corta (2026-12-23)

- Contexto: revisión de la portada y la ficha de Bombers con los criterios de impeccable (pbakaus/impeccable, Apache 2.0). Los tres fallos que más frenan el registro: la ficha no enseña la próxima fecha hasta la 7.ª sección, en su primera pantalla compiten cuatro botones iguales y la portada mide unas 22 pantallas en el móvil.
- Decisión: (1) franja «Próxima fecha clave» bajo el título de la ficha: examen futuro más cercano de las convocatorias publicadas (`calls.exam_date`), si no el fin del plazo (`application_end`), si no «aún sin publicar» con enlace a fechas y avisos; solo datos de la BD, nada de previsiones de academias. (2) En la ficha, el test gratis es el único botón principal y «Preparar esta oposición» pasa a secundario; la barra fija del móvil aparece al pasar 600 px (`ShowAfterScroll`). (3) En la portada, 6 oposiciones en tarjeta (primero las disponibles) y el resto en una lista compacta de enlaces, que mantiene todos los enlaces internos de ADR-087; los vídeos de dudas van en una fila deslizable en el móvil.
- Límites: la fecha de Bombers (prevista para el 30/01/2027 según academias) solo aparecerá cuando se rellene `exam_date` de la convocatoria con la fecha oficial publicada con la lista definitiva.

## ADR-116 · Test gratis: la pregunta en la primera pantalla y respuesta inmediata (2026-12-23)

- Contexto: del 24/11 al 23/12, 60 personas empezaron el test gratis y solo 7 lo terminaron. En el móvil, el texto de presentación y la guía rápida dejaban la primera pregunta bajo la primera pantalla; cada pista de la guía volvía a empujar las opciones hacia abajo; al pulsar una respuesta no pasaba nada visible durante 1–2 s mientras se corregía en el servidor; y tras «Siguiente» la pregunta nueva no empezaba arriba.
- Decisión: una línea corta bajo el título y el texto largo (SEO) debajo del test; las pistas de la guía durante el test van debajo de las opciones (la del final sigue arriba); la opción pulsada se marca al momento con un indicador de «Corrigiendo…»; cada pregunta nueva se coloca entera desde arriba. En la portada se quita la píldora de Navidad, que repetía la barra superior.
- Medir: inicios → finales del test gratis en /admin?embudo=7 (antes 7 de 60, 12 %).

## ADR-117 · Test gratis de la oposición con 5 preguntas y «Crear cuenta» destacado al final (2026-12-23)

- Contexto: de 60 personas que empezaban el test gratis de 10 preguntas, 7 llegaban al final, que es donde se invita a crear la cuenta. joel pide reducirlo a 5 y resaltar «Crear cuenta».
- Decisión: `EXAM_SAMPLE_SIZE = 5` para el test gratis de cada oposición (los test gratis por ley siguen con 10). Al terminar, justo bajo la nota, la invitación «¿Quieres seguir? Crea tu cuenta gratis» con el botón a todo el ancho; «Repetir el test» pasa a botón discreto y la pista final de la guía, que repetía la invitación, deja de pintarse. Con 5 preguntas «Terminar y ver mi nota» no aparece (sigue en los de leyes). No se promete guardar la nota anónima (ADR-041).
- Medir: inicios → finales y clics en «Crear cuenta» del test gratis en /admin?embudo=7.

## ADR-118 · La barra de la oferta se desplaza como una cinta (2026-12-24)

- Contexto: joel pide que el texto de la franja superior de la oferta del 50 % se mueva de derecha a izquierda para llamar más la atención.
- Decisión: `PromoMarquee` (src/components/christmas) repite el mensaje en una cinta que avanza sin cortes (CSS `translateX(-50 %)`, 45 s por vuelta en escritorio y 22 s en móvil, ~50–65 px/s). Solo la primera copia es accesible; el resto va con `inert` y `aria-hidden`. Se para al pasar el ratón (solo en dispositivos con ratón), al enfocar un enlace y con un botón de pausa (WCAG 2.2.2). Con «reducir movimiento» la barra queda fija y centrada como antes. Sin librerías. Sirve para próximas promos: basta con envolver el contenido en `PromoMarquee`.

## ADR-119 · Enlaces internos entre las páginas gratis de cada oposición (2026-12-24)

- Contexto: primera pasada con la skill `oposaprueba-seo`. Sin Search Console (el Chrome de joel estaba apagado), se auditaron en local las 114 URL del sitemap: 0 errores de estado, H1 o canonical, pero las páginas de entrevista solo recibían 1 enlace interno (desde /entrevista), las pruebas físicas de Mossos y Bombers 2 y las calculadoras 2. «Pruebas físicas Mossos» tenía ~250 impresiones en posición 60-86.
- Decisión: `examResources(slug)` (src/lib/seo/exam-resources.ts) lista las páginas gratis de una oposición (ficha, psicotécnicos, pruebas físicas, calculadora, entrevista y tests por ley) y `ExamResourceLinks` las enlaza con texto descriptivo («Más gratis sobre <oposición>») al final de psicotécnicos por oposición, pruebas físicas, calculadora y entrevista. La ficha gana una tarjeta «Entrevista personal y test de personalidad» y los tests por ley. El pie enlaza las pruebas físicas de cada oposición que las tiene. Título de razonamiento mecánico acortado a ≤70 con la marca.
- Resultado medido en local: pruebas físicas 2 → 57 enlaces internos, entrevistas 1 → 3-4. Medir posición de «pruebas físicas Mossos» y de las entrevistas en 3-4 semanas.

## ADR-120 · Fin de la promo de Navidad: se borra la web navideña (2026-12-26)

- La promo del 50 % en el primer mes terminó el 25/12/2026 a las 23:59 de Madrid (`FIRST_MONTH_ENDS_AT`, ADR-094). El cobro ya va a precio normal porque `firstMonthEligible` mira la fecha en cada checkout.
- Se borra `src/components/christmas` (franja, cinta, nieve, bloque con cuenta atrás), sus estilos en `globals.css` y el espacio `christmas` de `messages/{es,ca}.json`.
- Se mantiene la lógica genérica de oferta del primer mes en `src/lib/billing/core.ts` (inactiva por fecha) por si se repite otra campaña, y el código del correo de campaña en `/admin/correos`, que ya se bloquea solo.

## ADR-121 · Agentes de la Hacienda Pública (2026-12-26)

- Contexto: joel eligió Agentes de Hacienda como siguiente oposición (26/12/2026). Convocatoria leída en el BOE: Resolución de 3/12/2026 de la Presidencia de la AEAT (BOE-A-2026-26950, 23/12/2026), 1.065 plazas libres (144 de discapacidad) y 500 de promoción interna; acceso libre con test de 80 preguntas (4 opciones, −1/4, 90 min, de 0 a 10, mínimo 5) sobre los 32 temas y 10 supuestos prácticos escritos de las 20 materias específicas (150 min, de 0 a 30, mínimo 15). Sin psicotécnico.
- Decisión:
  - Ficha `agentes-hacienda` (organismo `aeat`, categoría administración) abierta y con la convocatoria en `calls` (fin de solicitudes 25/01/2027: 20 días hábiles desde el 24/12/2026 sin sábados, domingos ni los festivos nacionales 25/12, 1/01 y 6/01; la fecha del examen saldrá con la lista de admitidos). Guía en `exam-guides.ts` solo con datos del BOE y franja de la portada hasta el 25/01.
  - Materias comunes = temas ya publicados de Auxiliar y Administrativo del Estado (27 temas `age-aux-*`/`age-adm-*` enlazados en `106-`). Materias específicas = temas nuevos `aeat-01`…`aeat-20` y `aeat-supuestos-practicos` (preguntas en borrador, fichas y apuntes; `107-`), redactados desde los textos consolidados del BOE (LGT y sus reglamentos de gestión e inspección, recaudación, sanciones y revisión; IRPF y su reglamento; Sociedades; IVA; LOFCA, Ley 22/2009, TRLRHL y la Orden de estructura de la AEAT), el art. 103 de la Ley 31/1990 (texto del Ministerio de Hacienda) y el código aduanero de la Unión (DOUE).
  - Productos (`108-`): pack de materias comunes, 3 temas gratis (los mismos que Administrativo) y Premium 12,99 €/mes o 79,99 €/año publicados ya; pack de materias específicas, simulacro del primer ejercicio y práctica de supuestos en borrador con `topic_prefix`, para que «Aprobar y publicar todo» los publique cuando joel publique las preguntas. El simulacro usa cupos por tema (25 comunes + 55 específicas; el reparto es nuestro porque las bases no lo fijan) y la práctica de supuestos es orientativa (20 preguntas de aplicación en 40 min; el ejercicio real es escrito). El pack de 10 simulacros (9,99 €) queda en borrador hasta que haya simulacro publicado. Sin pack completo ni psicotécnicos.
- Límites: el art. 103 de la Ley 31/1990 no está consolidado en el BOE y el texto del Ministerio puede no recoger reformas recientes; el código aduanero se cita en su versión original de 2013. Lo que dependa de eso va como dudosa para revisión.

## ADR-122 · Fichas con cifras y pestañas (2026-12-26)

- Contexto: joel vio la landing de una academia de la competencia (anuncio en redes) y le gustaron sus recursos de diseño: datos del examen a simple vista, cifras grandes con pestañas, comparativa entre oposiciones parecidas y barra fija con el precio. Aceptó aplicar esos cuatro puntos en la ficha de Auxiliar antes de extenderlo.
- Decisión: datos en `src/lib/seo/exam-highlights.ts` (franja de 3-4 datos con icono, aviso con el texto oficial del plazo, cifras de la pestaña «Plazas» y filas de «Compara»), uno por cada guía de `exam-guides.ts`. `ExamHighlightStrip` va bajo el título y `ExamFigures` tras la acción principal; «Examen» y «Calendario» reutilizan `parts` y `calendar` de la guía. Pestañas propias accesibles en `components/ui/tabs.tsx` (patrón WAI-ARIA, todos los paneles en el HTML con `hidden`). La barra fija móvil muestra el precio mensual del Premium de la oposición si lo hay. joel aprobó extenderlo a todas las fichas «solo con datos oficiales».
- Actualización: los datos salen solo de cada guía (ya verificada) o de sus bases; si no hay dato oficial, el hueco queda vacío (columnas de «Compara» sin ningún dato no se muestran). Cuando cambie una convocatoria se actualizan a la vez la guía y `exam-highlights.ts`; la fecha clave sigue saliendo de `calls` en la BD. Un test unitario exige franja para cada guía y prohíbe fechas de fin de plazo calculadas en los avisos.
- Límites: titulaciones de Administrativo/Agentes (base 3.7.2 del BOE-A-2026-24839) y de Auxilio/Tramitación (Orden PJC/1549/2025) leídas en el BOE. No se pone fecha de fin de solicitudes porque el BOE solo dice «20 días hábiles desde el día siguiente a la publicación»; no se copian textos, muñecos ni cifras de aprobados de la otra academia. Para una oposición nueva hay que añadir su entrada en `exam-highlights.ts`.
- Agentes de Hacienda: se quita el 25/01/2027 (cálculo nuestro) de la guía, de la FAQ y de `calls.application_end` (`supabase/preview/110-agentes-sin-fecha-calculada.sql`); queda solo «20 días hábiles desde el 24/12/2026». La franja de la portada sigue con `until` 2027-01-25 solo como límite interno para dejar de mostrarla.

## ADR-123 · Títulos con «gratis» y «resuelto» en psicotécnicos que ya salen en la página 1 (2026-12-27)

- Datos de Search Console (28 días hasta el 25/12): cuatro páginas de tipo de psicotécnico están en la posición 7-10 con 0 clics. Son series de letras (36 impr., pos. 7,4), sinónimos (es 26 impr., pos. 17; ca 33, pos. 8,9), codificación (27, pos. 10,4) y porcentajes y fracciones (24, pos. 9,9).
- Decisión (modo títulos): cambiar solo el título, con el tema delante y «gratis» y «test resuelto» (cada página tiene ejemplos resueltos y explicación en cada ejercicio). Por ejemplo, «Series de letras gratis: test resuelto para oposiciones». No pasan de 70 caracteres con « · OPOSAPRUEBA». Se mantienen el slug y la descripción. Medir hacia el 20/01/2027 y no tocar estas páginas antes.

## ADR-124 · Psicotécnico de Mossos: aptitudes de las bases y FAQ propias (27/12/2026)

**Contexto:** la página de psicotécnicos de Mossos es la que más impresiones tiene (427 en 28 días) pero está en pos. 56,5. Los primeros resultados dan una tabla de qué se evalúa y FAQ de 4-7 preguntas.

**Decisión:** `src/lib/seo/exam-psycho.ts` añade `PSYCHO_APTITUDES` (aptitudes que nombran las bases → tipos de OPOSAPRUEBA que las entrenan, con enlace a cada guía) y `PSYCHO_EXTRA_FAQ` (penalización, tiempo por pregunta = 35 min / 80, nota mínima), solo con datos de la guía verificada (Resolució ISP/1763/2026). Genérico por slug para ampliarlo a otras oposiciones con dato oficial.

**Consecuencias:** FAQ de 3 a 6 preguntas (FAQPage). El reparto en tipos se presenta como nuestro, no como contenido oficial del examen.

## ADR-125 · Aptitudes y FAQ propias en más psicotécnicos por oposición (27/12/2026)

**Contexto:** ADR-124 lo hizo para Mossos. Otras guías tienen datos oficiales que aún no salían como respuesta directa.

**Decisión:** `PSYCHO_APTITUDES` añade Tropa y Marinería (los siete factores de la Resolución 452/38557/2025). `PSYCHO_EXTRA_FAQ` añade Tropa (sin nota mínima, 70 %; sin calculadora), Guardia Civil (80 preguntas en 55 min ≈ 41 s; nota 0-30, mínimo 12, BOE-A-2026-9982) y Guardia Urbana (0-21, mínimo 10,50). Sin tabla en GC y PN: sus bases no nombran las aptitudes.

**Consecuencias:** solo cifras ya verificadas en `exam-guides.ts`; el tiempo por pregunta es una división.

## ADR-126 · Simulador de sorteo de temas en la calculadora (27/12/2026)

**Contexto:** /calculadora-probabilidad-temas tiene 323 impresiones en 28 días (pos. 61) por búsquedas como «sorteo temas», «simulador sorteo oposiciones» o «probabilidad bolas oposiciones», y la página no tenía simulador.

**Decisión:** el componente de la calculadora añade un simulador en el navegador: saca las bolas al azar sin repetir (temas del 1 al N como estudiados) o repite 1.000 sorteos y compara con la probabilidad exacta. Título «Probabilidad de temas en oposiciones: calculadora y sorteo», H1 con «simulador de sorteo» y 2 FAQ con cifras calculadas (`topicsNeeded`). Sin datos de convocatoria.

**Consecuencias:** nada se guarda ni se envía; las cifras de la FAQ salen del cálculo, no se escriben a mano.

## ADR-127 · La guía de probabilidad cede «probabilidad de temas» a la calculadora (27/12/2026)

**Contexto:** Search Console muestra que /psicotecnicos/probabilidad (pos. 64-99) y /calculadora-probabilidad-temas compiten por «probabilidad temas oposiciones» y «probabilidad bolas oposiciones». La intención es la calculadora.

**Decisión:** campo opcional `related` en `PsychoGuide`, que se pinta bajo la introducción como enlace destacado. La guía de probabilidad lo usa para enviar a la calculadora y al simulador de sorteo (ADR-126).

**Consecuencias:** la calculadora es la página dueña de esa búsqueda; la guía sigue para los problemas de probabilidad de los psicotécnicos.

## ADR-128 · Pruebas físicas de la Guardia Urbana con baremos por edad (27/12/2026)

**Contexto:** Search Console muestra unas 50 impresiones al mes de «pruebas físicas Guardia Urbana» y «preparación física oposiciones Guardia Urbana» (pos. 70-76) sin página propia. Las bases de la convocatoria 29/2025 (base 4.4 y anexo III) puntúan cada ejercicio de 0 a 12, de dos en dos, con baremo por sexo y edad (hasta 30 / desde 31), y la nota es ponderada (30 % press de banca, 30 % agilidad, 40 % course navette), mínimo 2 por ejercicio y 8 de 12.

**Decisión:** generalizar `PhysicalGuide` sin cambiar Mossos ni Bombers: `Scale.max` (10 por defecto), `weights` (media simple por defecto), `olderFrom` + `scaleOlder` por ejercicio. La calculadora pide la edad cuando hay tramos y la página pinta una tabla por sexo y tramo. Textos de nota con `{max}`, `{pass}` y `{min}`. La guía cita el PDF de las bases (leído desde el navegador; el sitio bloquea el acceso automático).

**Consecuencias:** las marcas salen tal cual de las tablas oficiales; si una convocatoria nueva cambia los baremos, hay que actualizar la guía y `verifiedOn`.

## ADR-110 bis · Se retiran de la web los simulacros en vivo (2026-12-27)

- joel eligió no hacer más simulacros en vivo. Se quitan el aviso del panel y de las fichas, el ranking público y el recuadro de Simulacros (componentes `banner`, `promo`, `top` y `lib/live-mock/promo.ts`). Las tablas, funciones y rutas `/app/en-vivo` y `/admin/en-vivo` se quedan sin enlaces, con la edición de Mossos del 23/12 ya cerrada. No hay ninguna programada. No se programan más ediciones salvo que joel lo pida.

## ADR-129 · Fin del plazo de solicitudes de la AGE en la portada (28/12/2026)

**Contexto:** la franja de plazos mostraba las solicitudes de Auxiliar y Administrativo del Estado hasta el 31/12, pero los 20 días hábiles desde el 27/11/2026 acaban el 28/12 (8/12 y 25/12 son festivos nacionales).

**Decisión:** `until` de las dos entradas pasa a 2026-12-28. Hacienda sigue hasta el 25/01/2027.

**Consecuencias:** desde el 29/12 la portada no anuncia un plazo cerrado.

## ADR-130 · Aviso al salir de un simulacro en curso (28/12/2026)

**Contexto:** las respuestas del simulacro se guardan en servidor (`mock_save_answer`) y el intento se puede reanudar mientras el plazo no haya vencido. El cronómetro, en cambio, sigue corriendo: cerrar, recargar o irse a otra página a mitad de examen puede hacer perder tiempo o el intento si no se vuelve antes del plazo. No había manejador `beforeunload`.

**Decisión:** hook `useUnsavedChangesWarning` que registra el aviso estándar del navegador (`preventDefault` + `returnValue = ""`, sin texto propio). Se aplica solo al reproductor del simulacro normal (`MockExamPlayer`) cuando hay al menos una respuesta marcada, el intento no se ha entregado y queda tiempo. Se retira al entregar, al agotarse el plazo o al desmontar. No se toca el test de temas ni el simulacro en vivo.

**Consecuencias:** el alumno ve la confirmación nativa del navegador; los textos de i18n no cambian. Si confirma la salida, puede reanudar desde `/app/simulacros` mientras el plazo siga abierto.

## ADR-131 · Administrativo de la Seguridad Social (2026-12-28)

- Contexto: joel pidió añadir la oposición (28/12/2026). Convocatoria leída en el BOE: Resolución de 16/12/2026 de la Subsecretaría de Inclusión, Seguridad Social y Migraciones (BOE-A-2026-27055, 24/12/2026), Cuerpo Administrativo de la Administración de la Seguridad Social (código 1616), 1.100 plazas libres (88 de discapacidad) y 340 de promoción interna. Acceso libre: ejercicio único de 120 minutos con dos partes eliminatorias, 70 preguntas de 4 opciones sobre los anexos I.A y I.B (de 0 a 50, 25 para pasar a la segunda) y un supuesto práctico de 20 preguntas de 4 opciones sobre el anexo I.B (de 0 a 50, mínimo 25), error −1/4. Sin psicotécnico ni ofimática.
- Decisión:
  - Ficha `administrativo-seguridad-social` (organismo `seguridad-social`, categoría administración) abierta y con la convocatoria en `calls` sin fin de plazo: las bases solo dicen «veinte días hábiles» desde el día siguiente a la publicación (ADR-122). Guía en `exam-guides.ts`, cifras en `exam-highlights.ts` (y fila en la comparativa AGE), contenido del test gratis, ámbito «Estado» en el hub de simulacros, campaña `seguridad-social` y franja de la portada hasta el 26/01/2027 (solo decide cuándo deja de verse; la ficha da el texto oficial).
  - Temario general = 24 temas ya publicados de Auxiliar y Administrativo del Estado (`114-`). Nuevos (`115-`): `segsoc-g11` (fuentes del derecho de la UE) y `segsoc-g12` (Ministerio de Inclusión), los 13 específicos `segsoc-s01`…`segsoc-s13` y `segsoc-supuestos-practicos` (3 casos, 30 preguntas): 330 preguntas en borrador con cita literal, fichas y apuntes de los 16 temas, redactados desde los textos consolidados del BOE (LGSS, RD 1415/2004, RD 84/1996, RD 2064/1995, Ley 19/2021, RD 501/2024, RD 1221/1992, RD 295/2009, CE) y la versión consolidada de 2010 del TUE y el TFUE (DOUE C 83, copia del BOE).
  - Productos (`116-`): temario general, 3 temas gratis (los mismos que Administrativo) y Premium 12,99 €/mes o 79,99 €/año publicados ya; pack del temario específico, 4 simulacros de la primera parte (70 preguntas, 93 min, cupos 30 generales + 40 de Seguridad Social, `bank_slice` 0-3 de 4 para no repetir preguntas) y 1 del supuesto (20 preguntas, 27 min) en borrador con `topic_prefix`, para que «Aprobar y publicar todo» los publique; pack de 10 simulacros (9,99 €) en borrador. Las dos partes se practican por separado con el tiempo proporcional de los 120 minutos.
- Límites: faltan en las fuentes el Estatuto de los Trabajadores, el RD 1300/1995, el RD 625/2014, el RD 696/2018 (gestión financiera), la orden del convenio especial y los reglamentos de jubilación flexible, viudedad/orfandad, IMV y PNC; por eso no hay preguntas de porcentajes de IT, IP, viudedad u orfandad ni de cuantías anuales. Las preguntas que dependen de transitorias (edad de jubilación, MEI, cotización de solidaridad) o de reformas de noviembre de 2026 llevan nota de revisión. Detalle en `docs/research/administrativo-seguridad-social-fuentes.md`.
- Publicación (28/12/2026): joel revisó la PR 167 y pidió «Súbela». `117-` publica como titular las 330 preguntas segsoc-* (también las que llevan nota de revisión), el pack del temario específico, los 5 simulacros (solo si `mock_quotas_ready`) y el pack de 10.

## ADR-132 · Compartir resultados para traer visitas y Cloudflare sin visitas del admin (27/12/2026)

**Contexto:** casi todas las visitas son «directo» y ChatGPT; Instagram y TikTok apenas traen clics. Los opositores se pasan test y dudas por WhatsApp y Telegram, pero la web no tenía forma de compartir. Además, Cloudflare Web Analytics (ADR-111) contaba las visitas del administrador a /admin.

**Decisión:** al acabar el test gratis (por ley y por oposición) y la demo de psicotécnicos aparece «Rétale a alguien que también oposita» con WhatsApp, Telegram, copiar enlace y el menú nativo del móvil. El enlace es la página actual con `utm_source` (whatsapp, telegram o `compartir`), `utm_medium=share` y `utm_campaign` = oposición o `psicotecnicos`, así que /admin/trafico ya lo mide (canal Redes, fuente «compartir» para copiar/menú). La baliza de Cloudflare no se carga en /admin y el navegador que entra en /admin queda marcado (`localStorage oa-no-analytics`) para no contar más. /admin/trafico enlaza al panel de Cloudflare Web Analytics.

**Consecuencias:** sin cookies ni datos personales nuevos. Si alguien navega a /admin sin recargar después de una página pública, esa navegación aún puede contar una vez.

## ADR-133 · Temario completo de Mossos en PDF, producto aparte del Premium (28/12/2026)

**Contexto:** joel quiere vender el temario de Mossos en PDF a 24,99 € como producto aparte del Premium. La competencia vende packs en PDF: Red Opositor 36 € (resumen propio en castellano con glosario, 60 preguntas resueltas, psicotécnicos aparte por 16,95 €) y Adams en libro (cuestionario de 1.500 preguntas 52 €, colección 106 €). La Guia d'estudi oficial es gratis.

**Decisión:**

- Producto `mossos-temari-complet-pdf` (tipo `pdf`, 24,99 € pago único, `included_in_premium = false`). En catalán, como el examen. Lleva, por tema (21: àmbits A–D) y en el orden de la guía: índice del tema, apuntes con la página de la guía de cada idea, «Idees força» y glosario literales, esmenes oficiales, test con todas las preguntas publicadas y soluciones explicadas al final del tema; después los 2 simulacros (réplicas 46/25 y 46/26) con solucionario y una hoja de respuestas. Portada, «Com fer servir», datos del examen (de `exam-guides.ts`) y aviso de no vinculación.
- El PDF no se guarda: `/api/descargas/[slug]` lo genera al descargar (pdfkit, Helvetica estándar, ~310 páginas en 1,5 s) con el contenido PUBLICADO, después de comprobar sesión y `my_product_access`. Así siempre lleva lo último revisado y cada copia lleva el correo de quien la descarga en portada y pie («ús personal»). El repositorio es público: un PDF en el repo o en `public/` se podría bajar gratis.
- `config.pdf_topics` / `pdf_mocks` y no `topic_slugs`: comprar el PDF no abre los test de la web.
- Ficha de la oposición: tarjeta «Temario en PDF» entre el Premium y los packs sueltos (libro 3D nuevo `pdf`, blanco roto con banda roja). Perfil: botón «Descargar PDF» en las compras. Tras pagar, Stripe ya vuelve al perfil.
- Límite: 10 descargas por hora y alumno.

**Consecuencias:** sirve para cualquier oposición creando otro producto `pdf` con su `config` (`kind: study_pdf`). Sin psicotécnicos en el PDF por ahora.

- 29/12/2026 (joel: «comprime todo… formato oposaprueba»): diseño de marca con Inter y Source Serif 4 incrustadas (TTF en `src/lib/store/study-pdf/fonts`, OFL; `outputFileTracingIncludes` las lleva a Vercel), cabecera azul marino con la marca, texto a dos columnas y todas las soluciones juntas al final («Solucionari»). De ~310 a ~190 páginas.
- 29/12/2026 (joel: «metele mas preguntas»): 246 preguntas nuevas de A.1 a C.5 (`content/mossos/*-lot4.json`, 12 por tema y 18 en C.5), con cita literal verificada contra la Guia. Entran en BORRADOR (`supabase/preview/120-`) y, cuando joel las aprueba, salen solas en la web y en el PDF.

## ADR-134 · Series y matrices con suelo de examen oficial (29/12/2026)

**Contexto:** al entrar en `/psicotecnicos/series-numericas` o `/psicotecnicos/matrices` el nivel 1/5 era demasiado básico (serie `+10`, matriz con las tres filas idénticas).

**Decisión:**

- Series: el nivel 1 mezcla aritmética no trivial (sin pasos `±1`, `±2`, `±5`, `±10`) con alternancia sencilla. En 3–5 aparecen `×2 + k` / `×2 − k` y la alternancia `×2, +k`. `fittingRules` y `verifySeries` cubren las reglas nuevas. Distractores de error de cálculo mental. Generador `version: 2`.
- Matrices: el nivel 1 varía dos atributos (fila+columna o cuadrado latino) para que las tres filas se vean distintas. En 3–5, giro progresivo `±90°` en triángulo o flecha, comprobado en `predictions()` y `verifyMatrix()`. Generador `version: 2`.
- Las explicaciones nuevas viven en `src/lib/learning/psycho/rule-copy.ts` (es/ca), sin tocar `messages/*.json`.
- Las sesiones de práctica en curso con `generator_version` 1 se rechazan al corregir (`changed`), como el contrato de versión ya preveía. Los simulacros ya empezados conservan la respuesta guardada.

**Consecuencias:** la demo pública y la práctica regeneran ítems más cercanos al examen. El repaso de fallos regenera desde la semilla, así que un fallo antiguo de series o matrices puede mostrar un ítem distinto.

## ADR-135 · Series de letras y razonamiento numérico con suelo de examen oficial (30/12/2026)

**Contexto:** al entrar en `/psicotecnicos/series-de-letras` o `/psicotecnicos/razonamiento-numerico` el nivel 1/5 era demasiado básico (`A, B, C, D, E, F, ?` o «50 % de 40»).

**Decisión:**

- Letras: el nivel 1 mezcla aritmética de paso `±2..±4` con alternancia sencilla (`+3/−1`, `+4/−2`). El segundo orden de 4–5 varía `step` y `delta` y admite sentido decreciente. En 4–5 entra la vuelta cíclica del alfabeto (módulo 27), comprobada en `verifyLetters` junto con el resto de reglas. Distractores vecinos, incluido el ±1 de olvidar la Ñ. Generador `version: 2`.
- Numérico: el nivel 1 usa porcentajes no triviales, descuentos y reglas de tres menos redondas. En 3–5 entran el doble porcentaje sucesivo y el reparto proporcional, con respuesta entera y trampas típicas. Generador `version: 2`.
- Enunciados y explicaciones nuevos en `src/lib/learning/psycho/rule-copy.ts` (es/ca), sin tocar `messages/*.json`.
- Las sesiones de práctica en curso con `generator_version` 1 se rechazan al corregir (`changed`), igual que en ADR-134.

**Consecuencias:** la demo pública y la práctica regeneran ítems más cercanos al examen. Un fallo antiguo de letras o numérico puede mostrar un ítem distinto al repasarlo.

## ADR-136 · Correo de la fecha oficial de Bombers 81/26 (30/12/2026)

**Contexto:** la 1.ª prueba de Bombers de la Generalitat 81/26 es el 30/01/2027 a las 9:30 h en la UAB. Hay que avisar con un texto aprobado en catalán, sin enviar nada hasta que joel lo pulse.

**Decisión:**

- Plantilla única `src/lib/calls/bombers-81-26-email.ts` (HTML OPOSAPRUEBA + texto). El pie (motivo y baja firmada) lo pone cada canal.
- Las alertas de convocatoria usan esa plantilla solo si `examSlug === "bombers-generalitat"`, `kind === "exam_date"` y `occursOn === "2027-01-30"`. El resto de avisos no cambia. La baja sigue siendo la de `call_alert_subscriptions`.
- Campaña `bombers-81-26-primera-prova` en `/admin/correos`: alumnos activos de Bombers (`user_exam_targets`), gratis y Premium, consentimiento por defecto, sin duplicar a quien ya tiene alerta activa. Envío solo al pulsar el botón. Idempotencia `bombers-81-26-primera-prova/${user.id}`.
- Cifra del correo: **1.360** preguntas publicadas de los 34 temas oficiales (`exam_offer` excluye la réplica). El banco suma además 73 de la réplica 81/25.
- No se tocan `exam-guides.ts` ni `supabase/preview/118-bombers-fecha-primera-prova.sql` (PR #168).

**Consecuencias:** al fusionar la fecha oficial, el cron de alertas mandará el correo mejorado. La campaña a cuentas registradas no sale hasta que un admin la lance en `/admin/correos`.

## ADR-137 · Registro en un toque al acabar el test gratis (30/12/2026)

**Contexto:** del 24 al 30/12, 12 empiezan el test gratis y 7 lo terminan, pero solo 1 pulsa «Crear cuenta». En Auxiliar del Estado lo empiezan 5 y lo termina 1. Con un navegador real el test de Auxiliar funciona; sus primeras preguntas eran artículos sueltos de la Constitución (dificultad alta para un C2). Mucha visita llega desde Instagram y TikTok, donde Google no deja iniciar sesión (403 `disallowed_useragent`).

**Decisión:**

- «Continuar con Google» dentro del cuadro final del test gratis (por oposición y por ley) y del psicotécnico de prueba: un toque, sin pasar por /registro. Va a `/app/onboarding?exam=…` (o `?psico=…`) y cuenta como `sample_signup` / `psycho_signup`. Solo si Google está activado en Supabase.
- `isInAppBrowser()` (`src/lib/auth/in-app-browser.ts`): en navegadores de app (Instagram, TikTok, Facebook, vistas web) no se enseña el botón de Google. En /registro y /entrar se explica cómo abrir el navegador; el correo sigue igual.
- Título del cuadro según la nota: ≥ 8 «¡Buen nivel!…», < 5 «Con la cuenta gratis repasas tus fallos…», resto igual.
- `exam_sample_questions` (migración `20261230000100`, copia en preview): misma muestra del día, ordenada de la más fácil a la más difícil.
- Sin días de Premium gratis (decisión de joel, 13/12/2026).

**Consecuencias:** medir en `/admin?embudo=7` a partir de una semana después de fusionar: clics «Crear cuenta» desde el test (antes 1 de 7) y finales en Auxiliar (antes 1 de 5).

## ADR-138 · 404 de rutas dinámicas servida por `global-not-found` (31/12/2026)

**Contexto:** una URL plana inexistente (`/xyz-no-existe`) devolvía la 404 localizada en el HTML del servidor. Si una página bajo `[locale]` llamaba a `notFound()` (p. ej. `/oposiciones/no-existe`), Next 16 respondía 404 con `<html id="__next_error__">` sin `lang` ni texto visible. Añadir `not-found.tsx` en `(site)` o `dynamicParams = false` no cambia ese HTML: el `notFound()` de una ruta que sí coincide sigue cayendo en el shell de error. `global-not-found` solo cubre URL que no coinciden con ninguna ruta.

**Decisión:** el proxy reescribe esas URL públicas a `/es/__not-found` o `/ca/__not-found` cuando el recurso no existe (parámetro cerrado desconocido, o slug de oposición no publicado). Así se sirve la misma 404 de `global-not-found`, con estado 404 y `noindex`. Si la consulta al catálogo falla, no se reescribe.

**Consecuencias:** las 404 de `/app` y `/admin` siguen el comportamiento anterior de `notFound()`. Cuando Next renderice en servidor el `not-found` de una ruta coincidente, se podrá retirar la reescritura.

## ADR-139 · Oferta Premium cuando se acaba lo gratis (31/12/2026)

**Contexto:** joel quiere que, cuando el alumno termine lo que le damos gratis, le salga la opción de pagar el Premium diciéndole a qué tendrá acceso. Hasta ahora solo veía candados en el plan.

**Decisión:** `lib/store/free-status.ts` calcula, sin migraciones nuevas, lo gratis gastado en una oposición: temas gratis vistos enteros (respuestas ≥ preguntas publicadas, porque el test de tema saca primero las no vistas), simulacro gratis usado (ya no sale con source `trial` en la biblioteca) y muestra de psicotécnicos (85). `PremiumNudge` lo enseña con lo que da el Premium (temas y preguntas, simulacros, psicotécnicos ilimitados, repaso y plan), el precio mensual/anual, la oferta del primer mes si está activa y el botón de compra:

- resultado del test de un tema gratis visto entero;
- resultado del simulacro gratis si ya no puede hacer otro de ese tipo;
- resultado de psicotécnicos al gastar toda la muestra;
- panel (versión corta) cuando no le queda tema gratis por terminar o ha gastado todo lo gratis.
  Con temas de pago abiertos o Premium/pack sin límite no sale nada. Si algo falla, no se muestra (nunca tumba la página).

**Consecuencias:** sin cambios de BD. «Respuestas ≥ publicadas» es una aproximación (los simulacros pueden repetir preguntas). Medir en /admin si suben las compras de Premium.

## ADR-140 · Atención y codificación con suelo de examen oficial (01/01/2027)

**Contexto:** al entrar en `/psicotecnicos/atencion-y-concentracion` el nivel 1/5 usaba el conjunto trivial `A/X/O/T` y solo 3 filas. En `/psicotecnicos/codificacion` solo se pedía decodificar bloques binarios de 4 bits, con tablas cortas.

**Decisión:**

- Atención: el nivel 1 usa símbolos confundibles (`C/G/O/Q` o `E/F/P/B`) y 4 filas, creciendo hasta 6 en el nivel 5. En 2–5 entran parejas de referencias de expediente o matrícula con transposiciones y confusiones `0/O`, `B/8`, `S/5`, `I/1`, `Z/2`. En 4–5 entra el conteo de una pareja de 2 caracteres, índice a índice (se permiten solapes), recalculado igual en `solveAttention`. Generador `version: 2`.
- Codificación: además de decodificar, se pide codificar (`codes_encode`). En 3–5 la tabla pasa a 7–8 equivalencias y la palabra a 5–6 letras. En 2–5 aparece la variante de códigos de 2 cifras parecidos (`47/74`, `49/94`…). Los códigos de una tabla miden todos lo mismo, sin ambigüedad de prefijo. `verifyCodes` cubre todos los modos, exige 4 opciones distintas y una sola respuesta. Generador `version: 2`.
- Enunciados y explicaciones nuevos en `src/lib/learning/psycho/rule-copy.ts` (es/ca), sin tocar `messages/*.json`.
- Las sesiones de práctica en curso con `generator_version` 1 se rechazan al corregir (`changed`), igual que en ADR-134 y ADR-135.

**Consecuencias:** la demo pública y la práctica regeneran ítems más cercanos al examen. Un fallo antiguo de atención o códigos puede mostrar un ítem distinto al repasarlo.
