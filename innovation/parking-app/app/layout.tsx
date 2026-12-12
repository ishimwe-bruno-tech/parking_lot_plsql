import type { Metadata } from "next";
import { DM_Sans } from "next/font/google";
import "./globals.css";
import { Header } from "@/components/nav/header";
import { Sidebar } from "@/components/nav/sidebar";
import { RuleBanner } from "@/components/rule-banner";

const dmSans = DM_Sans({
  subsets: ["latin"],
  variable: "--font-dm-sans",
  display: "swap",
});

export const metadata: Metadata = {
  title: "Parking Lot",
  description: "Parking Lot Entry, Fee and Occupancy System",
  icons: { icon: "/favicon.svg" },
};

export const dynamic = "force-dynamic";

export default function RootLayout({
  children,
}: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en" className={dmSans.variable} style={{ colorScheme: "dark" }}>
      <body>
        <div className="flex min-h-svh w-full bg-background">
          <Sidebar />
          <div className="flex min-w-0 flex-1 flex-col bg-background">
            <Header />
            <main className="mx-auto w-full max-w-[1344px] flex-1 bg-muted/50 px-2 py-6 sm:px-6 lg:px-8 lg:py-8">
              <RuleBanner />
              {children}
            </main>
          </div>
        </div>
      </body>
    </html>
  );
}
