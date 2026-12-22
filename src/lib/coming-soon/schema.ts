import { z } from "zod";
import { emailSchema } from "@/lib/auth/schemas";
import { COMING_SOON_SLUGS } from "./exams";

/** Alta en el aviso. El campo `company` es un señuelo: si viene relleno, no se guarda. */
export const examAlertSchema = z.object({
  slug: z.enum(COMING_SOON_SLUGS),
  email: emailSchema,
  locale: z.enum(["es", "ca"]),
  consent: z.literal("on"),
  company: z.string().optional(),
});

export type ExamAlertInput = z.infer<typeof examAlertSchema>;
