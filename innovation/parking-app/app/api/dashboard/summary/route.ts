import { NextResponse } from "next/server";
import { errorResponse, query } from "@/lib/db";
import type { DashboardSummary } from "@/lib/types";

export const dynamic = "force-dynamic";

interface Row {
  TOTAL_REVENUE: number;
  ACTIVE_VEHICLES: number;
  FREE_SPACES: number;
  CAPACITY: number;
  OPEN_ALERTS: number;
}

export async function GET() {
  try {
    const rows = await query<Row>(
      `SELECT (SELECT NVL(SUM(total_revenue), 0) FROM vw_daily_revenue) AS total_revenue,
              (SELECT COUNT(*) FROM vw_active_sessions) AS active_vehicles,
              (SELECT NVL(SUM(free_spaces), 0) FROM vw_lot_status) AS free_spaces,
              (SELECT NVL(SUM(capacity), 0) FROM vw_lot_status) AS capacity,
              (SELECT COUNT(*) FROM vw_alert_list) AS open_alerts
         FROM dual`,
    );
    const r = rows[0];
    const body: DashboardSummary = {
      totalRevenue: r.TOTAL_REVENUE,
      activeVehicles: r.ACTIVE_VEHICLES,
      freeSpaces: r.FREE_SPACES,
      capacity: r.CAPACITY,
      openAlerts: r.OPEN_ALERTS,
    };
    return NextResponse.json(body);
  } catch (err) {
    return errorResponse(err);
  }
}
