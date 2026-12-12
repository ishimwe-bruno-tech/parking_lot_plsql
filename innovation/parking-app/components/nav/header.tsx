import { ChevronDown } from "lucide-react";

export const Header = () => {
  return (
    <header className="sticky top-0 z-30 flex h-16 shrink-0 items-center justify-between gap-3 border-b border-border bg-card px-4 lg:px-6">
      <div className="flex min-w-0 items-center gap-3" />
      <div className="flex items-center gap-0.5">
        <div className="relative">
          <div className="flex items-center justify-center gap-2">
            <img
              src="/avatar.png"
              alt="Manager Avatar"
              className="size-8 rounded-full border border-border bg-muted object-cover"
            />
            <span className="hidden text-sm font-medium sm:inline">USER</span>
            <ChevronDown
              className="size-4 text-muted-foreground"
              strokeWidth={1.8}
            />
          </div>
        </div>
      </div>
    </header>
  );
};
