import "server-only";
import { createServiceClient } from "@/lib/supabase/service";
import {
  parseLiveOverview,
  parseLivePaper,
  parseLiveRanking,
  parseLiveResult,
  parseLiveReview,
} from "./schema";

async function rpc(name: string, args: Record<string, unknown>) {
  const { data, error } = await createServiceClient().rpc(name, args);
  if (error) throw new Error("No se ha podido consultar el simulacro en vivo");
  return data;
}

export async function liveOverview(userId: string) {
  return parseLiveOverview(await rpc("live_mock_overview", { p_user: userId }));
}

export async function liveResult(userId: string, editionId: string) {
  return parseLiveResult(await rpc("live_mock_result", { p_user: userId, p_edition: editionId }));
}

export async function livePaper(userId: string, entryId: string) {
  return parseLivePaper(await rpc("live_mock_paper", { p_user: userId, p_entry: entryId }));
}

export async function liveRanking(userId: string, editionId: string) {
  return parseLiveRanking(await rpc("live_mock_ranking", { p_user: userId, p_edition: editionId }));
}

export async function liveReview(userId: string, editionId: string) {
  return parseLiveReview(await rpc("live_mock_review", { p_user: userId, p_edition: editionId }));
}
