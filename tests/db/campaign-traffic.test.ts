import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type pg from "pg";
import { as, cleanup, connect, createUser } from "./helpers";

describe("visitas por campaña de oposición (campaign_daily, ADR-080)", () => {
  let client: pg.Client;
  const ids: string[] = [];
  let student: string;
  let admin: string;

  beforeAll(async () => {
    client = await connect();
    student = (await createUser(client)).id;
    admin = (await createUser(client, { role: "admin" })).id;
    ids.push(student, admin);
  });
  afterAll(async () => {
    await client.query("delete from public.campaign_daily where campaign = 'test-rls'");
    await cleanup(client, ids);
    await client.end();
  });

  it("solo service_role registra y los contadores se acumulan", async () => {
    await as(client, "service", async (q) => {
      await q("select public.track_campaign('test-rls','telegram')");
      await q("select public.track_campaign('test-rls','telegram')");
      const { rows } = await q(
        "select hits from public.campaign_daily where campaign = 'test-rls' and day = current_date",
      );
      expect(rows[0].hits).toBe(2);
    });
    for (const who of ["anon", { uid: student }, { uid: admin }] as const) {
      await expect(
        as(client, who, (q) => q("select public.track_campaign('test-rls','telegram')")),
      ).rejects.toThrow(/permission denied/);
    }
  });

  it("rechaza valores fuera de los permitidos", async () => {
    await expect(
      as(client, "service", (q) => q("select public.track_campaign('Mala Campaña','telegram')")),
    ).rejects.toThrow(/check constraint/);
  });

  it("el alumnado no lee nada; el personal sí y no puede borrar", async () => {
    await client.query(
      "insert into public.campaign_daily (campaign, source, hits) values ('test-rls','telegram',1) on conflict do nothing",
    );
    const st = await as(client, { uid: student }, (q) =>
      q("select count(*)::int as n from public.campaign_daily"),
    );
    expect(st.rows[0].n).toBe(0);
    const ad = await as(client, { uid: admin }, (q) =>
      q("select count(*)::int as n from public.campaign_daily where campaign = 'test-rls'"),
    );
    expect(ad.rows[0].n).toBe(1);
    await expect(
      as(client, { uid: admin }, (q) => q("delete from public.campaign_daily")),
    ).rejects.toThrow(/permission denied/);
  });
});
