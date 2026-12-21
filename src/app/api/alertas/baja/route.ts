import { NextResponse } from "next/server";
import { unsubscribeAlertSchema } from "@/lib/calls/schema";
import { unsubscribeCallAlert } from "@/lib/calls/unsubscribe";

/** Baja en un clic desde el botón del gestor de correo (RFC 8058). */
export async function POST(request: Request) {
  const url = new URL(request.url);
  const parsed = unsubscribeAlertSchema.safeParse({
    s: url.searchParams.get("s"),
    t: url.searchParams.get("t"),
  });
  if (!parsed.success) return NextResponse.json({ ok: false }, { status: 400 });
  const result = await unsubscribeCallAlert(parsed.data.s, parsed.data.t);
  if (result === "invalid") return NextResponse.json({ ok: false }, { status: 400 });
  if (result === "error") return NextResponse.json({ ok: false }, { status: 500 });
  return NextResponse.json({ ok: true });
}
