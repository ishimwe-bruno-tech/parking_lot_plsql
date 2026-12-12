import { Car } from "lucide-react";
import { EmptyState } from "@/components/empty-state";

export default function SessionsPage() {
  return (
    <EmptyState
      icon={Car}
      title="Sessions"
      text="Active and recent parking sessions will appear here."
    />
  );
}
