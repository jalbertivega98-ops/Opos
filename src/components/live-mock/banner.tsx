import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Link } from "@/i18n/navigation";
import { liveCopy } from "@/lib/live-mock/copy";

/** Acceso desde Simulacros, sin tocar la navegación. */
export function LiveMockBanner({ locale }: { locale: string }) {
  const copy = liveCopy(locale);
  return (
    <Card
      className="flex flex-wrap items-center justify-between gap-3"
      data-testid="live-mock-banner"
    >
      <div>
        <p className="font-semibold">{copy.bannerTitle}</p>
        <p className="text-muted-foreground text-sm">{copy.bannerBody}</p>
      </div>
      <Button asChild variant="accent" size="sm">
        <Link href="/app/en-vivo">{copy.bannerCta}</Link>
      </Button>
    </Card>
  );
}
