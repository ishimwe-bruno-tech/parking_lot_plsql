"use client";

import { useCallback, useEffect, useState } from "react";
import { Bell } from "lucide-react";
import { Button } from "@/components/button";
import { EmptyState } from "@/components/empty-state";
import { Notice } from "@/components/notice";
import { getJson, postJson } from "@/lib/api";
import { cn } from "@/lib/cn";
import { formatDateTime } from "@/lib/format";
import type { AlertRow, AlertRunResponse } from "@/lib/types";

const COLUMNS = "grid grid-cols-[10rem_minmax(0,10rem)_minmax(0,1fr)] items-center gap-4";

export default function AlertsPage() {
  const [alerts, setAlerts] = useState<AlertRow[] | null>(null);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [result, setResult] = useState<{ kind: "success" | "error"; text: string } | null>(null);
  const [running, setRunning] = useState(false);

  const load = useCallback(() => {
    getJson<AlertRow[]>("/api/alerts")
      .then(setAlerts)
      .catch((err: Error) => setLoadError(err.message));
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  const run = async (): Promise<void> => {
    setResult(null);
    setRunning(true);
    try {
      const response = await postJson<AlertRunResponse>("/api/alerts/run");
      setResult({
        kind: "success",
        text:
          response.created === 0
            ? "Occupancy check finished. No new alerts were needed."
            : `Occupancy check finished. ${response.created} alert(s) created.`,
      });
      load();
    } catch (err) {
      setResult({ kind: "error", text: (err as Error).message });
    } finally {
      setRunning(false);
    }
  };

  if (loadError) return <Notice kind="error">{loadError}</Notice>;
  if (!alerts) return <p className="text-sm text-muted-foreground">Loading...</p>;

  return (
    <div className="flex flex-col gap-4">
      <div className="flex items-center justify-between border-b border-border pb-3">
        <h2 className="text-lg font-medium text-foreground">Alerts</h2>
        <Button onClick={run} disabled={running}>
          Run occupancy check
        </Button>
      </div>

      {result ? <Notice kind={result.kind}>{result.text}</Notice> : null}

      {alerts.length === 0 ? (
        <EmptyState
          icon={Bell}
          title="Alerts"
          text="No alerts yet. Alerts appear when a lot is nearly full or a vehicle stays too long."
        />
      ) : (
        <div className="overflow-x-auto border border-border">
          <div className="min-w-[640px]">
            <div
              className={cn(
                COLUMNS,
                "border-b border-border px-3 py-2 text-xs font-medium text-muted-foreground",
              )}
            >
              <span>Created</span>
              <span>Lot</span>
              <span>Message</span>
            </div>
            {alerts.map((a) => (
              <div
                key={a.alertId}
                className={cn(COLUMNS, "border-b border-border px-3 py-2.5 text-sm")}
              >
                <span className="text-muted-foreground">{formatDateTime(a.createdAt)}</span>
                <span className="truncate">{a.lotName ?? "-"}</span>
                <span>{a.message}</span>
              </div>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}
