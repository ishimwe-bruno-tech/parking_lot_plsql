import { query } from "@/lib/db";
import { Progress } from "../progress";

interface Totals {
  OCCUPIED: number;
  CAPACITY: number;
}

async function getTotals(): Promise<{ occupied: number; capacity: number }> {
  try {
    const rows = await query<Totals>(
      "SELECT NVL(SUM(occupied_spaces), 0) AS occupied, NVL(SUM(capacity), 0) AS capacity FROM vw_lot_status",
    );
    return { occupied: rows[0].OCCUPIED, capacity: rows[0].CAPACITY };
  } catch {
    return { occupied: 0, capacity: 0 };
  }
}

export const Occupancy = async () => {
  const { occupied, capacity } = await getTotals();
  const percentage = capacity > 0 ? (occupied / capacity) * 100 : 0;
  return (
    <div className="flex flex-col gap-y-2 rounded-md border border-border px-2 py-2">
      <div className="flex items-center justify-between">
        <p className="text-sm font-medium text-foreground">Occupancy</p>
        <span className="text-xs text-muted-foreground">
          {percentage.toFixed(1)}%
        </span>
      </div>
      <Progress value={percentage} className="my-1" />
      <p className="text-xs text-muted-foreground">
        {occupied} of {capacity} spaces used
      </p>
    </div>
  );
};
