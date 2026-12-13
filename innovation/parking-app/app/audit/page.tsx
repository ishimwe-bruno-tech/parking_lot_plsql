"use client";

import { useEffect, useState } from "react";
import { ScrollText } from "lucide-react";
import { EmptyState } from "@/components/empty-state";
import { Notice } from "@/components/notice";
import { Select } from "@/components/select";
import { getJson } from "@/lib/api";
import { cn } from "@/lib/cn";
import { formatDateTime } from "@/lib/format";
import type { AuditRow } from "@/lib/types";

const COLUMNS =
  "grid grid-cols-[10rem_minmax(0,9rem)_6rem_minmax(0,8rem)_6rem_minmax(0,1fr)] items-center gap-4";

export default function AuditPage() {
  const [rows, setRows] = useState<AuditRow[] | null>(null);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [filter, setFilter] = useState("");

  useEffect(() => {
    let active = true;
    getJson<AuditRow[]>(`/api/audit?result=${encodeURIComponent(filter)}`)
      .then((data) => {
        if (active) {
          setRows(data);
          setLoadError(null);
        }
      })
      .catch((err: Error) => {
        if (active) setLoadError(err.message);
      });
    return () => {
      active = false;
    };
  }, [filter]);

  if (loadError) return <Notice kind="error">{loadError}</Notice>;
  if (!rows) return <p className="text-sm text-muted-foreground">Loading...</p>;

  return (
    <div className="flex flex-col gap-4">
      <div className="flex items-end justify-between gap-4 border-b border-border pb-3">
        <h2 className="text-lg font-medium text-foreground">Audit log</h2>
        <div className="w-44">
          <Select
            id="audit-filter"
            label="Result"
            value={filter}
            onChange={(e) => setFilter(e.target.value)}
          >
            <option value="">All</option>
            <option value="ALLOWED">Allowed</option>
            <option value="DENIED">Denied</option>
          </Select>
        </div>
      </div>

      {rows.length === 0 ? (
        <EmptyState
          icon={ScrollText}
          title="Audit log"
          text="No audit records match. Every change attempt, allowed or denied, is recorded here."
        />
      ) : (
        <div className="overflow-x-auto border border-border">
          <div className="min-w-[860px]">
            <div
              className={cn(
                COLUMNS,
                "border-b border-border px-3 py-2 text-xs font-medium text-muted-foreground",
              )}
            >
              <span>Time</span>
              <span>Table</span>
              <span>Operation</span>
              <span>User</span>
              <span>Result</span>
              <span>Details</span>
            </div>
            {rows.map((r) => (
              <div
                key={r.logId}
                className={cn(COLUMNS, "border-b border-border px-3 py-2.5 text-sm")}
              >
                <span className="text-muted-foreground">{formatDateTime(r.changedAt)}</span>
                <span className="truncate">{r.tableName}</span>
                <span>{r.operation}</span>
                <span className="truncate">{r.changedBy}</span>
                <span
                  className={r.result === "DENIED" ? "font-semibold text-foreground" : "text-primary"}
                >
                  {r.result === "DENIED" ? "Denied" : "Allowed"}
                </span>
                <span className="truncate text-muted-foreground" title={r.details ?? ""}>
                  {r.details ?? "-"}
                </span>
              </div>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}
