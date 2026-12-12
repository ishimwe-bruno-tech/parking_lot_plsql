import Link from "next/link";
import { SquareParking } from "lucide-react";

export const Logo = () => {
  return (
    <Link
      href="/"
      className="flex items-center gap-3 select-none focus-visible:outline-none"
    >
      <SquareParking className="size-8 text-primary" strokeWidth={1.8} />
      <span className="text-lg leading-none font-bold tracking-tight text-foreground">
        Parking Lot
      </span>
    </Link>
  );
};
