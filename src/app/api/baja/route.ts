import { NextResponse } from "next/server";
import { z } from "zod";
import { verifyUnsubscribeToken } from "@/lib/campaigns/core";
import { campaignSecret, optOut } from "@/lib/campaigns/server";

const query = z.object({ u: z.uuid(), t: z.string().min(10).max(64) });

/** Baja en un clic desde el botón del gestor de correo (RFC 8058, ADR-094). */
export async function POST(request: Request) {
  const url = new URL(request.url);
  const parsed = query.safeParse({ u: url.searchParams.get("u"), t: url.searchParams.get("t") });
  if (!parsed.success || !verifyUnsubscribeToken(parsed.data.u, parsed.data.t, campaignSecret())) {
    return NextResponse.json({ ok: false }, { status: 400 });
  }
  const ok = await optOut(parsed.data.u);
  return NextResponse.json({ ok }, { status: ok ? 200 : 500 });
}
