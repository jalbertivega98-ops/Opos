/** La migración del aviso todavía no está en esta base (PostgREST o Postgres). */
export function isMissingExamAlertStore(error: { code?: string; message?: string }): boolean {
  if (error.code === "PGRST202" || error.code === "42883" || error.code === "PGRST205") return true;
  const message = error.message ?? "";
  return (
    /subscribe_exam_alert|exam_availability_alerts/i.test(message) &&
    /schema cache|does not exist|could not find/i.test(message)
  );
}
