import type { ReactNode, SelectHTMLAttributes } from "react";
import { cn } from "@/lib/cn";
import { Typography } from "./typography";

interface Props extends Omit<SelectHTMLAttributes<HTMLSelectElement>, "id"> {
  id: string;
  label: string;
  children: ReactNode;
}

export const Select = ({ id, label, required, className, children, ...props }: Props) => {
  return (
    <label htmlFor={id} className="flex w-full flex-col gap-1">
      <Typography weight="medium" color="gray_900">
        {label}
        {required ? <span> *</span> : null}
      </Typography>
      <select
        id={id}
        required={required}
        className={cn(
          "h-11 w-full bg-background px-[14px] text-[16px] text-foreground outline-none",
          className,
        )}
        {...props}
      >
        {children}
      </select>
    </label>
  );
};
