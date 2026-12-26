-- Agentes de la Hacienda Pública (ADR-122): el BOE-A-2026-26950 solo dice «20 días hábiles desde el
-- día siguiente a la publicación»; el 25/01/2027 era un cálculo nuestro. joel: si no es oficial, no se
-- pone. Se quita el fin de plazo de la convocatoria (la ficha deja de mostrar «Solicitudes hasta…» y no
-- se envía un aviso de cierre con una fecha no oficial). Idempotente.
update public.calls c
   set application_end = null
  from public.exam_bodies b
 where c.exam_body_id = b.id
   and b.slug = 'agentes-hacienda'
   and c.year = 2026
   and c.application_end = '2027-01-25';
