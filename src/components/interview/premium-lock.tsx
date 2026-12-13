import { Link } from "@/i18n/navigation";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { interviewCopy } from "@/lib/interview/copy";
import { tx } from "@/lib/interview/text";

/** Huecos vacíos: el texto bloqueado no está en la página. */
export function PremiumLock({
  locale,
  href,
  count,
}: {
  locale: string;
  href: string;
  count: number;
}) {
  if (count <= 0) return null;
  return (
    <div className="relative min-h-44 overflow-hidden rounded-xl">
      <div className="pointer-events-none space-y-3 blur-sm select-none" aria-hidden>
        {Array.from({ length: Math.min(count, 2) }, (_, i) => (
          <Card key={i} className="space-y-2">
            <div className="bg-surface h-4 w-2/3 rounded" />
            <div className="bg-surface h-3 w-full rounded" />
            <div className="bg-surface h-3 w-5/6 rounded" />
          </Card>
        ))}
      </div>
      <div className="bg-background/70 absolute inset-0 flex flex-col items-center justify-center gap-3 p-4 text-center">
        <p className="max-w-sm text-sm font-semibold">{tx(interviewCopy.premiumLock, locale)}</p>
        <Button asChild variant="accent">
          <Link href={href}>{tx(interviewCopy.premiumCta, locale)}</Link>
        </Button>
      </div>
    </div>
  );
}
