"use client";

import { type FormEvent, useCallback, useEffect, useState } from "react";
import { Plus, SquareParking } from "lucide-react";
import { Button } from "@/components/button";
import { EmptyState } from "@/components/empty-state";
import { Input } from "@/components/input";
import { Notice } from "@/components/notice";
import { Progress } from "@/components/progress";
import { getJson, postJson } from "@/lib/api";
import { cn } from "@/lib/cn";
import type { Lot, NewLotResponse } from "@/lib/types";

const COLUMNS =
  "grid grid-cols-[minmax(0,1.2fr)_minmax(0,1.2fr)_6rem_6rem_6rem_9rem] items-center gap-4";

export default function LotsPage() {
  const [lots, setLots] = useState<Lot[] | null>(null);
  const [loadError, setLoadError] = useState<string | null>(null);

  const [name, setName] = useState("");
  const [location, setLocation] = useState("");
  const [capacity, setCapacity] = useState("");
  const [result, setResult] = useState<{ kind: "success" | "error"; text: string } | null>(null);

  const load = useCallback(() => {
    getJson<Lot[]>("/api/lots")
      .then(setLots)
      .catch((err: Error) => setLoadError(err.message));
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  const submit = async (event: FormEvent): Promise<void> => {
    event.preventDefault();
    setResult(null);
    try {
      const response = await postJson<NewLotResponse>("/api/lots", {
        name,
        location,
        capacity: Number(capacity),
      });
      setResult({ kind: "success", text: `Lot created. Lot ID: ${response.lotId}` });
      setName("");
      setLocation("");
      setCapacity("");
      load();
    } catch (err) {
      setResult({ kind: "error", text: (err as Error).message });
    }
  };

  if (loadError) return <Notice kind="error">{loadError}</Notice>;
  if (!lots) return <p className="text-sm text-muted-foreground">Loading...</p>;

  return (
    <div className="flex flex-col gap-4">
      <h2 className="border-b border-border pb-3 text-lg font-medium text-foreground">
        Lots
      </h2>

      <div className="flex flex-col gap-4 lg:flex-row lg:items-start">
        <div className="min-w-0 flex-1 overflow-x-auto border border-border">
          <div className="min-w-[680px]">
            <div
              className={cn(
                COLUMNS,
                "border-b border-border px-3 py-2 text-xs font-medium text-muted-foreground",
              )}
            >
              <span>Name</span>
              <span>Location</span>
              <span className="text-right">Capacity</span>
              <span className="text-right">Occupied</span>
              <span className="text-right">Free</span>
              <span>Occupancy</span>
            </div>
            {lots.length === 0 ? (
              <EmptyState
                icon={SquareParking}
                title="Lots"
                text="No parking lots yet. Create the first one."
              />
            ) : (
              lots.map((lot) => (
                <div
                  key={lot.lotId}
                  className={cn(COLUMNS, "border-b border-border px-3 py-2.5 text-sm")}
                >
                  <span className="truncate font-medium">{lot.lotName}</span>
                  <span className="truncate text-muted-foreground">{lot.location}</span>
                  <span className="text-right tabular-nums">{lot.capacity}</span>
                  <span className="text-right tabular-nums">{lot.occupiedSpaces}</span>
                  <span className="text-right tabular-nums">{lot.freeSpaces}</span>
                  <Progress value={(lot.occupiedSpaces / lot.capacity) * 100} />
                </div>
              ))
            )}
          </div>
        </div>

        <aside className="flex w-full shrink-0 flex-col gap-4 border border-border bg-card p-4 lg:w-72">
          <div className="flex items-center gap-2 border-b border-border pb-3">
            <Plus className="size-4 text-primary" strokeWidth={1.8} />
            <span className="text-xs font-semibold tracking-wider text-muted-foreground uppercase">
              New lot
            </span>
          </div>
          <form onSubmit={submit} className="flex flex-col gap-4">
            <Input
              id="lot-name"
              label="Name"
              required
              value={name}
              onValueChange={setName}
              autoComplete="off"
            />
            <Input
              id="lot-location"
              label="Location"
              required
              value={location}
              onValueChange={setLocation}
              autoComplete="off"
            />
            <Input
              id="lot-capacity"
              label="Capacity"
              required
              type="number"
              min={1}
              step={1}
              value={capacity}
              onValueChange={setCapacity}
            />
            <Button type="submit" className="w-full">
              Create lot
            </Button>
          </form>
          {result ? <Notice kind={result.kind}>{result.text}</Notice> : null}
        </aside>
      </div>
    </div>
  );
}
