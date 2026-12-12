import { SquareParking } from "lucide-react";
import { EmptyState } from "@/components/empty-state";

export default function LotsPage() {
  return (
    <EmptyState
      icon={SquareParking}
      title="Lots"
      text="Parking lots and their occupancy will appear here."
    />
  );
}
