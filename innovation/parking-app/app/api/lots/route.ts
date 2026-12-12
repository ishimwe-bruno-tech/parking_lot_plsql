import oracledb from "oracledb";
import { NextResponse } from "next/server";
import { errorResponse, query, transaction } from "@/lib/db";
import { badRequest, isInteger, readJson } from "@/lib/http";
import type { Lot, NewLotResponse } from "@/lib/types";

export const dynamic = "force-dynamic";

interface Row {
  LOT_ID: number;
  LOT_NAME: string;
  LOCATION: string;
  CAPACITY: number;
  OCCUPIED_SPACES: number;
  FREE_SPACES: number;
}

export async function GET() {
  try {
    const rows = await query<Row>("SELECT * FROM vw_lot_status ORDER BY lot_name");
    const body: Lot[] = rows.map((r) => ({
      lotId: r.LOT_ID,
      lotName: r.LOT_NAME,
      location: r.LOCATION,
      capacity: r.CAPACITY,
      occupiedSpaces: r.OCCUPIED_SPACES,
      freeSpaces: r.FREE_SPACES,
    }));
    return NextResponse.json(body);
  } catch (err) {
    return errorResponse(err);
  }
}

export async function POST(request: Request) {
  const body = await readJson(request);
  if (!body) return badRequest("A JSON body is required.");

  const { name, location, capacity } = body;
  if (typeof name !== "string" || name.trim() === "") {
    return badRequest("Lot name is required.");
  }
  if (typeof location !== "string" || location.trim() === "") {
    return badRequest("Location is required.");
  }
  if (!isInteger(capacity)) return badRequest("Capacity must be a whole number.");

  try {
    const lotId = await transaction(async (connection) => {
      const result = await connection.execute<{ lid: string }>(
        "BEGIN prc_add_lot(:name, :location, :capacity, :lid); END;",
        {
          name,
          location,
          capacity,
          lid: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 40 },
        },
      );
      return (result.outBinds as { lid: string }).lid;
    });
    const response: NewLotResponse = { lotId };
    return NextResponse.json(response, { status: 201 });
  } catch (err) {
    return errorResponse(err);
  }
}
