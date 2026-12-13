"use client";

import { type FormEvent, useCallback, useEffect, useState } from "react";
import { LogIn, LogOut } from "lucide-react";
import { Button } from "@/components/button";
import { Input } from "@/components/input";
import { Notice } from "@/components/notice";
import { Select } from "@/components/select";
import { getJson, postJson } from "@/lib/api";
import { cn } from "@/lib/cn";
import { formatDateTime, formatRwf } from "@/lib/format";
import type {
  ActiveSession,
  EntryResponse,
  ExitResponse,
  Reference,
} from "@/lib/types";

interface Result {
  kind: "success" | "error";
  text: string;
}

export default function GatePage() {
  const [reference, setReference] = useState<Reference | null>(null);
  const [loadError, setLoadError] = useState<string | null>(null);

  const [plate, setPlate] = useState("");
  const [vehicleType, setVehicleType] = useState("");
  const [lotId, setLotId] = useState("");
  const [attendantId, setAttendantId] = useState("");
  const [entryResult, setEntryResult] = useState<Result | null>(null);

  const [search, setSearch] = useState("");
  const [sessions, setSessions] = useState<ActiveSession[] | null>(null);
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [method, setMethod] = useState("CASH");
  const [exitResult, setExitResult] = useState<Result | null>(null);

  const loadReference = useCallback(() => {
    getJson<Reference>("/api/reference")
      .then(setReference)
      .catch((err: Error) => setLoadError(err.message));
  }, []);

  useEffect(() => {
    loadReference();
  }, [loadReference]);

  const findSessions = useCallback((value: string) => {
    getJson<ActiveSession[]>(`/api/sessions/active?plate=${encodeURIComponent(value)}`)
      .then((rows) => {
        setSessions(rows);
        setSelectedId(null);
      })
      .catch((err: Error) => setExitResult({ kind: "error", text: err.message }));
  }, []);

  useEffect(() => {
    findSessions("");
  }, [findSessions]);

  const submitEntry = async (event: FormEvent): Promise<void> => {
    event.preventDefault();
    setEntryResult(null);
    try {
      const response = await postJson<EntryResponse>("/api/entry", {
        plate,
        vehicleType,
        lotId: Number(lotId),
        attendantId: attendantId === "" ? null : Number(attendantId),
      });
      setEntryResult({
        kind: "success",
        text: `Entry registered. Session ID: ${response.sessionId}`,
      });
      setPlate("");
      loadReference();
    } catch (err) {
      setEntryResult({ kind: "error", text: (err as Error).message });
    }
  };

  const submitSearch = (event: FormEvent): void => {
    event.preventDefault();
    setExitResult(null);
    findSessions(search);
  };

  const submitExit = async (): Promise<void> => {
    if (selectedId === null) return;
    setExitResult(null);
    try {
      const response = await postJson<ExitResponse>("/api/exit", {
        sessionId: selectedId,
        method,
      });
      setExitResult({
        kind: "success",
        text: `Exit registered. Payment ID: ${response.paymentId}. Fee: ${formatRwf(response.fee)}`,
      });
      findSessions(search);
      loadReference();
    } catch (err) {
      setExitResult({ kind: "error", text: (err as Error).message });
    }
  };

  if (loadError) return <Notice kind="error">{loadError}</Notice>;
  if (!reference) return <p className="text-sm text-muted-foreground">Loading...</p>;

  const noTariffs = reference.vehicleTypes.length === 0;
  const noLots = reference.lots.length === 0;

  return (
    <div className="flex flex-col gap-4">
      <h2 className="border-b border-border pb-3 text-lg font-medium text-foreground">
        Gate
      </h2>

      <div className="grid grid-cols-1 gap-4 lg:grid-cols-2">
        <section className="flex flex-col gap-4 border border-border bg-card p-4">
          <div className="flex items-center gap-2 border-b border-border pb-3">
            <LogIn className="size-4 text-primary" strokeWidth={1.8} />
            <span className="text-xs font-semibold tracking-wider text-muted-foreground uppercase">
              Register entry
            </span>
          </div>

          <form onSubmit={submitEntry} className="flex flex-col gap-4">
            <Input
              id="entry-plate"
              label="Plate number"
              required
              value={plate}
              onValueChange={setPlate}
              autoComplete="off"
            />
            <Select
              id="entry-type"
              label="Vehicle type"
              required
              value={vehicleType}
              onChange={(e) => setVehicleType(e.target.value)}
            >
              <option value="">{noTariffs ? "No tariffs configured" : "Select a type"}</option>
              {reference.vehicleTypes.map((t) => (
                <option key={t.vehicleType} value={t.vehicleType}>
                  {t.vehicleType}
                </option>
              ))}
            </Select>
            <Select
              id="entry-lot"
              label="Parking lot"
              required
              value={lotId}
              onChange={(e) => setLotId(e.target.value)}
            >
              <option value="">{noLots ? "No lots configured" : "Select a lot"}</option>
              {reference.lots.map((lot) => (
                <option key={lot.lotId} value={lot.lotId}>
                  {lot.lotName} ({lot.freeSpaces} free)
                </option>
              ))}
            </Select>
            <Select
              id="entry-attendant"
              label="Attendant"
              value={attendantId}
              onChange={(e) => setAttendantId(e.target.value)}
            >
              <option value="">No attendant</option>
              {reference.attendants.map((a) => (
                <option key={a.attendantId} value={a.attendantId}>
                  {a.fullName}
                </option>
              ))}
            </Select>
            <Button type="submit" className="w-full">
              Register entry
            </Button>
          </form>

          {entryResult ? <Notice kind={entryResult.kind}>{entryResult.text}</Notice> : null}
        </section>

        <section className="flex flex-col gap-4 border border-border bg-card p-4">
          <div className="flex items-center gap-2 border-b border-border pb-3">
            <LogOut className="size-4 text-primary" strokeWidth={1.8} />
            <span className="text-xs font-semibold tracking-wider text-muted-foreground uppercase">
              Register exit
            </span>
          </div>

          <form onSubmit={submitSearch} className="flex items-end gap-2">
            <Input
              id="exit-plate"
              label="Plate number"
              value={search}
              onValueChange={setSearch}
              autoComplete="off"
            />
            <Button type="submit" className="h-11 px-4">
              Find sessions
            </Button>
          </form>

          {sessions !== null ? (
            sessions.length === 0 ? (
              <p className="text-sm text-muted-foreground">No active session found.</p>
            ) : (
              <div className="border border-border">
                {sessions.map((s) => (
                  <button
                    key={s.sessionId}
                    type="button"
                    aria-pressed={selectedId === s.sessionId}
                    onClick={() => setSelectedId(s.sessionId)}
                    className={cn(
                      "flex w-full items-center justify-between gap-4 border-b border-border px-3 py-2.5 text-left text-sm transition-colors last:border-b-0 hover:bg-muted/70",
                      selectedId === s.sessionId ? "bg-muted" : "",
                    )}
                  >
                    <span className="flex min-w-0 flex-col">
                      <span className="font-medium text-foreground">{s.plate}</span>
                      <span className="truncate text-xs text-muted-foreground">
                        {s.lotName} - entered {formatDateTime(s.entryTime)}
                      </span>
                    </span>
                    <span className="text-right text-muted-foreground tabular-nums">
                      {formatRwf(s.quotedFee)}
                    </span>
                  </button>
                ))}
              </div>
            )
          ) : null}

          <Select
            id="exit-method"
            label="Payment method"
            value={method}
            onChange={(e) => setMethod(e.target.value)}
          >
            <option value="CASH">Cash</option>
            <option value="MOMO">MoMo</option>
          </Select>
          <Button
            type="button"
            className="w-full"
            disabled={selectedId === null}
            onClick={submitExit}
          >
            Register exit
          </Button>
          {selectedId === null ? (
            <p className="text-xs text-muted-foreground">
              Select an active session above to enable Register exit.
            </p>
          ) : null}

          {exitResult ? <Notice kind={exitResult.kind}>{exitResult.text}</Notice> : null}
        </section>
      </div>
    </div>
  );
}
