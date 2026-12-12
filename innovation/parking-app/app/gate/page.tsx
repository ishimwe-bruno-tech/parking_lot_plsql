import { ArrowRightLeft } from "lucide-react";
import { EmptyState } from "@/components/empty-state";

export default function GatePage() {
  return (
    <EmptyState
      icon={ArrowRightLeft}
      title="Gate"
      text="Register vehicle entry and exit here."
    />
  );
}
