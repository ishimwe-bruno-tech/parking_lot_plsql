import oracledb from "oracledb";
import { NextResponse } from "next/server";
import { errorResponse, transaction } from "@/lib/db";
import { badRequest, isInteger, readJson } from "@/lib/http";
import type { EntryResponse } from "@/lib/types";

export const dynamic = "force-dynamic";

export async function POST(request: Request) {
  const body = await readJson(request);
  if (!body) return badRequest("A JSON body is required.");

  const { plate, vehicleType, lotId, attendantId } = body;
  if (typeof plate !== "string" || plate.trim() === "") {
    return badRequest("Plate number is required.");
  }
  if (typeof vehicleType !== "string" || vehicleType.trim() === "") {
    return badRequest("Vehicle type is required.");
  }
  if (!isInteger(lotId)) return badRequest("Parking lot is required.");
  if (attendantId != null && !isInteger(attendantId)) {
    return badRequest("Attendant must be a number.");
  }

  try {
    const sessionId = await transaction(async (connection) => {
      const result = await connection.execute<{ sid: string }>(
        "BEGIN pkg_parking.prc_register_entry(:plate, :vtype, :lot, :att, :sid); END;",
        {
          plate,
          vtype: vehicleType,
          lot: lotId,
          att: attendantId ?? null,
          sid: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 40 },
        },
      );
      return (result.outBinds as { sid: string }).sid;
    });
    const response: EntryResponse = { sessionId };
    return NextResponse.json(response, { status: 201 });
  } catch (err) {
    return errorResponse(err);
  }
}
