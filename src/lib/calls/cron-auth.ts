import { timingSafeEqual } from "node:crypto";

/** El cron de Vercel manda `Authorization: Bearer $CRON_SECRET`. Sin secreto, no hay envío. */
export function cronAuthorized(header: string | null, secret: string | undefined) {
  const expected = secret?.trim();
  if (!expected || !header?.startsWith("Bearer ")) return false;
  const given = Buffer.from(header.slice("Bearer ".length));
  const want = Buffer.from(expected);
  return given.length === want.length && timingSafeEqual(given, want);
}
