import "server-only";
import { createClient } from "@/lib/supabase/server";
import { createPublicClient } from "@/lib/supabase/public";
import { localized } from "@/lib/catalog/queries";
import { giftMonths } from "./core";

export type GiftCard = {
  slug: string;
  title: string;
  description: string | null;
  months: number;
  price: { amount_cents: number; currency: string } | null;
};

type PriceRow = {
  amount_cents: number;
  currency: string;
  billing_interval: string | null;
  active: boolean;
};

/** Tarjetas regalo a la venta (productos publicados con config.gift), de menos a más meses. */
export async function giftCards(locale: string): Promise<GiftCard[]> {
  const supabase = createPublicClient();
  const { data } = await supabase
    .from("products")
    .select(
      "slug, type, title, title_ca, description, description_ca, config, is_test, prices:product_prices(amount_cents, currency, billing_interval, active)",
    )
    .eq("status", "published")
    .eq("type", "bundle")
    .eq("is_test", false)
    .not("config->gift", "is", null);
  return (data ?? [])
    .map((p) => {
      const months = giftMonths(p);
      const price = ((p.prices ?? []) as PriceRow[]).find(
        (x) => x.active && x.billing_interval === null && x.amount_cents > 0,
      );
      return months
        ? {
            slug: p.slug as string,
            title: localized(locale, p.title, p.title_ca),
            description: localized(locale, p.description, p.description_ca) || null,
            months,
            price: price ? { amount_cents: price.amount_cents, currency: price.currency } : null,
          }
        : null;
    })
    .filter((g): g is GiftCard => g !== null)
    .sort((a, b) => a.months - b.months);
}

export type MyGift = {
  id: string;
  code: string;
  months: number;
  status: "active" | "redeemed" | "void";
  recipient_name: string | null;
  sender_name: string | null;
  message: string | null;
  expires_at: string;
  created_at: string;
  redeemed_at: string | null;
  email_count: number;
};

const GIFT_COLS =
  "id, code, months, status, recipient_name, sender_name, message, expires_at, created_at, redeemed_at, email_count";

/** Regalos que ha comprado el alumno (RLS: solo los suyos). */
export async function myGifts(userId: string): Promise<MyGift[]> {
  const supabase = await createClient();
  const { data } = await supabase
    .from("gift_codes")
    .select(GIFT_COLS)
    .eq("buyer_id", userId)
    .order("created_at", { ascending: false });
  return (data ?? []) as MyGift[];
}

export async function myGift(userId: string, id: string): Promise<MyGift | null> {
  const supabase = await createClient();
  const { data } = await supabase
    .from("gift_codes")
    .select(GIFT_COLS)
    .eq("buyer_id", userId)
    .eq("id", id)
    .maybeSingle();
  return (data as MyGift | null) ?? null;
}

/** Premium de cada oposición, para elegir al canjear. */
export async function premiumChoices(locale: string) {
  const supabase = await createClient();
  const { data } = await supabase
    .from("products")
    .select("id, exam:exam_bodies!inner(slug, name, name_ca)")
    .eq("type", "subscription")
    .eq("status", "published")
    .eq("is_test", false)
    .not("exam_body_id", "is", null);
  return (
    (data ?? []) as unknown as {
      id: string;
      exam: { slug: string; name: string; name_ca: string | null };
    }[]
  )
    .map((p) => ({
      id: p.id,
      slug: p.exam.slug,
      name: localized(locale, p.exam.name, p.exam.name_ca),
    }))
    .sort((a, b) => a.name.localeCompare(b.name, locale));
}
