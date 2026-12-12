import { NextResponse } from "next/server";
import { errorResponse, query } from "@/lib/db";
import type { AlertRow } from "@/lib/types";

export const dynamic = "force-dynamic";

interface Row {
  ALERT_ID: number;
  LOT_ID: number | null;
  LOT_NAME: string | null;
  MESSAGE: string;
  CREATED_AT: Date;
}

export async function GET() {
  try {
    const rows = await query<Row>(
      `SELECT alert_id, lot_id, lot_name, message, created_at
         FROM vw_alert_list
        ORDER BY created_at DESC
        FETCH FIRST 200 ROWS ONLY`,
    );
    const body: AlertRow[] = rows.map((r) => ({
      alertId: r.ALERT_ID,
      lotId: r.LOT_ID,
      lotName: r.LOT_NAME,
      message: r.MESSAGE,
      createdAt: r.CREATED_AT.toISOString(),
    }));
    return NextResponse.json(body);
  } catch (err) {
    return errorResponse(err);
  }
}
