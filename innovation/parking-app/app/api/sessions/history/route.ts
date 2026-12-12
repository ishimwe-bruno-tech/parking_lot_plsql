import { NextResponse } from "next/server";
import { errorResponse, query } from "@/lib/db";
import type { SessionHistoryRow } from "@/lib/types";

export const dynamic = "force-dynamic";

interface Row {
  SESSION_ID: number;
  PLATE_NUMBER: string;
  VEHICLE_TYPE: string;
  LOT_NAME: string;
  ENTRY_TIME: Date;
  EXIT_TIME: Date | null;
  FEE: number | null;
  STATUS: string;
}

export async function GET() {
  try {
    const rows = await query<Row>(
      `SELECT session_id, plate_number, vehicle_type, lot_name,
              entry_time, exit_time, fee, status
         FROM vw_session_history
        ORDER BY entry_time DESC`,
    );
    const body: SessionHistoryRow[] = rows.map((r) => ({
      sessionId: r.SESSION_ID,
      plate: r.PLATE_NUMBER,
      vehicleType: r.VEHICLE_TYPE,
      lotName: r.LOT_NAME,
      entryTime: r.ENTRY_TIME.toISOString(),
      exitTime: r.EXIT_TIME ? r.EXIT_TIME.toISOString() : null,
      fee: r.FEE,
      status: r.STATUS,
    }));
    return NextResponse.json(body);
  } catch (err) {
    return errorResponse(err);
  }
}
