import { describe, expect, it } from "vitest";
import { mailAppFor } from "@/lib/auth/mail-apps";

describe("mailAppFor (ADR-089)", () => {
  it("reconoce los proveedores habituales", () => {
    expect(mailAppFor("ana@gmail.com")?.name).toBe("Gmail");
    expect(mailAppFor("ANA@Hotmail.es")?.name).toBe("Outlook");
    expect(mailAppFor("ana@icloud.com")?.name).toBe("iCloud Mail");
  });
  it("no inventa nada para otros dominios o direcciones rotas", () => {
    expect(mailAppFor("ana@empresa.es")).toBeUndefined();
    expect(mailAppFor("sin-arroba")).toBeUndefined();
  });
});
