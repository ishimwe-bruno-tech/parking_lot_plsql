import type { ReactNode } from "react";
import { CircleCheck, CircleAlert } from "lucide-react";

interface Props {
  kind: "success" | "error";
  children: ReactNode;
}

export const Notice = ({ kind, children }: Props) => {
  const Icon = kind === "success" ? CircleCheck : CircleAlert;
  return (
    <div
      role={kind === "error" ? "alert" : "status"}
      className="flex items-start gap-2 border border-border bg-card px-3 py-2 text-sm"
    >
      <Icon
        className={
          kind === "success"
            ? "mt-0.5 size-4 shrink-0 text-primary"
            : "mt-0.5 size-4 shrink-0 text-muted-foreground"
        }
        strokeWidth={1.8}
      />
      <span className="text-foreground">{children}</span>
    </div>
  );
};
