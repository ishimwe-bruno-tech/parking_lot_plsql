import oracledb from "oracledb";
import { NextResponse } from "next/server";
import { errorResponse, transaction } from "@/lib/db";
import type { AlertRunResponse } from "@/lib/types";

export const dynamic = "force-dynamic";

// Runs the occupancy check with the package defaults (90 percent, 24 hours).
export async function POST() {
  try {
    const created = await transaction(async (connection) => {
      const result = await connection.execute<{ n: number }>(
        "BEGIN pkg_parking.prc_occupancy_alerts(:n); END;",
        { n: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER } },
      );
      return (result.outBinds as { n: number }).n;
    });
    const response: AlertRunResponse = { created };
    return NextResponse.json(response);
  } catch (err) {
    return errorResponse(err);
  }
}
