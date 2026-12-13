import { NextResponse } from "next/server";
import { errorResponse, query } from "@/lib/db";
import type { AuditRow } from "@/lib/types";

export const dynamic = "force-dynamic";

interface Row {
  LOG_ID: number;
  TABLE_NAME: string;
  OPERATION: string;
  CHANGED_BY: string;
  CHANGED_AT: Date;
  RESULT: string;
  DETAILS: string | null;
}

export async function GET(request: Request) {
  // Only the two values the database allows; anything else means "all".
  const requested = new URL(request.url).searchParams.get("result") ?? "";
  const result = requested === "ALLOWED" || requested === "DENIED" ? requested : "";
  try {
    const rows = await query<Row>(
      `SELECT log_id, table_name, operation, changed_by, changed_at, result, details
         FROM vw_audit_list
        WHERE :listall = 1 OR result = :result
        ORDER BY changed_at DESC, log_id DESC
        FETCH FIRST 200 ROWS ONLY`,
      { listall: result === "" ? 1 : 0, result: result === "" ? "-" : result },
    );
    const body: AuditRow[] = rows.map((r) => ({
      logId: r.LOG_ID,
      tableName: r.TABLE_NAME,
      operation: r.OPERATION,
      changedBy: r.CHANGED_BY,
      changedAt: r.CHANGED_AT.toISOString(),
      result: r.RESULT,
      details: r.DETAILS,
    }));
    return NextResponse.json(body);
  } catch (err) {
    return errorResponse(err);
  }
}
