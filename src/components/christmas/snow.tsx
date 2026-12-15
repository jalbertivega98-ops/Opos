/**
 * Copos de nieve suaves (solo CSS) para la portada en Navidad (ADR-094).
 * Decorativo: aria-hidden, sin clics y quieto si el sistema pide menos movimiento.
 */
const FLAKES = Array.from({ length: 28 }, (_, i) => ({
  left: (i * 37) % 100,
  size: 3 + ((i * 7) % 5),
  delay: -((i * 1.7) % 14),
  duration: 11 + ((i * 3) % 9),
  drift: ((i % 5) - 2) * 14,
}));

export function Snow() {
  return (
    <div aria-hidden className="pointer-events-none absolute inset-0 overflow-hidden">
      {FLAKES.map((f, i) => (
        <span
          key={i}
          className="snowflake"
          style={
            {
              left: `${f.left}%`,
              width: f.size,
              height: f.size,
              animationDelay: `${f.delay}s`,
              animationDuration: `${f.duration}s`,
              "--drift": `${f.drift}px`,
            } as React.CSSProperties
          }
        />
      ))}
    </div>
  );
}
