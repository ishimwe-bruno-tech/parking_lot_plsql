"use client";

import { useEffect, useState } from "react";
import { ShieldAlert, ShieldCheck } from "lucide-react";
import type { RuleStatus } from "@/lib/types";

export const RuleBanner = () => {
  const [status, setStatus] = useState<RuleStatus | null>(null);
  const [failed, setFailed] = useState<boolean>(false);

  useEffect(() => {
    fetch("/api/rule-status")
      .then((res) => (res.ok ? res.json() : Promise.reject(new Error("failed"))))
      .then((data: RuleStatus) => setStatus(data))
      .catch(() => setFailed(true));
  }, []);

  if (!status && !failed) return null;

  const allowed = status?.allowed === true;
  const Icon = allowed ? ShieldCheck : ShieldAlert;
  const text = failed
    ? "Rule status is unavailable. Check the database connection."
    : allowed
      ? "Changes are allowed today."
      : (status?.reason ?? "Changes are not allowed today.");

  return (
    <div
      role="status"
      className="mb-4 flex items-center gap-2 border border-border bg-card px-3 py-2 text-sm"
    >
      <Icon
        className={allowed ? "size-4 text-primary" : "size-4 text-muted-foreground"}
        strokeWidth={1.8}
      />
      <span className={allowed ? "text-foreground" : "text-muted-foreground"}>
        {text}
      </span>
    </div>
  );
};
