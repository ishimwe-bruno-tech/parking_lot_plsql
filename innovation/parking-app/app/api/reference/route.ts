import { NextResponse } from "next/server";
import { errorResponse, query } from "@/lib/db";
import type { Reference } from "@/lib/types";

export const dynamic = "force-dynamic";

interface LotRow {
  LOT_ID: number;
  LOT_NAME: string;
  LOCATION: string;
  CAPACITY: number;
  OCCUPIED_SPACES: number;
  FREE_SPACES: number;
}
interface AttendantRow {
  ATTENDANT_ID: number;
  FULL_NAME: string;
}
interface TypeRow {
  VEHICLE_TYPE: string;
  RATE_PER_HOUR: number;
  FREE_MINUTES: number;
  DAILY_CAP: number;
}

export async function GET() {
  try {
    const [lots, attendants, types] = await Promise.all([
      query<LotRow>("SELECT * FROM vw_lot_status ORDER BY lot_name"),
      query<AttendantRow>("SELECT * FROM vw_attendant_list ORDER BY full_name"),
      query<TypeRow>("SELECT * FROM vw_vehicle_types ORDER BY vehicle_type"),
    ]);
    const body: Reference = {
      lots: lots.map((r) => ({
        lotId: r.LOT_ID,
        lotName: r.LOT_NAME,
        location: r.LOCATION,
        capacity: r.CAPACITY,
        occupiedSpaces: r.OCCUPIED_SPACES,
        freeSpaces: r.FREE_SPACES,
      })),
      attendants: attendants.map((r) => ({
        attendantId: r.ATTENDANT_ID,
        fullName: r.FULL_NAME,
      })),
      vehicleTypes: types.map((r) => ({
        vehicleType: r.VEHICLE_TYPE,
        ratePerHour: r.RATE_PER_HOUR,
        freeMinutes: r.FREE_MINUTES,
        dailyCap: r.DAILY_CAP,
      })),
    };
    return NextResponse.json(body);
  } catch (err) {
    return errorResponse(err);
  }
}
