import { z } from "zod";

export const callAlertSchema = z.object({
  examSlug: z.string().regex(/^[a-z0-9-]{2,80}$/),
  email: z
    .string()
    .trim()
    .email()
    .max(254)
    .transform((value) => value.toLowerCase()),
  locale: z.enum(["es", "ca"]),
  consent: z.literal("on"),
});

export const unsubscribeAlertSchema = z.object({
  s: z.uuid(),
  t: z.string().min(20).max(64),
});
