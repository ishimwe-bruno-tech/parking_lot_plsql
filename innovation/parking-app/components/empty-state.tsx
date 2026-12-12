import type { LucideIcon } from "lucide-react";

interface Props {
  icon: LucideIcon;
  title: string;
  text: string;
}

export const EmptyState = ({ icon: Icon, title, text }: Props) => {
  return (
    <div className="flex min-h-[calc(100vh-14rem)] flex-col items-center justify-center gap-3 text-center">
      <Icon className="size-24 text-muted-foreground" strokeWidth={1.2} />
      <div className="flex flex-col gap-1">
        <h3 className="text-lg font-medium text-foreground">{title}</h3>
        <p className="text-sm text-muted-foreground">{text}</p>
      </div>
    </div>
  );
};
