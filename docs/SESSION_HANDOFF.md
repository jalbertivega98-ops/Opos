# SESSION HANDOFF

**Última actualización:** 2027-01-01 · Atención y codificación más realistas

## Estado exacto

### Atención y codificación más realistas (2027-01-01, ADR-140)

- Atención nivel 1: símbolos confundibles (`C/G/O/Q` o `E/F/P/B`) y 4 filas, hasta 6 en nivel 5. Niveles 2–5: parejas de expediente/matrícula con transposiciones y confusiones visuales. Niveles 4–5: conteo de pareja de 2 caracteres índice a índice. Codificación: también se pide codificar; tablas de 7–8 en 3–5; variante de códigos de 2 cifras. Generadores `version: 2`. Textos nuevos en `rule-copy.ts` (es/ca), sin tocar `messages/*.json`.
- Pruebas: `npm run check` (540 unitarias) y `npm run build` en verde. Pendiente: revisión de joel; no fusionar sin su OK.

### Oferta Premium al acabar lo gratis (2026-12-31, MKT-051, ADR-139)

- `PremiumNudge` (components/store/premium-nudge.tsx) en el resultado del test de tema gratis visto entero, del simulacro gratis, de los psicotécnicos al gastar la muestra y, en corto, arriba del panel. Lógica en `lib/store/free-status.ts` (pura, con unitarias) y `free-status-queries.ts`. Textos en `upsell` (es/ca). Sin migraciones.
- Pruebas: `npm run check` (524 unitarias) y E2E `premium-nudge` (tema gratis → resultado → panel → simulacro gratis) en verde.
- Pendiente: revisión de joel; no fusionar sin su OK.

### 404 de rutas dinámicas en el HTML del servidor (2026-12-31, ADR-138)

- Causa: `notFound()` en una ruta que coincide (`/oposiciones/[slug]`, `/test/[law]`, `/psicotecnicos/[tipo]`…) hace que Next 16 sirva `<html id="__next_error__">` sin `lang` ni texto. Un `not-found.tsx` extra en `(site)` no lo corrige. Las URL que no coinciden con ninguna ruta sí renderizan `global-not-found`.
- El proxy reescribe esas URL públicas inexistentes a `/es/__not-found` o `/ca/__not-found`, que no coinciden con ninguna página. Estado 404, `noindex`, misma 404 localizada que `/xyz-no-existe`.
- Pruebas: `npm run check` (515 unitarias), `npm run build` y E2E de las 404 en `public.spec.ts` en verde. El HTML de producción local (`next start`) trae `lang`, el título y los enlaces.
- Pendiente: revisión de joel; no fusionar sin su OK.

## Estado exacto

### Registro en un toque al acabar el test gratis (2026-12-30, MKT-050, ADR-137)

- «Continuar con Google» en el cuadro final del test gratis y del psicotécnico de prueba; en navegadores de Instagram/TikTok no se ofrece Google y /registro explica cómo abrir el navegador; título según la nota; muestra del día de la más fácil a la más difícil (migración `20261230000100` + `supabase/preview/20261230000100-test-gratis-faciles-primero.sql`).
- Pruebas: `npm run check`, `npm run test:db` y E2E `sample-test` en verde. En la suite E2E completa fallan 8 que ya fallan sin este cambio (Hacienda, Tropa, prueba física, psicotécnicos por oposición, ficha «próximamente», pagos, correos, recorrido del alumno).
- Pendiente: «fusiona» de joel y medir en /admin?embudo=7 una semana después.

### Correo de la fecha oficial de Bombers 81/26 (2026-12-30, MKT-049, ADR-136)

- Plantilla en catalán para el 30/01/2027 a las 9.30 h en la UAB. Las alertas de convocatoria la usan solo para Bombers + `exam_date` + `2027-01-30`. Campaña `bombers-81-26-primera-prova` en `/admin/correos` para alumnos de Bombers con consentimiento; excluye a quien ya tiene alerta activa. Envío solo manual. Cifra verificada: **1.360** preguntas de los 34 temas (más 73 de la réplica 81/25). No se tocan los archivos de la PR #168.
- Pruebas: `npm run check` (508 unitarias) y `npm run build` en verde. En `/admin/correos` se ve el resumen, la vista previa en catalán y el envío solo manual. Ningún correo real enviado.
- Pendiente: revisión de joel; no fusionar sin su OK. Encaja con la PR #168 (fecha en guía y `calls.exam_date`).

## Estado exacto

### Series de letras y razonamiento numérico más realistas (2026-12-30, ADR-135)

- Nivel 1 de letras: aritmética `±2..±4` y alternancia sencilla, sin `A, B, C…`. Niveles 4–5: segundo orden variable y vuelta cíclica `Z → A` / `A → Z`. Numérico nivel 1: porcentajes no triviales, descuento y regla de tres. Niveles 3–5: porcentaje sucesivo y reparto proporcional. Generadores `version: 2`. Textos nuevos en `rule-copy.ts` (es/ca), sin tocar `messages/*.json`.
- Pruebas: `npm run check` (502 unitarias) y `npm run build` en verde. Pendiente: revisión de joel; no fusionar sin su OK.

### Series numéricas y matrices más realistas (2026-12-29, ADR-134)

- Nivel 1 de series: aritmética no trivial y alternancia sencilla. Niveles 3–5: `×2 ± k` y `×2, +k`. Matrices nivel 1: filas distintas (latino o fila+columna). Niveles 3–5: giro progresivo ±90°. Generadores `version: 2`. Explicaciones nuevas en `rule-copy.ts` (es/ca), sin tocar `messages/*.json`.
- Pruebas: `npm run check` y `npm run build` en verde. Pendiente: revisión de joel; no fusionar sin su OK.

### Atajos y accesibilidad en PsychoTrainer (2026-12-29)

- `PsychoTrainer` (demo pública y `/app/practica`) usa `useQuestionShortcuts`: 1-4 / A-D responden, Enter y ArrowRight avanzan tras corregir. Enter sobre «Siguiente» (autoFocus) no salta dos ejercicios.
- Cada opción lleva `aria-keyshortcuts` y una letra discreta A-D; el `aria-label` sigue siendo el valor de la opción. Mientras corrige, la opción pulsada muestra el indicador de carga. Al pasar de ejercicio, la tarjeta sube al inicio y el título recibe el foco.
- Textos de «Corrigiendo…» / «Corregint…» en `src/lib/learning/psycho/trainer-copy.ts` (sin tocar `messages/*.json`).
- Pruebas: `npm run check` (472 unitarias) y `npm run build` en verde; E2E `psycho-trainer` (escritorio, matrices, catalán y 390 px) en verde.
- Pendiente: revisión de joel; no fusionar sin su OK.

### Temario completo de Mossos en PDF (2026-12-28, STO-020, ADR-133)

- Producto `mossos-temari-complet-pdf` (24,99 €, fuera del Premium) en la migración 20261228000400 y en preview 119. `/api/descargas/<slug>` genera el PDF (src/lib/store/study-pdf) al descargar, con sesión y `my_product_access`. Muestra en /mnt/project-files/productos-pdf/.
- Pruebas: `npm run check` en verde; unit `study-pdf`; E2E `study-pdf` (403 sin acceso, descarga desde el perfil). En local fallan igual que en main 8 E2E (fichas sin contenido en la BD local) y la prueba de BD de preguntas en blanco (la arregla la PR 81).
- Pendiente: revisión de joel; no fusionar sin su OK. Al fusionar se aplica 119 y aparece en la ficha de Mossos.

### Aviso al salir de un simulacro en curso (2026-12-28, UX-016, ADR-130)

- El progreso del simulacro ya se guarda en servidor y se puede reanudar (`mock_save_answer`, `startMockAction` reanuda, recargar conserva respuestas). El plazo no se pausa.
- `useUnsavedChangesWarning` pide la confirmación nativa del navegador en `MockExamPlayer` si hay ≥1 respuesta, el intento no está entregado y queda tiempo. Sin textos nuevos. No aplica al test de temas ni al simulacro en vivo.
- Pruebas: `npm run check` y `npm run build` en verde; `npm run test:db` 176/176; E2E `mock-exam` en verde; en el navegador, sin respuestas no avisa, con una respuesta sí, y tras entregar no avisa. El registro de generadores (`tests/unit/registry.test.ts`) superaba el tope de 5 s en este entorno y ahora admite 20 s.
- Pendiente: revisión de joel; no fusionar sin su «fusiona».

### Administrativo de la Seguridad Social (2026-12-28, CNT-031-SEGSOC, ADR-131)

- Convocatoria BOE-A-2026-27055 (24/12/2026): 1.100 libres, solicitudes 20 días hábiles desde el día siguiente (sin fecha calculada en BD), ejercicio único de 120 min: 70 preguntas + supuesto de 20, −1/4, cada parte 25 de 50.
- Fuentes y redacción en /mnt/project-files/aprobia/fuentes-oficiales/seguridad-social/ (build.py, leyes/ del BOE, web/ con TUE y TFUE de 2010, dudas en fuente-apunts/DUDAS-*.md). `python3 -I build.py <repo>` regenera content/administrativo-seguridad-social; `bash scripts/content/preview-sql.sh content/administrativo-seguridad-social supabase/preview/115-temario-administrativo-seguridad-social.sql "…"` el SQL.
- Preview 114 (ficha, convocatoria, temario general), 115 (330 preguntas en borrador + fichas y apuntes), 116 (orden de temas y productos). 117- publica las 330 preguntas, el pack, los 5 simulacros y el pack de 10 (joel: «Súbela», 28/12/2026). Si se regenera el temario, las preguntas nuevas entran en borrador y hay que volver a publicarlas.

### Sitemap de las Fases 2 y 3 (2026-12-28)

- `/calendario-convocatorias`, `/comparar`, las 5 `/comparar/[slug]` (`COMPARE_SLUGS`) y `/simulacros` entran en el sitemap en es y ca, con `lastModified` 2026-12-27 y hreflang. El pie enlaza `/simulacros`. `traffic.ts` clasifica esa ruta. Pendiente: revisión de joel; no fusionar sin su «fusiona».

### Simulacros en vivo retirados de la web (2026-12-27)

- joel no quiere más simulacros en vivo: sin aviso, ranking ni recuadro. Rutas y BD se quedan sin enlaces. No programar ediciones.

## Estado exacto

### Compartir resultados (2026-12-27, MKT-048, ADR-132)

- `components/share/share-buttons.tsx` al final del test gratis (`SamplePlayer`) y de la demo de psicotécnicos (`PsychoTrainer`). UTM en `lib/analytics/share.ts`; «compartir» (copiar/menú) se clasifica como Redes en `lib/analytics/traffic.ts`. Medir en /admin/trafico (fuentes whatsapp, telegram, compartir).
- Cloudflare: la baliza no se carga en /admin y marca el navegador (`oa-no-analytics`). Datos en Cloudflare → Analytics → Web analytics (el «Analytics» del dominio sale vacío por estar en solo DNS).
- E2E: 3 pruebas de `public.spec.ts` (líneas 22, 45, 55) fallan también en main con la pila local recién creada; no tienen que ver con esto.

### Ficha con cifras y pestañas (2026-12-26, UX-015, ADR-122)

- `lib/seo/exam-highlights.ts` (las 14 fichas con guía): franja de datos, «La convocatoria en cifras» con pestañas y precio en la barra fija móvil. Solo datos oficiales; al cambiar una convocatoria, actualizar guía y highlights a la vez. Oposición nueva = añadir su entrada (lo exige tests/unit/exam-highlights.test.ts).

### Agentes de la Hacienda Pública (2026-12-26, CNT-030-AEAT, ADR-121)

- Convocatoria BOE-A-2026-26950 (23/12/2026): 1.065 libres, solicitudes hasta el 25/01/2027 (20 días hábiles), 1.er ejercicio test 80 preg./90 min/−1/4, 2.º ejercicio 10 supuestos escritos en 150 min.
- Fuentes y redacción en /mnt/project-files/aprobia/fuentes-oficiales/agentes-hacienda/ (build.py, leyes/ del BOE, web/ con art. 103 Ley 31/1990 y CAU original de 2013, dudas en fuente-apunts/DUDAS-*.md). `python3 -I build.py <repo>` regenera content/agentes-hacienda; `bash scripts/content/preview-sql.sh content/agentes-hacienda supabase/preview/107-temario-agentes-hacienda.sql "…"` el SQL.
- Preview 106 (ficha, convocatoria, temario común), 107 (430 preguntas en borrador + fichas y apuntes), 108 (productos). Preguntas aeat-* pendientes de la revisión de joel; el pack aeat-10-simulacros se publica a mano cuando los simulacros estén publicados.
- Dudas para revisar: art. 85 LIRPF reformado por el RDL 29/2026 (efectos 2027), CAU sin consolidar, art. 103 Ley 31/1990 de 2010, falta la Orden PRE/3581/2007 (departamentos de la AEAT).

### Test gratis de 5 preguntas y «Crear cuenta» destacado (2026-12-23, UX-014, ADR-117)

- `EXAM_SAMPLE_SIZE = 5` en `lib/learning/sample/queries.ts` (leyes siguen con 10); `SignupPitch prominent` al terminar. Medir en /admin?embudo=7.

### Revisión de diseño: fecha clave, acción principal y portada (2026-12-23, UX-012, ADR-115)

- Ficha: `ExamKeyDate` bajo el título (lógica en `lib/catalog/key-date.ts`), test gratis como único botón principal, barra fija móvil solo al bajar (`components/ui/show-after-scroll.tsx`).
- Portada: 6 tarjetas + lista «Más oposiciones»; vídeos de dudas deslizables en el móvil.
- Test gratis (ADR-116): pregunta en la primera pantalla, pistas debajo de las opciones, «Corrigiendo…» al pulsar, cada pregunta desde arriba. Medir inicios → finales en /admin?embudo=7 (antes 7 de 60).
- Pendiente: rellenar `calls.exam_date` de Bombers 81/26 cuando salga la fecha oficial.

### Microanimaciones inspiradas en React Bits (2026-12-23, ADR-114)

- Hecho: `src/components/fx/` (SpotlightCard, CountUp, Celebration) aplicado en tarjetas de oposiciones, anillo de la portada, nota del simulacro (+ confeti al aprobar) y % del resumen del test. Sin dependencias nuevas.
- Pruebas: check en verde; E2E public, practice, question-journey y mock-exam en verde. Si el E2E de registro falla con «/registro», es el límite de intentos local: vaciar `public.rate_limit_buckets`.

### Previsión de ingresos en /admin (2026-12-23, ADM-008, ADR-112)

- Hecho: tarjeta «Previsión próximos 30 días» a lo ancho bajo las 6 cifras del resumen: probable, seguro y techo, con renovaciones a precio completo, bajas programadas, packs y posibles pagadores × tasa histórica. SQL `admin_revenue_forecast()` con copia en preview.
- Pruebas: check en verde, unitarias y DB nuevas en verde, E2E del panel (auth.spec) en verde. `mock-exam.test.ts` (DB) ya fallaba en main.
- Además (ADR-113): «Ingresos» cuenta lo cobrado de verdad en el primer pago de Premium (columna `first_amount_cents`, la guarda el webhook; relleno al 50 % de las altas del 13 al 25/12).
- joel dijo «Sí» a fusionar (23/12 19:46).

### Aviso del simulacro en vivo y ranking por oposición (2026-12-23, ADR-110)

- Hecho: aviso en el panel y en la ficha pública cuando hay edición abierta o en 7 días; top 10 de la última edición cerrada en la ficha. Primera edición real: Mossos, 23/12 19:30 → 24/12 19:30.
- Pendiente: programar ediciones de otras oposiciones en `/admin/en-vivo`; nada de participantes inventados.

### Marcar preguntas para revisar en simulacros (2026-12-22, UX-011, ADR-108)

- Hecho: en `/app/simulacros/[id]` y `/app/en-vivo/[id]` se puede marcar una pregunta para revisarla (botón y tecla `M`). El navegador muestra un punto ámbar, hay salto a la siguiente marcada y el aviso de entrega indica cuántas quedan. Las marcas se guardan en `sessionStorage` por intento y se borran al entregar. Textos es/ca en `src/lib/learning/exam-flags.ts`. El simulacro en vivo tiene también los atajos de teclado. Sin SQL.
- Pruebas: `npm run check` (363 unitarias) y `npm run build` en verde. E2E `mock-exam.spec` en verde. En el navegador: marcar, tecla M, persistencia al recargar, salto a marcadas, aviso al entregar y textos en catalán.
- Pendiente: joel revisa la PR y dice «fusiona».

### Filtros en la corrección de tests y simulacros (2026-12-22, UX-010, ADR-106)

- Hecho: en `/app/simulacros/[id]`, `/app/practica/[id]` y el listado de fallos de `/app/progreso`, la corrección permite filtrar Todas / Fallos / En blanco / Aciertos. La numeración de cada pregunta se mantiene. La barra solo sale si hay al menos dos resultados distintos. Textos es/ca en `src/lib/learning/review-filter.ts`. Sin SQL.
- Pruebas: `npm run check` (341 unitarias) y `npm run build` en verde. E2E `practice.spec` y `question-journey.spec` en verde. En el navegador: filtros en psicotécnicos y en test de tema, numeración original al filtrar, textos en catalán y barra oculta si todas las respuestas quedan en blanco.
- Pendiente: joel revisa la PR y dice «fusiona».

### Activación en producción de ADR-103, 104 y 105 (2026-12-22)

- Hecho: `20261221220200` y `20261221220400` ya aplicadas por la Action de la preview (22/12 05:21). Añadidas las copias idempotentes `supabase/preview/20261221220100-fichas-proximamente.sql` y `20261221220300-simulacros-en-vivo.sql` (esta sin `export_my_data()`, que deja la `220400`), probadas en local sobre base vacía y repetidas.
- Hecho (2026-12-23): `RESEND_API_KEY` y `CRON_SECRET` en Vercel Production; este despliegue ya las lleva.
- Pendiente: joel crea la primera edición en `/admin/en-vivo`.

### Alertas de convocatoria y plan anclado a la fecha (2026-12-21, MKT-037, ADR-105)

- Hecho: alta en la ficha (visitante o alumno) y en el plan, con consentimiento guardado, baja firmada y cron diario. El plan ofrece anclar la fecha solo si hay un examen futuro en `calls` o en la guía; no pisa la fecha escrita. También en las tres fichas «próximamente» de ADR-103, junto al aviso de cuando se puedan practicar.
- Pendiente: joel aplica `supabase db push` (o deja que la preview aplique `supabase/preview/20261221220200-alertas-convocatoria.sql` y `20261221220400-export-alertas-y-en-vivo.sql`) y, para que salgan los correos, pone `RESEND_API_KEY` y `CRON_SECRET` en Vercel. Bases y lista de admitidos se publican insertando una fila `manual:` en `call_alert_events`. La `20261221220400` deja la exportación de la cuenta con estas alertas y con los simulacros en vivo de ADR-104.

### Simulacros en vivo con ránking (2026-12-21, MOC-003, ADR-104)

- Hecho: ediciones con ventana fija y el mismo examen para todos. La nota se calcula al entregar y no se enseña hasta el cierre. Gratis: uno por oposición, con nota, puesto, percentil y corte orientativo. Premium: desglose por temas, revisión de fallos e historial. Pantallas `/app/en-vivo` y `/admin/en-vivo` (textos es/ca en el módulo, sin tocar la navegación).
- Pendiente: joel aplica la migración `20261221220300` en Supabase (`supabase db push`) y programa la primera edición en `/admin/en-vivo`.

### Fichas próximamente con aviso (2026-12-21, ADR-103)

- Auxiliar Administrativo de la Generalitat (C2), Administrativo de la Generalitat (C1) y Gestión Procesal. Fichas en `/oposiciones/auxiliar-administratiu-generalitat`, `/oposiciones/administratiu-generalitat` y `/oposiciones/gestion-procesal` (es y ca). Datos de PRE/212/2026 y PJC/1549/2025. Sin temario ni producto de pago: la ficha y el aviso son gratis.
- Migración `20261221220100_exam_availability_alerts.sql`. Hay que aplicarla (`supabase db push` o `npm run db:migrate` en local) para que el catálogo las liste, el sitemap las recoja y el formulario guarde el correo. Si falta, la ficha sigue y el aviso dice que no puede guardarse.
- Pendiente: joel aplica la migración en Supabase antes de fusionar o en el mismo momento.

### Productos como libros flotantes (2026-12-19, STO-009, ADR-100)

- joel eligió el borrador A (libro de temario 3D). Borradores en la carpeta del proyecto `productos-libros/`.
- Hecho: `ProductBook` en «Qué incluye», Mi perfil y Simulacros. Sin cambios de BD.

### Tropa y Marinería (2026-12-18, CNT-029-TROPA, ADR-096)

- Motivo: joel pidió oposiciones con examen y mucha demanda y eligió Tropa y Marinería.
- Hecho: ficha y guía (BOE-A-2026-436), psicotécnicos `mechanical` y `memory`, simulacro de 105 (formato orientativo, sin nota mínima), pack de 10 y Premium, plan sin temario. SQL en `supabase/preview/102-tropa-marineria.sql`.
- Ampliación (joel: «que merezca la pena pagar premium»): simulacro corto de 35 y 7 simulacros por aptitud de 15 en 7 min, solo Premium (preview 103-, ADR-097). No hay temario oficial: la fase de selección es concurso de méritos + prueba de aptitudes.
- 20 exámenes tipo fijos (preview 104-, ADR-098, `config.fixed_seed` + `config.set`). Premium solo abre 1–4; los 20 en pack de pago único de 35,99 € (preview 105-, ADR-099).
- Publicado al fusionar el PR #112 (la acción preview-db aplica 102- y 103-). Pendiente: actualizar plazas y fechas cuando salga la convocatoria de 2027 (la de 2026 salió el 8/01).

### Promo de Navidad y correo a los alumnos (2026-12-15, MKT-033, ADR-094)

- Hecho: oferta del 50 % del primer mes hasta el 25/12 23:59 (Madrid), franja y bloque navideño en la portada, `/admin/correos` para programar el correo con Resend (16/12 10:00) y baja firmada en `/baja`.
- Pendiente: joel pulsa «Programar envío» en /admin/correos tras desplegar. Después del 25/12, retirar `src/components/christmas`. Antes de otra campaña a todas las cuentas, ofrecer en el registro rechazar las ofertas.

### Límite de intentos compartido (2026-12-13, SEC-002, ADR-091)

- Motivo: en Vercel cada instancia contaba los intentos en memoria, así que el tope de 10 por IP en el acceso no se cumplía.
- Hecho: tabla `rate_limit_buckets` + `consume_rate_limit()` (migración `20261213201000`). La IP se guarda como HMAC. RLS sin políticas y sin permisos para el cliente. Si falta la migración, el límite vuelve a ser el de la instancia y el acceso sigue. Si Postgres falla con la función ya creada: acceso, cuenta y regalos se rechazan; el embudo del test gratis y del psicotécnico se deja pasar.
- Pendiente: joel aplica la migración en Supabase (`supabase db push`) antes de fusionar, o en el mismo momento. Vercel no la aplica solo.
- Pruebas (13/12): `npm run check` en verde (242 unitarias). `npm run test:db`: 159 ok; sigue fallando solo `question-practice` «deja una pregunta en blanco», ya anotado en main. `npm run build` en verde.

### Portada: título, catálogo completo y plazos oficiales (2026-12-12, MKT-029, ADR-087)

- Hecho: H1 con palabras clave, catálogo con todas las oposiciones, franja de plazos de `upcoming-dates.ts`.
- Pendiente: añadir fechas a `UPCOMING` cuando salgan (la franja desaparece al pasar el 31/12 si no hay más).

### Portada: «Gratis y sin registro» (2026-12-12, rama `claude/project-thread-h5od90`, MKT-028, ADR-086)

- Motivo: joel pidió seguir con el SEO y mejorar la portada.
- Hecho: sección con enlaces a todas las páginas gratuitas, generada de los datos existentes.
- Pendiente: pedir indexación de la portada tras publicar.

### Embudo tras la entrada (2026-12-12, rama `claude/project-thread-5gw2s1`, MKT-031, ADR-089)

- Motivo: 30 días a 12/12: test gratis 65 → 14 terminan; 23 cuentas → 16 bienvenida → 10 practican → 0 pagan; el correo de producción perdía `?exam`/`?psico`.
- Hecho: intención guardada en metadatos al registrarse, ayudas en /verifica-tu-correo, terminar antes el test gratis. Sin SQL.
- Pendiente: «fusiona»; medir en 7 días.
- 13/12: joel elige 50 % el primer mes (ADR-090, BIZ-009) en la misma PR; la clave de Stripe necesita permiso de escritura en Cupones.

### Guía en la ficha de cada oposición (2026-12-11, rama `claude/project-thread-aiy644`, UX-009, ADR-084)

- Motivo: joel sube 12 historias (una por oposición) a la destacada «Oposiciones» de IG con sticker de enlace y quiere que lleve a una bienvenida con tutorial, no al test.
- Hecho: `?guia=1` en `/oposiciones/[slug]` abre una guía de hasta 6 pasos para visitantes sin sesión. Imágenes de las historias en project files `TIKTOK_OPOSAPRUEBA/13_destacadas_instagram/fichas/v2/`.
- Pendiente: «fusiona»; joel pone los enlaces `…/oposiciones/<slug>?guia=1` en los stickers.

### SEO tras revisar la competencia (2026-12-11, rama `claude/project-thread-h5od90`, MKT-027, ADR-083)

- Motivo: joel pidió analizar por qué otras webs salen por delante en «psicotécnicos Mossos» y «pruebas físicas Mossos».
- Hecho: título con «80 preguntas en 35 minutos» y ejemplos resueltos por tipo en psicotécnicos por oposición; resumen, fechas y calculadora como WebApplication en `/prueba-fisica`.
- Pendiente: «fusiona»; pedir indexación de las páginas de psicotécnicos por oposición y de las pruebas físicas.

### SEO: psicotécnicos por oposición y calculadora de probabilidad de temas (2026-12-10, rama `claude/project-thread-h5od90`, MKT-026, ADR-082)

- Motivo: joel pidió mejorar el SEO; Search Console muestra que «psicotécnicos Mossos» y «pruebas físicas Mossos» son los grupos con más impresiones y están en las posiciones 50-85.
- Hecho: FAQ y enlaces en `/oposiciones/[slug]/psicotecnicos`, sección por oposición en `/psicotecnicos`, títulos en plural de la prueba física de Mossos, `/calculadora-probabilidad-temas`, llms.txt ampliado.
- Pendiente: «fusiona»; pedir indexación de las páginas tocadas.

### Tarjetas regalo de Premium (2026-12-10, rama `claude/project-thread-cfkaeu`, MKT-025, ADR-081)

- Motivo: plan de diciembre; joel quiere un regalo navideño para opositores. Eligió 1 mes 9,99 € y 3 meses 24,99 €, tarjeta imprimible y correo con código.
- Hecho: migración 20261210000100 + preview 101- (tabla `gift_codes`, canje, reembolso, productos y precios), `/regalo`, `/app/regalos` (tarjeta A5, correo Resend ahora/Nochebuena/Reyes, mailto), `/canjear` → `/app/canjear`, enlace en el pie y en «Mi perfil».
- Pendiente: joel crea una API key en Resend (dominio oposaprueba.com ya verificado) y la pone como `RESEND_API_KEY` en Vercel Production; «fusiona»; revisar las Condiciones (devolución de regalos sin canjear).

### Visitas por campaña de oposición (2026-12-07, rama `claude/project-thread-a4islw`, MKT-024, ADR-080)

- Motivo: plan de visitas por oposición hasta cada examen (doc https://claude.ai/artifact/B1nw5C1tA4mt9XuaFiGuxh); hay que medir qué oposición trae visitas.
- Hecho: `campaign_daily` + `track_campaign()` (migración 20261207000100, preview 100-), `utm_campaign` normalizado a lista cerrada, tablas nuevas en /admin/trafico; `/test/*`, calculadoras y `/como-trabajamos` dejan de contar como «/otros».
- Pendiente: «fusiona» y ejecutar la preview 100- en Supabase; usar enlaces `?utm_source=<canal>&utm_campaign=<oposición>`.

### Del psicotécnico de prueba al registro (2026-12-06, rama `claude/project-thread-5gw2s1`, MKT-023, ADR-079)

- Motivo: semana 30/11–6/12: 83 prueban un psicotécnico y 2 pulsan «Crear cuenta» (2,4 %); el test gratis casi no se usa (el tráfico de ChatGPT entra por /psicotecnicos).
- Hecho: invitación desde el 4.º ejercicio, `SignupPitch variant="psycho"`, `?psico=` de registro a onboarding a `/app/practica?tipo=…&welcome=1` con el tipo elegido. Sin SQL.
- Pendiente: «fusiona»; medir en 7 días en /admin?embudo=7.

### Tests de Ley 40/2015, Word y Excel e índice /test (2026-12-02, rama `claude/project-thread-h5od90`, MKT-022, ADR-078)

- Motivo: joel pidió «subir posiciones»; plan de 30 días de la auditoría (páginas específicas + enlazado interno).
- Hecho: preview 99- (3 packs gratis de 20 preguntas), `/test/ley-40-2015`, `/test/word`, `/test/excel`, índice `/test` con enlace en el pie. PR #90 (Ley 39) ya fusionada.
- Pendiente: «fusiona»; pedir indexación de /test y los tres tests nuevos. Siguientes páginas propuestas: Auxiliar vs Administrativo, guía por libre.

### Test de la Ley 39/2015 (2026-12-02, rama `claude/project-thread-h5od90`, MKT-021, ADR-077)

- Motivo: joel aprobó dejar gratis unas pocas preguntas de la Ley 39/2015 para tener su página de test.
- Hecho: migración 20261202000100 (`pack_sample_questions`), preview 98- (pack gratis de 20 preguntas del tema I.11), `/test/ley-39-2015`. PR #89 (Constitución, calculadora, 110 min) ya fusionada.
- Pendiente: «fusiona»; pedir indexación de /test/ley-39-2015, /test/constitucion-espanola y las calculadoras.

### Test por ley y calculadora de nota (2026-12-02, rama `claude/project-thread-h5od90`, MKT-020, ADR-076)

- Motivo: joel aprobó aplicar la auditoría (PR #88 fusionada) y quiere salir delante de la competencia.
- Hecho: `/test/constitucion-espanola`, `/oposiciones/{auxiliar-administrativo-estado,administrativo-estado}/calcular-nota`, preview 97- (simulacro de Auxiliar a 110 min).
- Pendiente: «fusiona»; decidir si se abren preguntas de la Ley 39/2015 para su test; pedir indexación de las páginas nuevas.

### Auditoría SEO/GEO (2026-12-02, rama `claude/project-thread-h5od90`, MKT-019, ADR-075)

- Motivo: joel pidió auditar y optimizar para Google y asistentes de IA sin tocar diseño ni funciones.
- Hecho: Course/Offer con precios de la BD en las fichas, ItemList en catálogo y psicotécnicos, Organization con sameAs y correo, página `/como-trabajamos` (fuentes, revisión, errores, precios, contacto), llms.txt con planes y precios, títulos de psicotécnicos por oposición ≤70, guías de Auxiliar y Administrativo con la convocatoria 2026 (BOE-A-2026-24839). Sin SQL.
- Pendiente: «fusiona» de joel; validar en Rich Results Test; duración del simulacro de Auxiliar (110 min) en la BD si joel lo aprueba; nuevas páginas propuestas en el informe.

### Ampliación de Mossos y Auxilio Judicial (2026-11-29, rama `claude/project-thread-d6u1l8`, CNT-028-MAJ, ADR-074)

- Motivo: eran las oposiciones con menos contenido (22 h y 36 h para terminarlo todo, frente a 47-62 h). joel: «Mejora los que menos tienen».
- Hecho: Mossos +283 preguntas (17 temas, `content/mossos/*-lot3.json`); Auxilio/Tramitación +340 (17 temas de 20 a 40). Preview 94- (borrador) y 95- (publica por content_hash, sin las 2 dudosas). Probado en una copia local de la preview: 621 publicadas, idempotente.
- Pendiente: «fusiona» de joel; revisar las 2 dudosas en /admin.

### Final del test gratis que convenza (2026-11-28, rama `claude/project-thread-5gw2s1`, MKT-018, ADR-073)

- Motivo: 12 terminaron el test gratis en una semana y 0 pulsaron «Crear cuenta»; en psicotécnicos de prueba, 2 de 29.
- Hecho: `SignupPitch` al acabar el test gratis (y repetido al final del repaso de fallos) y al acabar un psicotécnico de prueba sin sesión. Sin SQL. Capturas en project-files aprobia/final-test-cuenta/.
- Pendiente: «fusiona» de joel; medir clics / terminan en /admin.

### Resumen del panel con comparativa (2026-11-25, rama `claude/project-thread-m4qh52`, UX-008, ADR-072)

- Motivo: joel quiere ver mejor los datos en /admin.
- Hecho: selector 7/30/90 días para todo, 6 cifras clave con comparativa, línea «Hoy», gráficas con media diaria, embudo según el periodo, listas de alumnos que más lo usan y últimos en usarlo. SQL: migración 20261125000100 + preview 93.
- Pendiente: «fusiona» de joel.

### Fichas con más impresiones (2026-11-20, rama `claude/project-thread-h5od90`, MKT-017, ADR-071)

- Motivo: joel quiere subir en Google; esas fichas están entre la posición 50 y 76.
- Hecho: «Otras oposiciones parecidas» en todas las fichas, 8 FAQ nuevas con datos ya verificados, chips de psicotécnicos a la URL canónica.
- Pendiente: «fusiona» de joel; medir en 2-3 semanas.

### Títulos SEO «Oposiciones …» (2026-11-18, rama `claude/project-thread-h5od90`, MKT-016, ADR-069)

- Motivo: la gente busca «oposiciones <cuerpo>»; posición media 41,9 y 12 clics en 28 días.
- Hecho: 20 `seoTitle` (es/ca) reescritos para empezar por «Oposiciones/Oposicions …», ≤70 caracteres.
- Pendiente: «fusiona» de joel; medir CTR y posición en 2-3 semanas.

### Embudo: psicotécnicos de prueba y clics en «Crear cuenta» (2026-11-18, rama `claude/project-thread-5gw2s1`, MKT-015, ADR-070)

- Hecho: pasos `psycho_start`, `sample_signup` y `psycho_signup` en `funnel_daily`; el embudo de /admin tiene 9 pasos y una lista por tipo de psicotécnico. SQL: migración 20261118000200 + preview 92.
- Pendiente: «fusiona» de joel; el 25/11 medir el efecto de la PR #75 (ADR-065) con estos datos.

### Muestra gratis de psicotécnicos (2026-11-18, rama `claude/project-thread-7bh1pt`, BIZ-008, ADR-067)

- Motivo: joel no quiere psicotécnicos ilimitados gratis («es algo por lo que la gente paga»).
- Hecho: sin Premium, 5 ejercicios de cada uno de los 15 tipos (75 en total, una vez); con Premium, ilimitados. Tarjeta de muestra en /app/practica, tipos agotados «solo Premium», candado en el plan, textos de portada y ficha. Sin SQL.
- Pendiente: «fusiona» de joel. Fallos que ya estaban en main: `tests/db/question-practice` (en blanco) y `mock-exam.spec` intermitente.

### Dejar preguntas en blanco (2026-11-18, rama `claude/project-thread-ykn4sm`, UX-007, ADR-066)

- Motivo: opinión de un alumno real (no había forma de dejar una pregunta en blanco en los test).
- Hecho: botón «Dejar en blanco» en test de temas, psicotécnicos y test gratis; en simulacros se desmarca volviendo a pulsar. En blanco cuenta aparte en el resultado, no penaliza y va al repaso de fallos. SQL: migración `20261118000100_blank_answers.sql`.
- Pendiente: «fusiona» de joel.

### Embudo: el punto débil es visita → primer paso (2026-11-17, rama `claude/project-thread-5gw2s1`, MKT-014, ADR-065)

- Datos 30 días: 2.036 visitas, 14 empiezan test gratis, 9 lo terminan, 15 cuentas, 12 bienvenida, 7 practican, 1 paga. Más del 98 % se va sin hacer nada.
- Hecho: test gratis bajo el título (visible a 390×640), guía de visitantes ya no sale sola, /admin/trafico paginado + «Páginas de entrada (todas las visitas)», subpáginas de ficha fuera de «/otros». Sin SQL.
- Pendiente: «fusiona» de joel; medir a la semana; luego contar psicotécnicos sin cuenta en el embudo (SQL).

### «Cómo funciona» más visual + «Ver la guía» (2026-11-16, rama `claude/project-thread-342srd`, UX-006, ADR-062)

- Hecho: pasos que avanzan solos con capturas reales en un móvil, botón «Ver la guía paso a paso» (solo sin sesión), guía que se abre sin bienvenida desde el botón, paso «Cómo funciona» interactivo y flechas ← →. Sin SQL.
- Pendiente: que joel lo vea en la preview y diga «fusiona».

### Páginas públicas en caché (2026-11-15, rama `claude/project-thread-2rp695`, PERF-004, ADR-060)

- La cabecera mira la sesión en el navegador (`useAuth`); portada, catálogo, fichas, test gratis, prueba física y legales son estáticas (ISR 10 min, se renuevan al publicar en /admin). El catálogo filtra en cliente; sus búsquedas llevan `X-Robots-Tag: noindex` desde el proxy.
- Pendiente: que joel diga «fusiona»; después, medir en producción (`x-vercel-cache: HIT`).

### Ficha SEO de prisiones de Cataluña (2026-11-15, rama `claude/project-thread-h5od90`, MKT-012, ADR-059)

- Motivo: «oposiciones prisiones cataluña» ya da impresiones en Google y la ficha no tenía guía (era `noindex`).
- Hecho: guía en `exam-guides.ts` con datos oficiales (JU033, oferta 2026, pruebas, calendario, FAQ, fuentes). Sin SQL.
- Pendiente: «fusiona» de joel; después pedir indexación de `/oposiciones/serveis-penitenciaris-catalunya` en Search Console.

### Menú móvil que se cierra solo (2026-11-15, rama `claude/project-thread-4ym1o3`, UX-005, ADR-058)

- Motivo: el menú de la cabecera en móvil (`<details>`) seguía abierto tras pulsar una opción y no marcaba nada.
- Hecho: `MobileMenu` se cierra al elegir, al pulsar fuera, con Escape y al cambiar de página; marca la página actual (también en escritorio); «Admin» en el menú móvil para administradores. Sin SQL.
- Pendiente: que joel lo pruebe en el móvil con la preview y diga «fusiona».

### Guía para visitantes sin cuenta (2026-11-15, rama `claude/project-thread-51nlsb`, UX-004, ADR-057)

- Motivo: en incógnito no salía nada porque el tutorial (ADR-055) solo vive en `/app`, con sesión.
- Hecho: guía de 6 pasos en la portada para visitantes (primera vez, `localStorage`, botón «¿Primera vez aquí?» y `/?guia=1`), paso del test interactivo, y pistas en el primer test gratis. Núcleo común `SpotlightTour` también para el tutorial del alumno. Sin SQL.
- Pendiente: que joel lo pruebe en incógnito en la preview y diga «fusiona».

### Más registros desde la portada (2026-11-14, rama `claude/project-thread-tjtzpv`, MKT-011, ADR-056)

- Cifras de partida (embudo /admin, 30 días): 1.651 visitas, 1 test gratis empezado, 0 terminados, 11 cuentas (0,7 %).
- Portada con «Haz un test gratis de tu oposición» (desplegable + «Empezar test gratis») como acción principal; enlace a crear cuenta desde la 3.ª pregunta del test gratis; registro solo con correo y contraseña, sin casilla (aviso bajo el botón); nombre opcional en la bienvenida. Sin SQL.
- Pendiente: que joel diga «fusiona»; a la semana, comparar «Empiezan un test gratis» y «Crean cuenta» en el embudo.

### Programa de embajadoras (2026-11-13, rama `claude/project-thread-94yxfe`, MKT-010, ADR-054)

- joel eligió la opción A (solo Premium gratis, sin comisión). Plan y mensajes tipo en el Claude Doc «Programa de embajadoras OPOSAPRUEBA».
- Hecho: enlace `/r/<código>` → registro con el código puesto (sin cookies), campo «Código de invitación», atribución con correo y Google, `/admin/embajadoras` con visitas, registros y altas de pago. Migración `20261113000100`, preview `90-`.
- Pendiente: que joel diga «fusiona»; después, dar de alta a cada embajadora que acepte y regalarle el Premium (90 días). Los mensajes los envía el hilo de Instagram con aprobación de joel.

### Tutorial de bienvenida y vídeos de ayuda (2026-11-13, rama `claude/project-thread-r5htw7`, UX-003, ADR-055)

- Tutorial de 8 pasos en Mi panel solo la primera vez (`profiles.tour_completed_at`, `complete_welcome_tour()`; migración `20261113000200`, preview `91-`). Se repite desde Mi perfil (`/app?tutorial=1`).
- Vídeos en `public/videos/ayuda/`: 6 de dudas en «Cómo funciona» de la portada y 11 por oposición en su ficha (narración ElevenLabs, datos de `exam-guides.ts`; Mossos, Guardia Urbana, policía local y Bombers en catalán, voz «Ona»). Copias 1080 × 1920 para redes en `TIKTOK_OPOSAPRUEBA/02_videos/web-oposiciones/`.
- FUSIONADA (PR #64, 13/11/2026, joel: «súbelos ya»). La Action aplica `91-` en la base de datos; después, comprobar que el tutorial sale a una cuenta nueva.

### Web más rápida (2026-11-13, rama `claude/project-thread-2rp695`, PERF-003, ADR-053)

- Las funciones de Vercel corrían en iad1 (EE. UU.) y Supabase está en Fráncfort: cada consulta cruzaba el Atlántico. `vercel.json` fija `fra1`. `loading.tsx` genérico en las pantallas del menú de `/app` (nunca encima de páginas con `notFound()`, para no perder el 404).
- Medido antes (13/11, desde Barcelona): públicas 0,5-1 s, alumno 0,7-1,8 s. Pendiente: que joel diga «fusiona»; después, comprobar `x-vercel-id` (`::fra1::`) y volver a medir.

### Guía de la prueba física de Mossos (2026-11-12, rama `claude/project-thread-bhp9kd`, MKT-009, ADR-052)

- `/oposiciones/mossos-esquadra/prueba-fisica` (es/ca): ejercicios, normas y baremos del anexo 2 de las bases, calculadora de nota, FAQ y fuentes. Datos en `src/lib/seo/physical-tests.ts`; fuente copiada en `fuentes-oficiales/mossos-prova-fisica-46-26.md`.
- Pendiente: que joel diga «fusiona»; después, pedir indexación en Search Console y difundirla tras los resultados del 17/11.

### Auditoría del 12/11/2026 (rama `claude/project-thread-bhp9kd`, MKT-008, ADR-051)

- Informe en el Claude Doc «Auditoría OPOSAPRUEBA · 12 de noviembre de 2026». Hechos: `mock_pool` rápido (migración `20261112000100`, preview `89-`), que devuelve la oferta y el precio a las fichas sin sesión y acelera la zona del alumno; error de `exam_offer` en logs; ficha de Guardia Civil; filtro del catálogo; títulos y descripciones.
- FUSIONADA (PR #60, 12/11/2026). La Action aplicó `89-` en la base de datos. Después, comprobar en producción que las 12 fichas muestran «Qué incluye» sin sesión.
- Resto del plan (P1/P2 del informe): UTM en redes (joel), llevar tráfico al test gratis, bloque «Próxima convocatoria», guía de la prueba física de Mossos, correos automáticos, «Quiénes somos», datos del titular (joel y gestor), CSP, axe.

### Más alcance en buscadores (2026-11-10, rama `claude/project-thread-h5od90`, MKT-007, ADR-050)

- Pie con enlaces a las 11 fichas y los 15 psicotécnicos, tres ejemplos resueltos (semillas fijas) en cada `/psicotecnicos/<tipo>`, títulos con «gratis» y nombres de oposición correctos en «Oposiciones en las que se trabaja».
- **Modo claro y oscuro (2026-11-17, rama `claude/project-thread-cu409z`, ADR-064):** la web arranca en oscuro para todos; el claro (sol) tiene fondo azul grisáceo y tarjetas blancas. Pendiente: que joel diga «fusiona».
- IndexNow automático: `.github/workflows/indexnow.yml` envía el sitemap tras cada push a main; clave pública por defecto en `/indexnow.txt`.
- Pendiente de joel: «fusiona»; alta en Bing Webmaster (falta su clic en el inicio de sesión de Google). La revisión semanal de Search Console la lleva el hilo «Crecer en Google con contenido».
- **Simulacros de examen de Guardia Civil y Policía Nacional (2026-11-11, rama `claude/project-thread-eh98tl`, CNT-027-GCPN, ADR-049):** 4 réplicas de cuadernillos oficiales de GC (2026 y 2022 ejercicios 1-3, temas `gcexamen-*`) y 2 exámenes tipo de PN con 100 preguntas nuevas (`pnexamen-tipo-*`). Fuente en `fuentes-oficiales/guardia-civil/fuente-preguntas/R26,R22A-C.txt` (mapas en `replicas/`) y `policia-nacional/fuente-preguntas/K01-K02.txt` (mapas en `examenes-tipo/`). Preview `87-` y `88-`, probados en local. Pendiente: que joel diga «fusiona».
- **40 preguntas por tema en Policía local de Cataluña y Auxiliar del Estado (2026-11-11, PR #58 fusionada):** +460 (`plcat-t*`, 23 temas) y +480 (`age-aux-b1/b2-*`), con cita literal comprobada. Las nuevas van al final de cada `fuente-preguntas/<T>.txt` tras `// Ampliación 11/11/2026` en `fuentes-oficiales/{policia-local-cat,auxiliar-estado}/`. Preview `85-` y `85a-` (solo las nuevas) y `85b-` (publica salvo 4 dudosas y llena los packs). Pendiente de joel: las 4 dudosas (Llei 19/2020 arts. 45.1.c y 48.2; Orden PCI/383/2019).

### Mejoras de la oferta (2026-11-11, rama `claude/project-thread-m45lkq`, ADR-048)

- Simulacro de psicotécnicos + pack 6,99 € en GC (formato oficial), PN, Guardia Urbana y Policía local (formato orientativo); plan anual 79,99 €; primer simulacro gratis por oposición; packs de 10 simulacros sin réplicas fijas; nº de temas sin réplicas y aviso de Mossos. Migración `20261111000200`, preview `84-`.
- Pendiente: que joel diga «fusiona». Contenido (réplicas PN/GC, Bombers 2025, más preguntas) en hilos aparte (preview `85-` en adelante).

- **Apuntes de Cultura general y actualidad de Cataluña (2026-11-11, LRN-007-CULT, ADR-046):** 10 fichas `cultcat-*`/`actcat-*` con `lessons` (preview `81-`, vuelve a publicarlas como titular). Fuente: `/mnt/project-files/aprobia/fuentes-oficiales/cultura-cat/fuente-apunts/` (build.py ya genera `lessons`). Pendiente de joel: revisar dudas de fuentes (`DUBTES-*.md`), ampliar C05 con fuentes de literatura y renovar A01 (actualidad) cada trimestre.
- **Apuntes de policía local de Cataluña (2026-11-11, rama `claude/project-thread-drtmpl`, ADR-046):** apuntes de los 23 temas en `content/policia-local-cat/fichas` y preview `78-` (vuelve a publicar las fichas `plcat-*` como titular). Fuente en `fuentes-oficiales/policia-local-cat/fuente-apunts/`. Pendiente: que joel revise las dudas de fuentes de la PR y diga «fusiona».
- **Apuntes de Ayudantes IIPP (2026-11-11, LRN-007-IIPP, ADR-046):** 50 temas con apuntes en castellano (91.392 palabras, cita literal por párrafo) en preview `73-`, que vuelve a publicar las fichas `iipp-*` como titular. Fuente en `/mnt/project-files/aprobia/fuentes-oficiales/ayudantes-iipp/fuente-apunts/`; dudas de fuentes en `INFORME-APUNTES.md`. Pendiente de joel: revisar huecos (bloque D, UE, RD 33/1986, contabilidad C20). Las refs de las preguntas A07 (art. 312 RP81) y C17 (art. 278.3 RP) se corrigieron y publicaron en preview `73b-` (11/11).
- **Apuntes de Bombers de la Generalitat (2026-11-11, ADR-046):** 34 temas en `content/bombers/fichas` (fuente en `fuentes-oficiales/bombers/fuente-apunts/`, `build.py --check` sin errores), previews `74-` y `82-`. Los temas 7-34 se ampliaron con el texto completo de los manuales (en `bombers/web/MANxx.md` y `bombers/manuales-completos/`). Dudas de fuentes en `bombers/DUDAS-APUNTES.md` (fórmulas en imagen, incoherencias internas de los manuales y 3 preguntas a reformular). Del D12/2023 solo hay extractos.
- **Preguntas de Bombers ampliadas (2026-11-11, PR pendiente de joel):** los 34 temas pasan de 20 a 40 preguntas (1.360) y la réplica 81/25 de 20 a 73 (todas las preguntas oficiales que siguen en el temario de 2026 y tienen fuente; 18 sin fuente). Preview `85-` (carga en borrador) y `86-` (publica, ajusta el simulacro réplica y el pack). Fuente en `fuentes-oficiales/bombers/fuente-preguntas/`; dudas en `bombers/DUDAS-PREGUNTAS.md`.
- **Apuntes de Policía Nacional (2026-11-11, LRN-007-PN, ADR-046):** apuntes de los 45 temas con cita literal en cada párrafo (fuente en `fuentes-oficiales/policia-nacional/fuente-apunts/`, formato en su `APUNTS.md`). Preview `79-` (vuelve a publicar las fichas `pn-*` como titular). Dudas de fuentes en `DUDAS-APUNTES.md` de esa carpeta. Pendiente: que joel diga «fusiona».
- **Apuntes de Justicia (2026-11-11, LRN-007-JUS, ADR-046):** apuntes de los 35 temas de Auxilio Judicial y Tramitación Procesal (`jus-*`, `justra-*`) en preview `77-`, que vuelve a publicar sus fichas como titular. Fuente en `fuentes-oficiales/justicia/fuente-apunts/`. Pendiente: que joel revise las dudas de fuentes de la PR y diga «fusiona».
- **Apuntes de Mossos (2026-11-11, LRN-007b, ADR-046):** los 21 temas (A.1–C.5 y D) llevan apuntes con cita literal de la Guia d'estudi, en preview `80-` (vuelve a publicar las fichas `mossos-*` como titular). Fuente en `/mnt/project-files/aprobia/fuentes-oficiales/contenido-mossos/` (`fuente-apunts/`, `build.py`, `APUNTS.md`, `DUDAS-APUNTS.md`). Pendiente: que joel revise las dudas de fuentes.
- **Apuntes de Administrativo del Estado (2026-11-11, ADR-046):** 26 temas `age-adm-*`, fuente en `/mnt/project-files/aprobia/fuentes-oficiales/administrativo-estado/fuente-apunts/` (formato en APUNTES.md; build.py ya genera `lessons`). Preview `71-` (vuelve a publicar las fichas como titular). Dudas de fuentes en `fuente-apunts/DUDAS-*.md`. Los temas comunes `age-aux-*` (incluidos los 3 gratuitos) tienen apuntes en la PR #42 de Auxiliar (preview `72-`).
- **Apuntes de Guardia Civil (2026-11-11, LRN-008, ADR-046):** 42 temas con apuntes (`fuente-apunts/` en la carpeta de fuentes), fichas regeneradas con `build.py` (las preguntas no cambian) y preview `75-`, que las vuelve a publicar como titular. Pendiente: que joel revise las dudas de fuentes (normas desfasadas, fuentes que faltan) y diga «fusiona».
- **Apuntes por tema y tests en tandas de 10 (2026-11-10, LRN-007, ADR-046):** `topic_notes.lessons` + `topic_lessons()` (solo con acceso al tema) y `my_session_topic()`; migración `20261110000200`, preview `69-`. Apuntes de los 25 temas de Prisiones de Cataluña en preview `70-`. Resultado del test de tema con progreso y «Otras 10 preguntas».
- **Apuntes por tema y tests en tandas de 10 (2026-11-10, LRN-007, ADR-046):** `topic_notes.lessons` + `topic_lessons()` (solo con acceso al tema) y `my_session_topic()`; migración `20261110000200`, preview `69-`. Apuntes de los 25 temas de Prisiones de Cataluña en preview `70-`. Apuntes de los 29 temas con ficha de Auxiliar del Estado en preview `72-` (2026-11-11; dudas de fuentes en `fuentes-oficiales/auxiliar-estado/DUDAS-APUNTES.md`). Resultado del test de tema con progreso y «Otras 10 preguntas».
- **Apuntes de Guardia Urbana de Barcelona (2026-11-11, ADR-046):** 39 temas en catalán (`fuente-apunts/T01-T39.txt` en la carpeta de fuentes `guardia-urbana-bcn`), preview `76-`. Probado en local: segunda pasada «sin cambios» y una alumna gratuita solo ve los temas 1-3. Dudas de fuentes para joel en `DUDAS-APUNTS.md`.
- **Test por tema sin repeticiones (2026-11-10, LRN-006, ADR-045):** primero preguntas no respondidas, luego falladas. Migración `20261110000100` y preview `65-`. Prisiones de Cataluña ampliada a 50 preguntas por tema (+730; preview `66-` temario y `67-` publicación, que también las mete en el pack de test); 19 dudosas con N:; `68-` publica 11 verificadas y deja 8 en borrador.

### Embudo de conversión (2026-11-11, rama `claude/project-thread-3xoxnz`, MKT-006, ADR-047)

- `/admin` → «Embudo de conversión» (7 o 30 días): visitas, empiezan/terminan el test gratis (`funnel_daily`, nuevo contador), crean cuenta, bienvenida, practican y pagan con Stripe. Migración `20261111000100`, preview `83-`.
- Pendiente: que joel diga «fusiona». El test gratis empieza a contar al desplegar.

### Conversión tras la auditoría (2026-11-09, rama `claude/project-thread-3xoxnz`, MKT-005, ADR-044)

- Auditoría completa en el Claude Doc «Auditoría OPOSAPRUEBA · noviembre 2026» (plan de 23 mejoras). Hechos los puntos 1–8: registro con la oposición elegida, repaso de fallos del test gratis, tests gratis en la portada, oferta arriba y barra fija en fichas, «Han entrado» con varias fuentes (preview `64-`), redirección de /otros.
- Fusionada (PR #36). Después: UTM en bio y enlaces (el tráfico ya los registra) y el resto del plan (P1: plan anual, correos automáticos, guías 2027).

### Psicotécnicos verbales de Auxiliar del Estado (2026-11-06, rama `claude/project-thread-mep42h`, ADR-043)

- Generadores `spelling`, `synonyms` y `antonyms` con el banco `verbal-bank.ts` comprobado en dle.rae.es (171 palabras, 70 pares de ortografía). Guías públicas nuevas.
- Simulacro de psicotécnicos de la AGE con el reparto real (9 verbales + 9 numéricos + 12 tablas), preview `63-`.
- Nota: en main, `tests/e2e/public.spec.ts` espera el título antiguo de Guardia Urbana (ya tiene contenido); no es de esta rama.

### Lo que no se podía practicar (2026-11-06, rama `claude/project-thread-fls9nq`, CNT-027, ADR-042)

- Cultura general y actualidad (`cultcat-*`, `actcat-01`, carpeta `cultura-cat`), conocimiento de Barcelona (`gub-t39`), bloque D y supuestos de IIPP. Preview `59-` a `62-`. Simulacros de Guardia Urbana y policía local con el examen completo.
- `actcat-01-actualitat` caduca: renovarlo cada trimestre. Pendiente: réplica IIPP 2025 (PDF escaneado) y que joel diga «fusiona».

### Test gratis sin registro (2026-11-07, rama `claude/project-thread-ovjh4r`, MKT-004, ADR-041)

- `/oposiciones/<slug>/test` (es y ca): 10 preguntas del día de los temas gratis, corrección al momento, sin cuenta y sin guardar nada. Enlace desde la ficha y entrada en el sitemap si hay ≥ 5 preguntas.
- Migración `20261107000100_public_sample_test` copiada en la preview `58-`. Revisión semanal de Search Console en `docs/SEO.md` §8.
- Pendiente: que joel lo pruebe en la vista previa y diga «fusiona»; después, pedir indexación de las páginas `/test` en Search Console.

### Entrar con Google (2026-11-06, rama `claude/project-thread-ncd6wh`, USR-012, ADR-040)

- Botón «Continuar con Google» en `/entrar` y `/registro`; solo aparece cuando Google está activado en Supabase. Callback con onboarding para cuentas nuevas; perfil sin contraseña para cuentas solo Google (borrar cuenta exige haber entrado hace ≤ 10 min).
- Migración `20261106000200_google_display_name` copiada en la preview `57-`.
- Pendiente: que joel cree el cliente OAuth y lo active en Supabase (`docs/DEPLOYMENT.md` → «Entrar con Google») y diga «fusiona».

### Cuatro oposiciones nuevas (2026-11-06, rama `claude/project-thread-fls9nq`, CNT-026, ADR-039)

- Guardia Urbana de Barcelona (889 preguntas), policía local de Cataluña (620), Bombers de la Generalitat (700) y Ayudantes IIPP (1.124), con fichas, réplicas de los exámenes publicados y simulacros con el formato real. Preview `51-` a `56-`; dudosas en borrador.
- Guías del examen en `src/lib/seo/exam-guides.ts`; psicotécnicos solo en Guardia Urbana y policía local. Fuentes e informes en `/mnt/project-files/aprobia/fuentes-oficiales/{guardia-urbana-bcn,policia-local-cat,bombers,ayudantes-iipp}/`.
- Pendiente: que joel diga «fusiona».

### Ficha completa del alumno (2026-11-06, rama `claude/project-thread-vkx2cm`, ADM-007, ADR-038)

- `/admin/alumnos/[id]`: accesos activos (Premium y packs) con historial, asignar pack o Premium (regalado sin Stripe, se puede quitar), códigos promocionales de Stripe de un uso ligados al alumno, tiempo dentro (hoy/7/30 días y por día), entradas y salidas (Auth, sin IP) y tests/simulacros hechos.
- Checkout con `allow_promotion_codes`; compras a 0 € con código del 100 % dan acceso.
- Latido de la zona del alumno (`/api/account/presence`, total diario, 12 meses). Privacidad y exportación actualizadas.
- Migración `20261106000100_admin_user_insights` copiada en la preview `50-`. Pendiente: que joel lo pruebe y diga «fusiona».

### Visitas y cuentas (2026-11-05, rama `claude/project-thread-is3q5b`, ADR-037)

- Vercel Web Analytics añadido (sin cookies, solo en Vercel). joel tiene que activarlo en Vercel → Analytics → Enable.
- Panel `/admin`: «Visitas y cuentas» con visitas, registros nuevos y cuentas que han entrado (hoy, 7 y 30 días) vía `admin_audience_metrics()`, y gráficas por día de 30 días (`admin_audience_daily`) que pidió joel. Migración `20261105000400` copiada en la preview `49-`.
- Privacidad y cookies mencionan Vercel Web Analytics. Pendiente: que joel diga «fusiona».

### Plan directo al test del tema y calendario (2026-11-05, rama `claude/project-thread-4mfgki`, USR-011, ADR-036)

- Las tareas del plan llevan a «Ficha» + «Empezar test» del tema (`practice_start_topic`); los temas sin acceso salen con candado hacia la ficha de la oposición.
- Calendario semanal en el panel (`my_study_log`): lo hecho cada día con hora y resultado, tareas pendientes y semanas anteriores.
- Pestaña «Mis productos» eliminada: «Simulacros» (nueva) y suscripción/compras en «Mi perfil». `/app/productos` redirige.
- Migración `20261105000300_topic_practice_calendar` copiada en la preview `48-`. Pendiente: que joel lo pruebe y diga «fusiona».

### Premium por oposición y 3 temas gratis (2026-11-05, rama `claude/project-thread-yutpbx`, BIZ-004, ADR-035)

- Inventario previo (Claude Doc «Material gratis y de pago por oposición»): el alumno gratis no tenía ni una pregunta de test.
- Nuevo modelo: Premium de cada oposición (`<prefijo>-premium`), pack gratis de 3 temas (`<prefijo>-temas-gratis`, `config.topic_slugs`) y packs de 10 intentos (`-10-simulacros`, `-10-psicotecnicos`, `config.attempts`). Migración `20261105000200_exam_premium` copiada en la preview `47-` con los productos y precios.
- Ficha de oposición, «Mis productos», plan, panel, portada y condiciones de venta adaptados.
- Precios confirmados por joel el 05/11/2026 (DEC-007): 12,99 €/mes, 9,99 € y 6,99 €. Se cobran desde la BD.

### Prisiones de Cataluña (2026-11-05, rama `claude/project-thread-xt6teb`, CNT-023, ADR-032)

- Cos tècnic d'especialistes, escala de serveis penitenciaris (C1), convocatoria JU033. Programa y fuentes en `docs/research/prisiones-catalunya-programa.md`; `build.py`, `FORMATO.md` y fuentes en `/mnt/project-files/aprobia/fuentes-oficiales/prisiones-cat/`.
- 595 preguntas en catalán y 25 fichas (`content/prisiones-cat`, temas `pcat-*` y supuestos `pcatsup-*`). Preview `37-` (oposición), `38-` (temario), `39-` (productos) y `40-` (publicación). 4 dudosas con nota quedan en borrador.
- Probado en local con todos los SQL de preview: la oposición queda disponible, 5 productos publicados y los simulacros arrancan con 60 y 25 preguntas.
- El simulacro de 60 reparte 15 de la parte general y 45 de la específica (`quotas`).
- Siguiente: precio del pack y guía SEO.

### Exámenes réplica y material completo (2026-11-05, CNT-025, ADR-034)

- Réplicas pregunta a pregunta y sus simulacros (`*-simulacro-examen-*`, `mossos-simulacre-examen-*`); mapas sin copiar enunciados en `/mnt/project-files/aprobia/fuentes-oficiales/*/replicas/`. Preview `44-` (temario), `45-` (publicación; quita la nota a las dudosas resueltas) y `46-` (simulacros réplica, verbales en Auxiliar, actualidad en Mossos, PN 28-29).
- Pendiente: renovar `mossos-d-actualitat` cada trimestre; réplicas de los supuestos II de Administrativo; dudosas que siguen en borrador (~40 en todo el banco).

### Exámenes reales: practicar con lo que cae (2026-11-05, CNT-024, ADR-033)

- Informes por oposición en `/mnt/project-files/aprobia/examenes-reales/` (exámenes oficiales, reparto por tema, huecos, simulacro recomendado) y resumen en el Claude Doc «Lo que cae en cada oposición».
- Huecos cubiertos con ~1.170 preguntas nuevas (fuentes en `/mnt/project-files/aprobia/fuentes-oficiales/*/`): preview `41-` (temario), `42-` (publicación; 9 dudosas con N: quedan en borrador) y `43-` (simulacros con `quotas`, cortes reales y 3 simulacros nuevos).
- Pendiente de joel: fuente para la actualidad de Mossos (àmbit D), casos prácticos con enunciado común, temas 28-29 de Policía Nacional (sin fuente oficial), psicotécnicos verbales.

- **Psicotécnicos (CNT-022, ADR-031):** solo se ofrecen en las oposiciones cuya convocatoria los incluye (`examHasPsycho`).

### Guardia Civil (2026-11-05, rama `claude/project-thread-fls9nq`, CNT-020, ADR-029)

- Convocatoria BOE-A-2026-9982 (3.240 plazas; 100 preguntas de 4 opciones, mínimo 50 de 100). Temario oficial 2024 en `docs/research/guardia-civil-programa.md`.
- 500 preguntas y 25 fichas (`content/guardia-civil`, temas `gc-*`); fuentes y `build.py` en `/mnt/project-files/aprobia/fuentes-oficiales/guardia-civil/`.
- Preview `31-` (temario), `32-` (productos) y `33-` (publicación). Las 3 dudas de los redactores se verificaron contra el BOE antes de publicar.
- **Ampliación (CNT-021, ADR-030):** todo el temario oficial cubierto, +430 preguntas y 17 fichas (fuentes web en `web/`, reparto en `AMPLIACION.md` de la carpeta de fuentes). Preview `34-` (temario), `35-` (pack de lengua y simulacro de inglés, `gcl-`) y `36-` (publicación).
- Falta: Policía Nacional temas 27-45.

### Nuevas oposiciones: Administrativo del Estado, Justicia y Policía Nacional (2026-11-05, rama `claude/project-thread-fls9nq`, CNT-015 a CNT-017, ADR-028)

- joel pidió «ves buscando temarios de otras opos, para ir preparando, verificando y publicando» y «Revisa y rellenas todas las opos posibles». Programas literales del BOE en `docs/research/*-programa.md` (leídos en el Chrome de joel: boe.es bloquea al contenedor).
- **Contenido** (todo con cita literal comprobada por `build.py --check` en `/mnt/project-files/aprobia/fuentes-oficiales/{administrativo-estado,justicia,policia-nacional}/`):
  - Administrativo del Estado: 340 preguntas y 17 fichas (`age-adm-*`); lo común reutiliza `age-aux-*`.
  - Auxilio Judicial y Tramitación Procesal: 540 preguntas y 27 fichas (`jus-*`, `justra-*`), compartidas con `meta.also_exams`.
  - Policía Nacional: 520 preguntas de 3 opciones y 26 fichas (`pn-*`), temas 1-26.
- **Preview:** `25-`, `26-`, `27-` (temario), `28-` (productos) y `29-` (publicación por petición de joel; las dudosas con N: quedan en borrador). Se aplican al fusionar el PR.
- **Dudosas (05/11):** las 23 se verificaron contra el BOE y se publican con `30-` (petición de joel «Sube todo y verifica las dudosas»).
- **Probado en local:** las cuatro oposiciones quedan disponibles, 14 productos publicados y los simulacros arrancan con su tamaño.
- **Siguiente:** Guardia Civil, Policía temas 27-45 y las normas sin fuente (ver CNT-015 a CNT-018); guías SEO de las nuevas oposiciones.

### Pagos con Stripe en modo de pruebas (2026-11-03, rama `claude/project-thread-tdwb1x`, STO-008)

- joel pidió que Claude lo hiciera todo. Código hecho y probado **sin cuenta de Stripe**. Todo en `docs/PAGOS.md` y ADR-027.
- Migración `20261103000900_billing.sql` (+ `supabase/preview/11-pagos-stripe.sql`), `src/lib/billing/*`, `/api/stripe/webhook`, botones en `/oposiciones/[slug]` y `/app/productos`, portal «Gestionar suscripción».
- Pendiente de joel: crear la cuenta de Stripe (modo de pruebas), poner `STRIPE_SECRET_KEY` y `STRIPE_WEBHOOK_SECRET` en Vercel, guardar el portal de clientes, fijar precios y publicar Premium en `/admin/productos`.
- Cobros reales: NO. Requieren autorización expresa, datos fiscales del titular (DEC-004) y textos legales revisados.

### SEO y GEO (2026-11-04, rama `claude/project-thread-h5od90`, MKT-002, ADR-025)

- joel pidió una auditoría SEO/GEO completa sin cambiar funciones. Guía de mantenimiento en `docs/SEO.md`.
- **Hecho:**
  - `robots.txt`, `sitemap.xml` y `llms.txt`. Canonical, hreflang, Open Graph e imagen social. `noindex` en zonas privadas.
  - Todo depende de `isIndexable()`: con `PREVIEW_PASSWORD` nada es indexable. **Hoy ningún rastreador puede entrar.**
  - Guías por oposición (`src/lib/seo/exam-guides.ts`, solo datos de `docs/research/`) y 12 páginas `/psicotecnicos/[tipo]`.
  - Schema.org (Organization, WebSite, FAQPage, BreadcrumbList, WebPage, Quiz).
  - Analítica de captación sin cookies: migración `20261104000200_traffic_analytics.sql`, preview `22-` y panel `/admin/trafico`.
  - Verificación de Search Console y Bing, e IndexNow, por variables de entorno.
- **Siguiente (requiere a joel):**
  - Quitar la contraseña cuando quiera abrir la web y redesplegar.
  - Dar de alta Search Console (TXT en Cloudflare) y Bing, y enviar el sitemap.
  - Decidir si se bloquean los rastreadores de entrenamiento (GPTBot, ClaudeBot…).
  - Decidir si se publica una muestra gratuita del temario.
  - Revisar el contenido de las guías.

### Marca OPOSAPRUEBA y letra seria (2026-11-04, rama `claude/project-thread-0diwv3`, ADR-023)

- La marca pasa a **OPOSAPRUEBA** en la interfaz, los metadatos, el manifiesto, los correos locales y la documentación. Los titulares usan Source Serif 4.
- Se probó una portada interactiva inspirada en speak.com (selector de psicotécnicos reales y pestañas del producto). joel prefirió el diseño anterior, así que se descartó: está en el commit f86e21e por si se recupera algo.
- Falta cambiar el remitente y las plantillas de correo de Supabase cloud en su panel.

### Segunda oposición: Auxiliar Administrativo del Estado (2026-11-04, rama `claude/project-thread-mep42h`, CNT-012, ADR-020)

- joel pidió la siguiente oposición con más clientes potenciales, hecha igual que Mossos, y **publicarla** cuando estuviera. Elegida por demanda estable y por encaje: 46.798-54.136 convocados al año, examen con 30 psicotécnicas y temario del BOE. Cifras y fuentes en `docs/research/auxiliar-estado-fuentes.md`.
- Convocatoria verificada: BOE-A-2025-26262, Anexo I, 1.700 plazas. Ejercicio único de 90 min: parte 1 = 30 preguntas del Bloque I + 30 psicotécnicas; parte 2 = 50 del Bloque II. Cada error resta 1/3.
- **Contenido:**
  - 290 preguntas en castellano (`content/auxiliar-estado/*.json`), 14 de los 16 temas del Bloque I.
  - 14 fichas con artículos literales (`content/auxiliar-estado/fichas/`).
  - El formato compacto, las leyes del BOE (réplica legalize-es) y `build.py` están en `/mnt/project-files/aprobia/fuentes-oficiales/auxiliar-estado/`. `build.py --check` comprueba todas las citas (0 errores).
  - Regenerar: `python3 -I build.py /home/claude/opos` y después los comandos de las cabeceras de `supabase/preview/12-` y `13-`.
- **Productos** (`14-`): `age-aux-bloque-1-boe-2026` (pack), `age-aux-simulacro-bloque-1-2026` (30 preguntas, −1/3, 25 min), `age-aux-simulacro-psicotecnicos-2026` (psico, `config.item_types`) y `age-aux-pack-completo-2026` (bundle).
- **Publicación** (`15-`, por orden de joel): publica preguntas, fichas y productos `age-aux-*` a nombre de la titular, con auditoría. Las 4 dudosas quedan en borrador. La oposición pasa a «disponible». Probado en local: 286 publicadas, idempotente, simulacro con 30 preguntas de 14 temas.
- **Ampliación (CNT-013, ADR-021, mismo día, «Sigue y sube todo»):**
  - Temas I.6 y I.10 y el Bloque II completo (U01-U12). En total hay 549 preguntas (537 publicadas y 12 dudosas en borrador) y 28 fichas.
  - Ofimática y UE con fuentes web oficiales (`fuentes-web.json`, `web/`).
  - Productos nuevos en `16-`: pack Bloque II y simulacro de la parte 2 (50 preguntas, 40 min), añadidos al pack completo.
  - `17-` publica todo `age-aux-*` como `15-`.
  - Los archivos de contenido se llaman ahora `b1-NN-…` / `b2-NN-…`.
- **Dudosas:** joel pidió publicarlas («Súbelas»). Se aclararon en su explicación (`18-`) y se publicaron (`19-`): ya están publicadas las 549.
- **Calibración con los exámenes reales (CNT-014, ADR-022):**
  - Se leyeron en el Chrome de joel el examen de 2025 (23/05/2026) y el de 2024 del INAP, con sus plantillas, criterios y cortes. Análisis en `docs/research/auxiliar-estado-examenes.md`.
  - 5 generadores nuevos de psicotécnicos con el formato AGE (`percentages`, `equations`, `probability`, `codes`, `tables`) y `item_types` con cantidades por tipo.
  - Simulacro completo por partes (`age-aux-simulacro-completo-2026`, `kind: "sections"`, migración `20261104000100_sectioned_mock.sql`): 110 preguntas en 90 min, con nota por partes y los cortes de 2025 (29 y 21,33).
  - 13 preguntas de seguridad y redes del glosario del INCIBE (562 en total).
  - Preview: `20-` (migración + productos) y `21-` (preguntas nuevas publicadas).
- **Siguiente:**
  - Que joel fije el precio del pack.
  - Banco verbal (sinónimos, antónimos y ortografía, unas 10 de 30 psicotécnicas) comprobado con el DLE en el Chrome de joel.
  - Actualizar los cortes cuando salga una convocatoria nueva.
  - Cotejar con la página original las fuentes web capturadas por fragmentos (ADR-021).

### Fichas de estudio de Mossos (2026-11-03, rama `claude/project-thread-rp6zo4`, CNT-011, ADR-027)

- joel preguntó qué más se podía añadir a Mossos antes de abrir otras oposiciones. Lista priorizada que se le propuso:
  1. Fichas de estudio (hecho).
  2. Guía de la convocatoria (calendario, fases, puntuación, solo con datos verificados).
  3. Prueba física, del 23/11 al 21/12/2026.
  4. Idiomas, que da hasta 3 de 23 puntos.
  5. MOC-002 y más simulacros.
  6. Àmbit D (actualidad), que necesita una fuente oficial.
  7. Médico, entrevista y personalidad, solo con lo que digan las bases.
- Los puntos 3, 4 y 7 requieren leer las bases ISP/1763/2026 en el Chrome de joel, porque la web de la Generalitat bloquea a Claude.
- **Hecho:**
  - 20 fichas (`content/mossos/fichas/*.json`) con índice, «Idees força», glosario y esmenes. Son texto literal de la guía y lo extrae `scripts/content/extract-topic-notes.mjs <guia-2026> content/mossos content/mossos/fichas`. 963/963 fragmentos comprobados con `verify-excerpts.mjs`.
  - Migración `20261103000900_topic_notes.sql`: tabla, guardián de estados, RLS (solo publicadas para el alumnado), `review_topic_notes` (solo owner), `exam_topic_notes`. `review_all_batch` también publica las fichas.
  - Admin en `/admin/revision/fichas`. Alumnado en `/app/temario` y `/app/temario/[slug]` (nueva pestaña «Temario»).
  - Preview: `supabase/preview/11-fichas-mossos.sql` (idempotente; se aplica sola al mergear a `main`). Generar con `node scripts/content/notes-to-sql.mjs content/mossos/fichas/*.json`.
  - Capturas en `/mnt/project-files/aprobia/fichas-estudio/` (`scripts/design/shots-notes.mjs`).
- **Siguiente:** que joel revise y publique las fichas; después, el punto 2 (guía de la convocatoria) y, cuando joel esté en su PC, leer las bases para la prueba física y la de idiomas.

### Rediseño visual: portada y panel del alumno (2026-11-03, rama `claude/project-thread-0diwv3`, UX-001)

- Petición de joel: más personalidad, secciones diferenciadas, elementos visuales útiles, navegación simple; empezar por portada y panel, enseñar capturas antes/después **antes de extenderlo** y antes de sustituir la web.
- **No se ha mergeado a `main`** (Vercel publica `main` en la preview). `vercel.json` desactiva los despliegues automáticos de ramas `claude/**`. El workflow de BD solo corre en `main` y el rediseño no toca BD.
- Sistema y decisiones en `docs/DESIGN_SYSTEM.md` (sección «Identidad visual») y ADR-018.
- Capturas: `node scripts/design/setup-demo.mjs <estado>` (publica en LOCAL el temario de `supabase/preview` y crea alumnas de demo) y `node scripts/design/shots.mjs <estado> <salida> [--dark]`. Ojo: `setup-demo` deja Mossos «disponible» en local y rompe `public.spec.ts`; hacer `npm run db:reset` antes de los E2E.
- Siguiente: según el visto bueno de joel, UX-002 (resto de pantallas).

### Temario completo de Mossos y aprobación por lotes (2026-11-03)

- **402 preguntas en catalán** que cubren los 20 temas de la Guia d'estudi 2026 (A.1–A.7, B.1–B.8, C.1–C.5): 20 por tema, salvo B.1 (30) y C.5 (12, porque el tema ocupa dos páginas). Están en `content/mossos/<tema>.json`, todas en **borrador**. Siguen el estilo del examen («Segons la Guia d'estudi…», 4 opciones). La correcta está repartida al 25 % por posición. Cada pregunta cita literalmente la guía y la cita se comprueba con `node scripts/content/verify-excerpts.mjs <lote> <guia.txt>` (402/402).
- **Fuente de redacción:** formato compacto `q/<T>.txt` y `build.py`, en `/mnt/project-files/aprobia/fuentes-oficiales/fuente-preguntas/`. El texto de la guía, separado por temas, está en `…/fuentes-oficiales/guia-2026/`.
- **Criterios aplicados:**
  - No se pregunta por datos que contradicen las esmenes de setembre 2026: comarques, presidents, eurodiputats.
  - Tampoco por datos que la guía tiene desfasados, como el nombre de reformas de la CE o el detalle de elección del CGPJ.
  - Se evitan preguntas casi iguales a las del Model 01.
  - Las que tienen nota de revisión son las dudosas.
- **CNT-010 (aprobación por lotes):** en `/admin/revision/fuentes?tema=<slug>` aparece el panel «Aprobar por lotes». Funciona así:
  - Solo la titular puede usarlo y tiene que confirmar con una casilla.
  - «Aprobar lote» pasa a aprobadas las preguntas del tema.
  - «Publicar las aprobadas» las publica.
  - Las dudosas quedan fuera salvo que se marquen.
  - La RPC es `review_topic_batch` (migración `20261103000200_batch_review.sql`). Cada pregunta pasa por el guardián de estados y deja auditoría.
- **Packs por àmbit** (`supabase/preview/6-packs-mossos-ca.sql`): `mossos-ambit-{a,b,c}-guia-2026`, en borrador. Al publicar un lote, sus preguntas entran solas en el pack (`config.topic_prefix` y trigger `questions_autopack`). Para que el alumnado los vea, el pack se publica desde `/admin/productos` y se da acceso (Premium o concesión manual).
- **Preview:** ejecutar en el SQL Editor, en orden, `4-aprobacion-por-lotes.sql`, `5a`, `5b` y `5c-temario-…`, `6-packs-mossos-ca.sql` y `7-simulacros.sql` (con `3-b1-guia-ca.sql` ya ejecutado). Todo está probado en local y es idempotente.
- **Simulacro (MOC-001, hecho):** migración `20261103000300_mock_exams.sql` (`mock_attempts`, `mock_attempt_items`, `mock_start`/`mock_save_answer`/`mock_submit`, solo service_role). Formato en `products.config` del `mock_exam`; selección: una pregunta publicada por tema y el resto al azar; plazo controlado por la BD (+15 s de margen); nota = max(0, aciertos − fallos·¼)·10/válidas. Pantalla `/app/simulacros/[id]` (cronómetro, navegador, dejar en blanco, entrega con confirmación, corrección) y botón en `/app/productos`. Preview: `7-simulacros.sql` crea `mossos-simulacre-coneixements-2026` en borrador. Contenido E2E: `content/test/simulacro-prueba.json`.
- **Publicar todo de un clic** (petición de joel): `review_all_batch` (migración `20261103000400`) y panel en `/admin/revision/fuentes` sin tema elegido. Aprueba y publica todas las preguntas reales pendientes (opción de incluir dudosas, marcada por defecto) y publica los packs y simulacros en borrador que ya tienen contenido. Los packs respetan `config.locale`. Preview: `8-publicar-todo.sql`.
- **Pack completo (2026-11-03):** migraciones `0500` (simulacro de psicotécnicos: `mock_start_generated`, clave en `mock_attempt_keys` sin permisos para el alumno), `0600` (plan: `user_exam_targets.target_date`, `my_topic_progress`) y `0700` (`my_library` incluye lo que da un bundle; `exam_offer` pública solo con agregados). Producto `mossos-pack-complet-2026` (bundle con 3 packs + 2 simulacros) y `mossos-simulacre-aptituds-2026`, en borrador con `config.publish_with_content`. Ficha `/oposiciones/mossos-esquadra` con «Qué incluye». Precio del pack: sin fijar (lo pone joel en /admin/productos); si no hay, se muestra el de Premium o «por confirmar». Preview: `9-pack-completo.sql`.
- **Siguiente:** MOC-002 (evolución de notas y repetir errores del simulacro) y simulacro de psicotécnicos (80 ítems, 35 min, sin penalización, mínimo 5).

### Fuentes oficiales y lote B.1 al estilo del examen (2026-11-03)

- **SRC-001 verificado:** bases ISP/1763/2026, calendario, Guia d'estudi juny 2026, esmenes, Model 01 y plantillas leídos en el Chrome de joel (a petición suya). Formato oficial: 30 preguntas, 4 opciones, −1/4, 35 min, mínimo 4. Todo en `docs/research/mossos-46-26-fuentes.md`, que incluye el análisis de estilo del examen.
- **Nuevo lote** `content/mossos/b1-estatut-ca.json`: 30 preguntas en catalán con el formato «Segons la Guia d'estudi…». Cada una lleva un extracto literal de la guía (págs. 97-106), comprobado automáticamente contra el PDF, y está en borrador. Una está marcada DUBTOSA.
- El lote anterior (castellano, BOE) queda sustituido.
- Preview: `supabase/preview/3-b1-guia-ca.sql`.
- **Cómo leer la guía:** abrir el PDF en el Chrome de joel, extraer el texto con pdf.js, volcar las páginas del tema en un `<article>` y leerlas con `get_page_text`.

### Sesión 3 (2026-11-03): primer módulo Mossos revisable

- **Fuentes** (`docs/research/mossos-46-26-fuentes.md`): convocatoria 46/26 y temario documentados con enlaces y fechas. **Ninguna página oficial de la Generalitat/DOGC se pudo abrir** (bloqueo robots.txt para el acceso automatizado; no se eludió): todos los datos de la convocatoria están marcados «sin verificar» (4 webs de terceros coinciden). Fuente oficial leída: Estatut (LO 6/2006) consolidado en el BOE, arts. 1–11, 29, 55–57, 61, 62, 64, 67, 68, 70, 71.
- **30 preguntas originales del tema B.1** (`content/mossos/b1-estatut.json`), 4 opciones, explicación, artículo concreto y extracto literal. Cargadas como **borrador** (`scripts/content/load-questions.mjs`, idempotente; se niega a publicar contenido real). 3 marcadas «extracto parcial». En castellano (versión catalana pendiente).
- **Revisión con fuente:** `/admin/revision/fuentes` (pregunta + extracto + nota + botones del flujo; aprobar/publicar solo la titular).
- **Práctica con preguntas del banco (LRN-003, STO-006 parcial):** migración `20261103000100_question_practice.sql` (`source_ref`, `source_excerpt`, `review_note`, `is_test`; `practice_start_product`, `practice_answer_question`, `practice_start_question_review`; corrección en SQL; `has_product_access`). «Mis productos» → Practicar; resultados con explicación y referencia; repaso de preguntas falladas separado del de psicotécnicos.
- **Contenido de prueba separado:** `content/test/pack-prueba.json` (`is_test`, producto «[PRUEBA] Pack de demostración»). Un producto de prueba no admite preguntas reales y viceversa (trigger).
- **Capturas:** `node scripts/screenshots.mjs <carpeta>` (pila + servidor en :3000).

### Preview privada (2026-11-03, autorizada por joel)

- https://opos-indol.vercel.app (Vercel, despliega `main` de Opos) + Supabase cloud `aprobia-preview` (UE, plan Free). Protegida con `PREVIEW_PASSWORD` y `noindex`. Cuentas de prueba `admin@aprobia.test` (titular) y `alumna@aprobia.test`. joel probó el recorrido completo: OK. Pasos en `docs/PREVIEW.md`.
- Cada push a `main` redepliega la preview. Los cambios de BD hay que aplicarlos a mano en el SQL Editor de Supabase (la red de Claude no llega a supabase.co ni a vercel.app).

### Sesión 2

- **Hitos 0 y 1** completados. **Hito 2** casi completo (faltan USR-004/005/010, ADM-004).
- **P1 hecho (LRN-001, LRN-005):** la práctica de psicotécnicos de alumnos registrados se guarda (sesiones, respuestas, acierto, tiempo medido en BD, tipo, dificultad). `/app/practica` (nueva práctica y repaso de fallos), `/app/practica/[id]` (continúa donde se dejó; resumen con detalle y explicaciones), `/app/progreso` (KPIs, actividad diaria, por tipo y dificultad, fallos pendientes). El panel principal y el admin muestran datos reales. Cada alumno solo ve lo suyo (RLS + E2E). La demo `/psicotecnicos` sigue anónima, no guarda nada e invita a registrarse.
- **P2 hecho:** 7 tipos de psicotécnicos verificables (series, letras con Ñ, numérico, analogías es/ca, matrices, espacial, atención). Tests de manipulación de soluciones, duplicados, reparto de posiciones y textos es/ca.
- **P3 hecho (arquitectura + base):** tienda sin pagos reales: productos, precios, contenido desde el banco, pedidos, suscripciones, concesiones de acceso, «Mis productos», gestión de productos y compras en admin, concesión manual auditada. Premium 14,99 €/mes en borrador.
- **P4 hecho:** editor de preguntas, cola de revisión (aprobar/rechazar/publicar/archivar solo la titular), importación CSV/JSON validada (todo como borrador), duplicados detectados.
- **Repositorio:** `https://github.com/jalbertivega98-ops/Opos` (rama `main`). Copia también en `/mnt/project-files/aprobia/` y en el PC de joel (`C:\Users\34644\Desktop\Claude\OPOS`).

## Cómo reanudar

```bash
git clone https://github.com/jalbertivega98-ops/Opos.git academia && cd academia
npm ci && npm run stack:setup
npm run stack:start -- --seed
node scripts/stack/keys.mjs   # crear .env.local según .env.example (+ AUTH_RATE_LIMIT_MAX=1000 para E2E)
npm run dev
npm run admin:grant -- tu@email.test owner
```

Contenedor cloud: E2E con `PW_CHROMIUM_PATH=/opt/pw-browsers/chromium npx playwright test`. Si un servicio de la pila queda colgado: `pkill -x postgrest` / `pkill -x auth`, borrar su `.local-stack/*.pid` y `npm run stack:start`. **No usar `pkill -f`** (mata la propia shell).

## Pruebas (último run, 2026-12-28)

typecheck ✅ · lint ✅ · unitarias 438/438 ✅ · BD 176/176 ✅ · build ✅ · E2E mock-exam ✅ · aviso beforeunload verificado en el navegador. La batería E2E completa en este entorno: 85 passed, 25 failed (sobre todo timeouts de 5 s ajenos a este cambio; `mock-exam` pasó en esa tanda).

## Bloqueos (TASKS.md › Bloqueos)

- DEC-003: Supabase cloud, Stripe test, despliegue, SMTP y dominio requieren autorización específica (preparado en DEPLOYMENT.md).
- DEC-004: datos legales del titular pendientes (no inventar).
- DEC-005: "Aprobia" provisional.

## Cómo cargar contenido

```bash
node scripts/content/load-questions.mjs content/mossos/b1-estatut-ca.json         # reales → borrador
npm run admin:grant -- titular@x.test owner
node scripts/content/load-questions.mjs content/test/pack-prueba.json --test --publish-as titular@x.test  # prueba
```

## Siguiente fase

1. **joel:** revisar el lote B.1 en catalán en `/admin/revision/fuentes` (CNT-010: aprobación por lotes).
2. Generar el resto de temas (A.1–C.5) desde la Guia d'estudi con el mismo método; producto real «Mossos · B.1 Estatut».
3. **STO-006 / MOC-001** simulacros (`mode = mock`, 30 preguntas/35 min/−1/4/mínimo 4, verificado).
4. **STO-005** PDF de un pack desde el banco; **STO-007** tienda pública.
5. **STO-008** Stripe test (con autorización).
6. Mejoras: pausa en el entrenador (PSY-005), cambio de rol en UI (ADM-004), SM-2 para preguntas (LRN-004).

## Notas técnicas

- Next 16: middleware = `src/proxy.ts`; leer `node_modules/next/dist/docs` antes de usar APIs nuevas.
- next-intl no admite puntos en claves de mensajes.
- jsonb reordena claves: comparar presentaciones con `canonical()` (types.ts).
- En tests de BD, un error dentro de la transacción la aborta: usar `savepoint` (helper `fails`).
- Archivos "use server" solo exportan funciones async (esquemas en archivos aparte); `hash.ts` usa `node:crypto` y es server-only.
