import type { HTMLAttributes } from "react";
import { cn } from "@/lib/cn";

interface Props extends HTMLAttributes<HTMLDivElement> {
  value?: number;
}

export const Progress = ({ className, value = 0, ...props }: Props) => {
  const clampedValue: number = Math.min(100, Math.max(0, value));
  return (
    <div
      data-slot="progress"
      className={cn("flex w-full flex-col gap-3", className)}
      {...props}
    >
      <div
        data-slot="progress-track"
        className="relative flex h-1 w-full overflow-hidden bg-muted"
      >
        <div
          data-slot="progress-indicator"
          className="h-full bg-primary transition-all"
          style={{ width: `${clampedValue}%` }}
        />
      </div>
    </div>
  );
};
