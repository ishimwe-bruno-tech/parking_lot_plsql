"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import {
  ArrowRightLeft,
  Bell,
  Car,
  LayoutDashboard,
  ScrollText,
  SquareParking,
  type LucideIcon,
} from "lucide-react";
import { cn } from "@/lib/cn";

interface NavItem {
  title: string;
  url: string;
  icon: LucideIcon;
}

const navData: NavItem[] = [
  { title: "Dashboard", url: "/", icon: LayoutDashboard },
  { title: "Gate", url: "/gate", icon: ArrowRightLeft },
  { title: "Sessions", url: "/sessions", icon: Car },
  { title: "Lots", url: "/lots", icon: SquareParking },
  { title: "Alerts", url: "/alerts", icon: Bell },
  { title: "Audit log", url: "/audit", icon: ScrollText },
];

export const NavElements = () => {
  const pathname: string = usePathname();
  return (
    <div className="relative flex w-full min-w-0 flex-col p-2">
      <div className="flex h-8 shrink-0 items-center px-2 text-xs font-medium text-muted-foreground">
        Navigation
      </div>
      <ul className="flex w-full min-w-0 flex-col gap-0.5 text-sm">
        {navData.map((item) => {
          const Icon = item.icon;
          return (
            <li key={item.title} className="relative">
              <Link
                href={item.url}
                data-active={pathname === item.url}
                className={cn(
                  "flex w-full items-center gap-2 overflow-hidden p-2 text-left text-sm outline-none hover:bg-muted hover:text-foreground [&_svg]:size-4 [&_svg]:shrink-0",
                  "relative h-10 hover:bg-muted/60 data-[active=true]:bg-primary/15 data-[active=true]:font-medium data-[active=true]:text-primary data-[active=true]:before:absolute data-[active=true]:before:inset-y-0 data-[active=true]:before:left-0 data-[active=true]:before:w-0.5 data-[active=true]:before:bg-primary",
                )}
              >
                <Icon strokeWidth={1.8} />
                <span>{item.title}</span>
              </Link>
            </li>
          );
        })}
      </ul>
    </div>
  );
};

