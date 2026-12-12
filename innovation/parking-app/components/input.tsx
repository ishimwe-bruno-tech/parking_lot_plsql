"use client";

import type { ChangeEvent, InputHTMLAttributes, ReactNode } from "react";
import { Search } from "lucide-react";
import { cn } from "@/lib/cn";
import { Typography } from "./typography";

interface Props extends Omit<InputHTMLAttributes<HTMLInputElement>, "id"> {
  id?: string;
  label?: string;
  prefixSlot?: ReactNode;
  onValueChange?: (value: string) => void;
}

export const Input = ({
  id,
  label,
  prefixSlot,
  className,
  required,
  onValueChange,
  onChange,
  ...props
}: Props) => {
  const handleChange = (event: ChangeEvent<HTMLInputElement>): void => {
    onChange?.(event);
    onValueChange?.(event.target.value);
  };
  return (
    <label htmlFor={id} className="flex w-full flex-col gap-1">
      {label ? (
        <Typography weight="medium" color="gray_900">
          {label}
          {required ? <span> *</span> : null}
        </Typography>
      ) : null}
      <span
        className={cn(
          "flex w-full items-center bg-background",
          prefixSlot ? "border border-border" : "",
        )}
      >
        {prefixSlot ? (
          <span className="border-r border-border px-2 py-2 text-sm">
            {prefixSlot}
          </span>
        ) : null}
        <input
          id={id}
          required={required}
          className={cn(
            "h-11 w-full px-[14px] py-[10px] text-[16px] text-foreground outline-none placeholder:font-light placeholder:text-muted-foreground",
            className,
          )}
          onChange={handleChange}
          {...props}
        />
      </span>
    </label>
  );
};

export const SearchInput = (props: Props) => {
  return (
    <Input
      id="search"
      type="search"
      placeholder="Search.."
      prefixSlot={
        <Search className="size-4 text-muted-foreground" strokeWidth={1.8} />
      }
      {...props}
    />
  );
};
