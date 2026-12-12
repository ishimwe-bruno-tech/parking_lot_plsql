interface Props {
  label: string;
  value: string;
  hint?: string;
}

export const KpiCard = ({ label, value, hint }: Props) => {
  return (
    <div className="flex flex-col gap-1 rounded-md border border-border bg-card p-4">
      <p className="text-sm text-muted-foreground">{label}</p>
      <p className="text-2xl font-normal tracking-tight text-foreground tabular-nums">
        {value}
      </p>
      {hint ? <p className="text-xs text-muted-foreground">{hint}</p> : null}
    </div>
  );
};
