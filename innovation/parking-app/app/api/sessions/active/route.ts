import { NextResponse } from "next/server";
import { errorResponse, query } from "@/lib/db";
import type { ActiveSession } from "@/lib/types";

export const dynamic = "force-dynamic";

interface Row {
  SESSION_ID: number;
  PLATE_NUMBER: string;
  VEHICLE_TYPE: string;
  LOT_ID: number;
  LOT_NAME: string;
  ENTRY_TIME: Date;
  ATTENDANT_NAME: string | null;
  QUOTED_FEE: number | null;
}

export async function GET(request: Request) {
  const plate = (new URL(request.url).searchParams.get("plate") ?? "").trim();
  try {
    // INSTR instead of LIKE so % and _ typed by the user are plain characters.
    // Oracle treats an empty string as NULL, so a blank search is passed as a flag:
    // :listall = 1 lists every active session.
    const rows = await query<Row>(
      `SELECT session_id, plate_number, vehicle_type, lot_id, lot_name,
              entry_time, attendant_name, quoted_fee
         FROM vw_gate_sessions
        WHERE :listall = 1
           OR INSTR(UPPER(plate_number), UPPER(:plate)) > 0
        ORDER BY entry_time DESC
        FETCH FIRST 50 ROWS ONLY`,
      { listall: plate === "" ? 1 : 0, plate: plate === "" ? "-" : plate },
    );
    const body: ActiveSession[] = rows.map((r) => ({
      sessionId: r.SESSION_ID,
      plate: r.PLATE_NUMBER,
      vehicleType: r.VEHICLE_TYPE,
      lotId: r.LOT_ID,
      lotName: r.LOT_NAME,
      entryTime: r.ENTRY_TIME.toISOString(),
      attendantName: r.ATTENDANT_NAME,
      quotedFee: r.QUOTED_FEE,
    }));
    return NextResponse.json(body);
  } catch (err) {
    return errorResponse(err);
  }
}
