import "server-only";
import { createHmac } from "node:crypto";

/**
 * Límite de intentos compartido entre instancias (ADR-091, SEC-002).
 *
 * La ventana vive en Postgres (`consume_rate_limit`). La clave se guarda como
 * HMAC-SHA256: el pepper es SUPABASE_SERVICE_ROLE_KEY, así que la tabla no
 * tiene la IP ni el id de usuario. Si la función aún no existe, se usa un
 * mapa en memoria de esta instancia (el comportamiento anterior) para no
 * cerrar el acceso antes de aplicar la migración.
 */
export interface RateLimitResult {
  ok: boolean;
  remaining: number;
  retryAfterSeconds: number;
}

export type RateLimitOnError = "open" | "closed";

export interface RateLimiterOptions {
  limit: number;
  windowMs: number;
  /**
   * Qué hacer si Postgres responde con un error que no sea «la función no existe».
   * closed rechaza el intento. open lo deja pasar. Por defecto, closed.
   */
  onError?: RateLimitOnError;
  /** Reloj del respaldo en memoria. El almacén compartido usa el de Postgres. */
  now?: () => number;
  /** Sustituye la llamada a Postgres. Lo usan las pruebas unitarias. */
  consume?: (bucket: string, limit: number, windowMs: number) => Promise<unknown>;
}

/** Error del almacén compartido. `missing` = la migración todavía no está aplicada. */
export class RateLimitStoreError extends Error {
  readonly missing: boolean;

  constructor(message: string, missing: boolean) {
    super(message);
    this.name = "RateLimitStoreError";
    this.missing = missing;
  }
}

function pepper(): string {
  const secret = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (secret) return secret;
  return "oposaprueba-rate-limit-dev";
}

/** Resume la clave (acción + IP, o usuario). El resultado no contiene el texto original. */
export function hashRateLimitKey(key: string, secret = pepper()): string {
  return createHmac("sha256", secret).update(key).digest("hex");
}

function memoryLimiter(opts: { limit: number; windowMs: number; now?: () => number }) {
  const hits = new Map<string, number[]>();
  const now = opts.now ?? Date.now;

  return function check(key: string): RateLimitResult {
    const t = now();
    const windowStart = t - opts.windowMs;
    const recent = (hits.get(key) ?? []).filter((ts) => ts > windowStart);
    if (recent.length >= opts.limit) {
      hits.set(key, recent);
      const retryAfterSeconds = Math.ceil((recent[0] + opts.windowMs - t) / 1000);
      return { ok: false, remaining: 0, retryAfterSeconds };
    }
    recent.push(t);
    hits.set(key, recent);
    if (hits.size > 10_000) {
      for (const [k, v] of hits) if (v.every((ts) => ts <= windowStart)) hits.delete(k);
    }
    return { ok: true, remaining: opts.limit - recent.length, retryAfterSeconds: 0 };
  };
}

function parsePayload(data: unknown): RateLimitResult {
  const row = Array.isArray(data) ? data[0] : data;
  if (!row || typeof row !== "object") throw new RateLimitStoreError("respuesta vacía", false);
  const rec = row as Record<string, unknown>;
  const ok = rec.ok;
  const remaining = rec.remaining;
  const retry = rec.retry_after_seconds;
  if (
    typeof ok !== "boolean" ||
    typeof remaining !== "number" ||
    typeof retry !== "number" ||
    !Number.isFinite(remaining) ||
    !Number.isFinite(retry)
  ) {
    throw new RateLimitStoreError("respuesta inválida", false);
  }
  return { ok, remaining, retryAfterSeconds: retry };
}

let missingStoreWarned = false;

function warnMissingStore(): void {
  if (missingStoreWarned) return;
  missingStoreWarned = true;
  console.error(
    "[rate-limit] Falta consume_rate_limit en la base de datos. El límite queda solo en esta instancia hasta aplicar la migración.",
  );
}

async function consumeShared(bucket: string, limit: number, windowMs: number): Promise<unknown> {
  const { consumeSharedRateLimit } = await import("./rate-limit-store");
  return consumeSharedRateLimit(bucket, limit, windowMs);
}

function denied(windowMs: number): RateLimitResult {
  return { ok: false, remaining: 0, retryAfterSeconds: Math.max(1, Math.ceil(windowMs / 1000)) };
}

export function createRateLimiter(opts: RateLimiterOptions) {
  const onError = opts.onError ?? "closed";
  const fallback = memoryLimiter(opts);
  const consume = opts.consume ?? consumeShared;

  return async function check(key: string): Promise<RateLimitResult> {
    try {
      return parsePayload(await consume(hashRateLimitKey(key), opts.limit, opts.windowMs));
    } catch (error) {
      if (error instanceof RateLimitStoreError && error.missing) {
        warnMissingStore();
        return fallback(key);
      }
      if (onError === "open") {
        return { ok: true, remaining: opts.limit, retryAfterSeconds: 0 };
      }
      return denied(opts.windowMs);
    }
  };
}

/**
 * 10 intentos / 10 min por IP+acción para formularios de autenticación y de cuenta.
 * Si el almacén compartido falla, se rechaza el intento: si no, la fuerza bruta
 * volvería a quedar abierta mientras GoTrue siguiera comprobando contraseñas.
 * AUTH_RATE_LIMIT_MAX permite subirlo SOLO en local/E2E (nunca en producción).
 */
const authMax = Number(process.env.AUTH_RATE_LIMIT_MAX) || 10;
export const authLimiter = createRateLimiter({
  limit: authMax,
  windowMs: 10 * 60 * 1000,
  onError: "closed",
});
