import { Bell } from "lucide-react";
import { EmptyState } from "@/components/empty-state";

export default function AlertsPage() {
  return (
    <EmptyState
      icon={Bell}
      title="Alerts"
      text="Occupancy and long-stay alerts will appear here."
    />
  );
}
