const numberFormat = new Intl.NumberFormat("en-US");

export const formatNumber = (value: number): string => numberFormat.format(value);

export const formatRwf = (value: number | null | undefined): string =>
  value === null || value === undefined ? "-" : `${numberFormat.format(value)} RWF`;

export const formatDateTime = (iso: string | null): string =>
  iso
    ? new Date(iso).toLocaleString("en-GB", {
        dateStyle: "medium",
        timeStyle: "short",
      })
    : "-";

export const statusLabel = (status: string): string =>
  status === "ACTIVE" ? "Active" : status === "COMPLETED" ? "Completed" : status;
