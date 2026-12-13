import { afterEach, describe, expect, it, vi } from "vitest";
import { createRateLimiter, hashRateLimitKey, RateLimitStoreError } from "@/lib/rate-limit";

vi.mock("server-only", () => ({}));

const ip = "203.0.113.8";

afterEach(() => {
  vi.restoreAllMocks();
});

describe("hashRateLimitKey", () => {
  it("resume la clave sin dejar la IP y cambia con el pepper", () => {
    const key = `signin:${ip}`;
    const hash = hashRateLimitKey(key, "pepper-a");
    expect(hash).toMatch(/^[0-9a-f]{64}$/);
    expect(hash).not.toContain(ip);
    expect(hash).not.toContain("signin");
    expect(hashRateLimitKey(key, "pepper-a")).toBe(hash);
    expect(hashRateLimitKey(key, "pepper-b")).not.toBe(hash);
    expect(hashRateLimitKey("signin:203.0.113.9", "pepper-a")).not.toBe(hash);
  });
});

describe("createRateLimiter", () => {
  it("pide el intento al almacén compartido con el hash, no con la IP", async () => {
    const seen: string[] = [];
    const check = createRateLimiter({
      limit: 10,
      windowMs: 60_000,
      consume: async (bucket, limit, windowMs) => {
        seen.push(bucket);
        expect(limit).toBe(10);
        expect(windowMs).toBe(60_000);
        return { ok: true, remaining: 9, retry_after_seconds: 0 };
      },
    });
    await expect(check(`signin:${ip}`)).resolves.toEqual({
      ok: true,
      remaining: 9,
      retryAfterSeconds: 0,
    });
    expect(seen).toEqual([hashRateLimitKey(`signin:${ip}`)]);
    expect(seen[0]).not.toContain(ip);
  });

  it("si el almacén falla, cierra el acceso", async () => {
    const check = createRateLimiter({
      limit: 10,
      windowMs: 60_000,
      onError: "closed",
      consume: async () => {
        throw new Error("connection reset");
      },
    });
    await expect(check(`signin:${ip}`)).resolves.toEqual({
      ok: false,
      remaining: 0,
      retryAfterSeconds: 60,
    });
  });

  it("si el almacén falla y el límite solo protege una métrica, deja pasar", async () => {
    const check = createRateLimiter({
      limit: 40,
      windowMs: 60_000,
      onError: "open",
      consume: async () => {
        throw new RateLimitStoreError("timeout", false);
      },
    });
    await expect(check(`sample-step:${ip}`)).resolves.toEqual({
      ok: true,
      remaining: 40,
      retryAfterSeconds: 0,
    });
  });

  it("una respuesta mal formada cuenta como fallo y, por defecto, cierra", async () => {
    const check = createRateLimiter({
      limit: 10,
      windowMs: 5_000,
      consume: async () => ({ ok: true }),
    });
    await expect(check(`signin:${ip}`)).resolves.toMatchObject({ ok: false, remaining: 0 });
  });

  it("si falta la migración, limita en memoria sin dejar la IP en el almacén", async () => {
    vi.spyOn(console, "error").mockImplementation(() => {});
    let t = 0;
    const seen: string[] = [];
    const check = createRateLimiter({
      limit: 2,
      windowMs: 1000,
      now: () => t,
      onError: "closed",
      consume: async (bucket) => {
        seen.push(bucket);
        throw new RateLimitStoreError("consume_rate_limit no está", true);
      },
    });
    await expect(check("a")).resolves.toMatchObject({ ok: true, remaining: 1 });
    await expect(check("a")).resolves.toMatchObject({ ok: true, remaining: 0 });
    const blocked = await check("a");
    expect(blocked.ok).toBe(false);
    expect(blocked.retryAfterSeconds).toBe(1);
    await expect(check("b")).resolves.toMatchObject({ ok: true });
    t = 500;
    await expect(check("a")).resolves.toMatchObject({ ok: false });
    t = 1001;
    await expect(check("a")).resolves.toMatchObject({ ok: true });
    expect(
      seen.every((bucket) => bucket === hashRateLimitKey("a") || bucket === hashRateLimitKey("b")),
    ).toBe(true);
    expect(console.error).toHaveBeenCalledTimes(1);
  });
});
