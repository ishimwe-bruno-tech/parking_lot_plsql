import { NextResponse } from "next/server";
import { errorResponse, query } from "@/lib/db";
import type { RuleStatus } from "@/lib/types";

export const dynamic = "force-dynamic";

interface Row {
  REASON: string | null;
}

export async function GET() {
  try {
    const rows = await query<Row>(
      "SELECT fn_restriction_reason(TRUNC(SYSDATE)) AS reason FROM dual",
    );
    const reason = rows[0].REASON;
    const body: RuleStatus = { allowed: reason === null, reason };
    return NextResponse.json(body);
  } catch (err) {
    return errorResponse(err);
  }
}
