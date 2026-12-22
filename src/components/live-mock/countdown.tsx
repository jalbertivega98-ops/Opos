"use client";

import { useEffect, useRef, useState } from "react";
import { useRouter } from "@/i18n/navigation";

function clock(totalSeconds: number) {
  const s = Math.max(0, totalSeconds);
  const hours = Math.floor(s / 3600);
  const minutes = Math.floor((s % 3600) / 60);
  const seconds = s % 60;
  if (hours > 0) {
    return `${hours}:${String(minutes).padStart(2, "0")}:${String(seconds).padStart(2, "0")}`;
  }
  return `${minutes}:${String(seconds).padStart(2, "0")}`;
}

/** Cuenta atrás hasta la apertura o el cierre. Al llegar a cero recarga la fase. */
export function LiveCountdown({ target, label }: { target: string; label: string }) {
  const router = useRouter();
  const refreshed = useRef(false);
  const [now, setNow] = useState(() => Date.now());
  const end = new Date(target).getTime();

  useEffect(() => {
    const id = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(id);
  }, []);

  useEffect(() => {
    if (end - now <= 0 && !refreshed.current) {
      refreshed.current = true;
      router.refresh();
    }
  }, [end, now, router]);

  return (
    <p className="space-y-1" data-testid="live-countdown">
      <span className="text-muted-foreground block text-sm font-medium">{label}</span>
      <span role="timer" aria-label={label} className="text-3xl font-bold tabular-nums">
        {clock(Math.ceil((end - now) / 1000))}
      </span>
    </p>
  );
}
