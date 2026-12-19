import type { Metadata } from "next";
import type { ReactNode } from "react";
import "./globals.css";

export const metadata: Metadata = {
  title: "EgyLancer | إيجى لانسر",
  description: "سوق عمل حر عادل يربط العملاء بالمواهب المصرية — نموذج تفاعلي تجريبي.",
  applicationName: "EgyLancer",
};

export default function RootLayout({ children }: Readonly<{ children: ReactNode }>) {
  return <html lang="ar" dir="rtl"><body>{children}</body></html>;
}
