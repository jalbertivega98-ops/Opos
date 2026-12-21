import { NextResponse } from "next/server";
import { cronAuthorized } from "@/lib/calls/cron-auth";
import { dispatchCallAlerts } from "@/lib/calls/dispatch";

export const dynamic = "force-dynamic";
export const maxDuration = 60;

/** Una vez al día (Vercel Cron). Sin CRON_SECRET no envía nada. */
async function handle(request: Request) {
  if (!cronAuthorized(request.headers.get("authorization"), process.env.CRON_SECRET)) {
    return NextResponse.json({ ok: false, error: "cron_disabled" }, { status: 401 });
  }
  try {
    const result = await dispatchCallAlerts();
    return NextResponse.json({ ok: true, ...result });
  } catch (error) {
    console.error("[call alert cron]", error instanceof Error ? error.message : "error");
    return NextResponse.json({ ok: false }, { status: 500 });
  }
}

export function GET(request: Request) {
  return handle(request);
}

export function POST(request: Request) {
  return handle(request);
}
