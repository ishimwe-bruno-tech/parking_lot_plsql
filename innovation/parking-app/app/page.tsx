import { LayoutDashboard } from "lucide-react";
import { EmptyState } from "@/components/empty-state";

export default function DashboardPage() {
  return (
    <EmptyState
      icon={LayoutDashboard}
      title="Dashboard"
      text="Revenue and occupancy figures will appear here."
    />
  );
}
