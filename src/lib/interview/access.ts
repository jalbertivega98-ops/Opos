import "server-only";
import { getSession } from "@/lib/auth/session";
import { examOffer, mySubscriptions } from "@/lib/store/queries";
import { hasInterviewPremium } from "./preview";

/** ¿Esta persona tiene Premium vigente de la oposición (o el Premium global antiguo)? */
export async function interviewUnlocked(slug: string): Promise<boolean> {
  const { user } = await getSession();
  if (!user) return false;
  const [subs, offer] = await Promise.all([mySubscriptions(user.id), examOffer(slug)]);
  return hasInterviewPremium(subs, offer?.premium?.slug ?? null);
}
