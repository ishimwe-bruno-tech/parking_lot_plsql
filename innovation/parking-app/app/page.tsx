"use client";

import { useEffect, useState } from "react";
import {
  Bar,
  BarChart,
  CartesianGrid,
  Line,
  LineChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";
import { KpiCard } from "@/components/kpi-card";
import { Notice } from "@/components/notice";
import { Progress } from "@/components/progress";
import { getJson } from "@/lib/api";
import { formatNumber, formatRwf } from "@/lib/format";
import type { DailyRevenue, DashboardSummary, LotRevenue } from "@/lib/types";

// Values of the theme tokens in globals.css, written out for the SVG charts.
const PRIMARY = "hsl(158 88% 46%)";
const GRID = "hsl(0 0% 14.1%)";
const AXIS = "hsl(0 0% 64.5%)";
const tooltipStyle = {
  background: "hsl(0 0% 3.5%)",
  border: "1px solid hsl(0 0% 14.1%)",
  borderRadius: 0,
  color: "hsl(0 0% 100%)",
  fontSize: 13,
};

export default function DashboardPage() {
  const [summary, setSummary] = useState<DashboardSummary | null>(null);
  const [daily, setDaily] = useState<DailyRevenue[]>([]);
  const [lots, setLots] = useState<LotRevenue[]>([]);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    Promise.all([
      getJson<DashboardSummary>("/api/dashboard/summary"),
      getJson<DailyRevenue[]>("/api/dashboard/daily"),
      getJson<LotRevenue[]>("/api/dashboard/by-lot"),
    ])
      .then(([s, d, l]) => {
        setSummary(s);
        setDaily(d);
        setLots(l);
      })
      .catch((err: Error) => setError(err.message));
  }, []);

  if (error) return <Notice kind="error">{error}</Notice>;
  if (!summary) return <p className="text-sm text-muted-foreground">Loading...</p>;

  return (
    <div className="flex flex-col gap-4">
      <h2 className="border-b border-border pb-3 text-lg font-medium text-foreground">
        Dashboard
      </h2>

      <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-4">
        <KpiCard label="Revenue" value={formatRwf(summary.totalRevenue)} />
        <KpiCard label="Active vehicles" value={formatNumber(summary.activeVehicles)} />
        <KpiCard
          label="Free spaces"
          value={formatNumber(summary.freeSpaces)}
          hint={`of ${formatNumber(summary.capacity)} spaces`}
        />
        <KpiCard label="Alerts" value={formatNumber(summary.openAlerts)} />
      </div>

      <section className="rounded-md border border-border bg-card p-4">
        <h3 className="mb-3 text-sm font-medium text-foreground">Daily revenue (RWF)</h3>
        {daily.length === 0 ? (
          <p className="py-10 text-center text-sm text-muted-foreground">
            No revenue recorded yet.
          </p>
        ) : (
          <div className="h-64">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={daily}>
                <CartesianGrid stroke={GRID} vertical={false} />
                <XAxis dataKey="day" stroke={AXIS} tickLine={false} fontSize={12} />
                <YAxis stroke={AXIS} tickLine={false} axisLine={false} fontSize={12} />
                <Tooltip
                  contentStyle={tooltipStyle}
                  formatter={(value) => formatRwf(Number(value))}
                />
                <Line
                  type="monotone"
                  dataKey="revenue"
                  name="Revenue"
                  stroke={PRIMARY}
                  strokeWidth={2}
                  dot={false}
                />
              </LineChart>
            </ResponsiveContainer>
          </div>
        )}
      </section>

      <div className="grid grid-cols-1 gap-4 lg:grid-cols-2">
        <section className="rounded-md border border-border bg-card p-4">
          <h3 className="mb-3 text-sm font-medium text-foreground">Revenue by lot (RWF)</h3>
          {lots.length === 0 ? (
            <p className="py-10 text-center text-sm text-muted-foreground">
              No parking lots yet.
            </p>
          ) : (
            <div className="h-64">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart data={lots}>
                  <CartesianGrid stroke={GRID} vertical={false} />
                  <XAxis dataKey="lotName" stroke={AXIS} tickLine={false} fontSize={12} />
                  <YAxis stroke={AXIS} tickLine={false} axisLine={false} fontSize={12} />
                  <Tooltip
                    cursor={{ fill: "hsl(0 0% 11.3%)" }}
                    contentStyle={tooltipStyle}
                    formatter={(value) => formatRwf(Number(value))}
                  />
                  <Bar dataKey="revenue" name="Revenue" fill={PRIMARY} />
                </BarChart>
              </ResponsiveContainer>
            </div>
          )}
        </section>

        <section className="rounded-md border border-border bg-card p-4">
          <h3 className="mb-3 text-sm font-medium text-foreground">Occupancy by lot</h3>
          {lots.length === 0 ? (
            <p className="py-10 text-center text-sm text-muted-foreground">
              No parking lots yet.
            </p>
          ) : (
            <ul className="flex flex-col gap-4">
              {lots.map((lot) => (
                <li key={lot.lotId} className="flex flex-col gap-1">
                  <div className="flex items-center justify-between text-sm">
                    <span className="text-foreground">{lot.lotName}</span>
                    <span className="text-muted-foreground tabular-nums">
                      {lot.occupiedSpaces} of {lot.capacity}
                    </span>
                  </div>
                  <Progress value={(lot.occupiedSpaces / lot.capacity) * 100} />
                </li>
              ))}
            </ul>
          )}
        </section>
      </div>
    </div>
  );
}
