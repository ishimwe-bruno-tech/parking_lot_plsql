import { NextResponse } from "next/server";
import { errorResponse, query } from "@/lib/db";
import type { DailyRevenue } from "@/lib/types";

export const dynamic = "force-dynamic";

interface Row {
  DAY: string;
  REVENUE: number;
  PAYMENTS: number;
}

// Newest 30 days with revenue, returned oldest first for the chart.
export async function GET() {
  try {
    const rows = await query<Row>(
      `SELECT TO_CHAR(revenue_day, 'YYYY-MM-DD') AS day, revenue, payments
         FROM (SELECT revenue_day, SUM(total_revenue) AS revenue, SUM(payment_count) AS payments
                 FROM vw_daily_revenue
                GROUP BY revenue_day
                ORDER BY revenue_day DESC
                FETCH FIRST 30 ROWS ONLY)
        ORDER BY revenue_day`,
    );
    const body: DailyRevenue[] = rows.map((r) => ({
      day: r.DAY,
      revenue: r.REVENUE,
      payments: r.PAYMENTS,
    }));
    return NextResponse.json(body);
  } catch (err) {
    return errorResponse(err);
  }
}
