import "server-only";
import { createServiceClient } from "@/lib/supabase/service";
import { RateLimitStoreError } from "@/lib/rate-limit";

function missingFunction(error: { code?: string; message?: string }): boolean {
  if (error.code === "PGRST202" || error.code === "42883") return true;
  const message = error.message ?? "";
  return (
    /consume_rate_limit/i.test(message) &&
    /schema cache|does not exist|could not find/i.test(message)
  );
}

/** Llama a consume_rate_limit con la service role. El cubo ya viene resumido. */
export async function consumeSharedRateLimit(
  bucket: string,
  limit: number,
  windowMs: number,
): Promise<unknown> {
  const supabase = createServiceClient();
  const { data, error } = await supabase.rpc("consume_rate_limit", {
    p_bucket: bucket,
    p_limit: limit,
    p_window_ms: windowMs,
  });
  if (error) throw new RateLimitStoreError(error.message, missingFunction(error));
  return data;
}
