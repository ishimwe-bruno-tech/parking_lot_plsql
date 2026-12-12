import { NextResponse } from "next/server";
import { errorResponse, query } from "@/lib/db";
import type { LotRevenue } from "@/lib/types";

export const dynamic = "force-dynamic";

interface Row {
  LOT_ID: number;
  LOT_NAME: string;
  CAPACITY: number;
  OCCUPIED_SPACES: number;
  REVENUE: number;
}

export async function GET() {
  try {
    const rows = await query<Row>(
      `SELECT ls.lot_id, ls.lot_name, ls.capacity, ls.occupied_spaces,
              NVL(r.revenue, 0) AS revenue
         FROM vw_lot_status ls
         LEFT JOIN (SELECT lot_id, SUM(total_revenue) AS revenue
                      FROM vw_daily_revenue
                     GROUP BY lot_id) r ON r.lot_id = ls.lot_id
        ORDER BY ls.lot_name`,
    );
    const body: LotRevenue[] = rows.map((r) => ({
      lotId: r.LOT_ID,
      lotName: r.LOT_NAME,
      capacity: r.CAPACITY,
      occupiedSpaces: r.OCCUPIED_SPACES,
      revenue: r.REVENUE,
    }));
    return NextResponse.json(body);
  } catch (err) {
    return errorResponse(err);
  }
}
