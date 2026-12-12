"use client";

import { useEffect, useState } from "react";
import { Car, X } from "lucide-react";
import { EmptyState } from "@/components/empty-state";
import { SearchInput } from "@/components/input";
import { Notice } from "@/components/notice";
import { getJson } from "@/lib/api";
import { cn } from "@/lib/cn";
import { formatDateTime, formatRwf, statusLabel } from "@/lib/format";
import type { SessionHistoryRow } from "@/lib/types";

const COLUMNS =
  "grid grid-cols-[minmax(0,1.2fr)_minmax(0,1fr)_9rem_9rem_7rem_6rem] items-center gap-4";

export default function SessionsPage() {
  const [rows, setRows] = useState<SessionHistoryRow[] | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [query, setQuery] = useState("");
  const [selected, setSelected] = useState<SessionHistoryRow | null>(null);

  useEffect(() => {
    getJson<SessionHistoryRow[]>("/api/sessions/history")
      .then(setRows)
      .catch((err: Error) => setError(err.message));
  }, []);

  if (error) return <Notice kind="error">{error}</Notice>;
  if (!rows) return <p className="text-sm text-muted-foreground">Loading...</p>;
  if (rows.length === 0) {
    return (
      <EmptyState
        icon={Car}
        title="Sessions"
        text="Parking sessions will appear here after the first vehicle enters."
      />
    );
  }

  const needle = query.trim().toLowerCase();
  const filtered = needle
    ? rows.filter((r) => r.plate.toLowerCase().includes(needle))
    : rows;

  return (
    <div className="flex flex-col gap-4">
      <div className="flex justify-center">
        <div className="w-1/2 min-w-[280px]">
          <SearchInput value={query} onValueChange={setQuery} />
        </div>
      </div>

      <div className="flex flex-col gap-4 lg:flex-row lg:items-start">
        <div className="min-w-0 flex-1 overflow-x-auto border border-border">
          <div className="min-w-[760px]">
            <div
              className={cn(
                COLUMNS,
                "border-b border-border px-3 py-2 text-xs font-medium text-muted-foreground",
              )}
            >
              <span>Plate</span>
              <span>Lot</span>
              <span>Entry</span>
              <span>Exit</span>
              <span className="text-right">Fee</span>
              <span>Status</span>
            </div>
            {filtered.length === 0 ? (
              <p className="py-8 text-center text-sm text-muted-foreground">
                No results found
              </p>
            ) : (
              filtered.map((r) => (
                <button
                  key={r.sessionId}
                  type="button"
                  aria-pressed={selected?.sessionId === r.sessionId}
                  onClick={() => setSelected(r)}
                  className={cn(
                    COLUMNS,
                    "w-full border-b border-border px-3 py-2.5 text-left text-sm transition-colors hover:bg-muted/70",
                    selected?.sessionId === r.sessionId ? "bg-muted" : "",
                  )}
                >
                  <span className="truncate font-medium">{r.plate}</span>
                  <span className="truncate">{r.lotName}</span>
                  <span className="text-muted-foreground">{formatDateTime(r.entryTime)}</span>
                  <span className="text-muted-foreground">{formatDateTime(r.exitTime)}</span>
                  <span className="text-right text-muted-foreground tabular-nums">
                    {formatRwf(r.fee)}
                  </span>
                  <span>{statusLabel(r.status)}</span>
                </button>
              ))
            )}
          </div>
        </div>

        {selected ? (
          <aside className="w-full shrink-0 border border-border bg-card p-4 lg:w-72">
            <div className="flex items-center justify-between border-b border-border pb-3">
              <span className="text-xs font-semibold tracking-wider text-muted-foreground uppercase">
                Session {selected.sessionId}
              </span>
              <button
                type="button"
                onClick={() => setSelected(null)}
                aria-label="Close"
                className="flex size-7 cursor-pointer items-center justify-center rounded border border-border bg-background transition-colors hover:bg-muted"
              >
                <X className="size-3.5 text-muted-foreground" />
              </button>
            </div>
            <dl className="mt-4 flex flex-col gap-3 text-sm">
              {(
                [
                  ["Plate", selected.plate],
                  ["Vehicle type", selected.vehicleType],
                  ["Lot", selected.lotName],
                  ["Entry", formatDateTime(selected.entryTime)],
                  ["Exit", formatDateTime(selected.exitTime)],
                  ["Fee", formatRwf(selected.fee)],
                  ["Status", statusLabel(selected.status)],
                ] as const
              ).map(([label, value]) => (
                <div key={label}>
                  <dt className="text-muted-foreground">{label}</dt>
                  <dd className="mt-0.5 break-all text-foreground">{value}</dd>
                </div>
              ))}
            </dl>
          </aside>
        ) : null}
      </div>
    </div>
  );
}
