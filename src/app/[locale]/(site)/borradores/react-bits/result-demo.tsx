"use client";

import { useState } from "react";
import { Button } from "@/components/ui/button";
import { Badge, Card } from "@/components/ui/card";
import { Celebration } from "@/components/fx/celebration";
import { CountUp } from "@/components/fx/count-up";

export function ResultDemo() {
  const [key, setKey] = useState(0);
  return (
    <div className="mx-auto max-w-xl">
      <Card className="relative space-y-3 overflow-hidden text-center">
        <Celebration active replayKey={key} />
        <h3 className="text-2xl font-bold">
          Simulacro completo · Auxiliar Administrativo del Estado
        </h3>
        <p className="text-5xl font-bold tabular-nums">
          <CountUp key={key} to={7.4} decimals={1} /> / 10
        </p>
        <div className="flex justify-center">
          <Badge tone="success">Superado (mínimo 5)</Badge>
        </div>
        <p>52 aciertos · 11 fallos · 7 en blanco</p>
        <Button variant="outline" onClick={() => setKey((k) => k + 1)} data-testid="replay">
          Ver otra vez
        </Button>
      </Card>
    </div>
  );
}
