import type { Metadata } from "next";
import { IBM_Plex_Sans_Arabic, Tajawal } from "next/font/google";
import { APP_CONFIG } from "@/config/app.config";
import { cn } from "@/lib/utils";
import { AppProviders } from "@/providers/app-providers";
import "./globals.css";

const ibmPlexArabic = IBM_Plex_Sans_Arabic({
  subsets: ["arabic", "latin"],
  weight: ["400", "500", "600", "700"],
  variable: "--font-ibm-plex-arabic",
  display: "swap",
});

const tajawal = Tajawal({
  subsets: ["arabic", "latin"],
  weight: ["500", "700", "800"],
  variable: "--font-tajawal",
  display: "swap",
});

export const metadata: Metadata = {
  title: {
    default: `${APP_CONFIG.appName} | منصة خدمات التشطيب والحرفيين`,
    template: `%s | ${APP_CONFIG.appName}`,
  },
  description: APP_CONFIG.appDescription,
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="ar"
      dir="rtl"
      className={cn(
        "h-full antialiased",
        ibmPlexArabic.variable,
        tajawal.variable,
      )}
    >
      <body className="min-h-full bg-background font-sans text-text-primary flex flex-col">
        <AppProviders>{children}</AppProviders>
      </body>
    </html>
  );
}
