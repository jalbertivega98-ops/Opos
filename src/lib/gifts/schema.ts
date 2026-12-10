import { z } from "zod";

/** Canje: código (se normaliza en servidor) y Premium de la oposición elegida. */
export const redeemSchema = z.object({
  code: z.string().trim().min(12).max(40),
  product: z.uuid(),
});

/** «Para», «De» y mensaje de la tarjeta (los pone quien compra). */
export const personalizeSchema = z.object({
  id: z.uuid(),
  to: z.string().trim().max(60).optional().default(""),
  from: z.string().trim().max(60).optional().default(""),
  message: z.string().trim().max(400).optional().default(""),
});

/** Correo del regalo enviado por la web (ADR-081). */
export const sendEmailSchema = z.object({
  id: z.uuid(),
  to: z.email().max(254),
  when: z.enum(["now", "christmas_eve", "kings"]).default("now"),
});
