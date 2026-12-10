"use client";

import * as React from "react";
import { usePathname } from "next/navigation";
import { ShieldCheck } from "lucide-react";
import { HerafyLogo } from "@/components/shared/herafy-logo";
import { Badge } from "@/components/ui/badge";
import { Card } from "@/components/ui/card";

interface AuthShellProps {
  children: React.ReactNode;
  variant?: "default" | "admin";
}

export function AuthShell({ children, variant = "default" }: AuthShellProps) {
  const pathname = usePathname();

  return (
    <div className="flex min-h-screen flex-col items-center justify-center bg-background px-4 py-8 sm:py-12">
      <header className="mb-6 flex flex-col items-center gap-2">
        <HerafyLogo size="lg" />
        {variant === "admin" && (
          <Badge variant="primary" className="gap-1.5 px-3 py-1">
            <ShieldCheck className="h-3.5 w-3.5" aria-hidden="true" />
            <span>بوابة الإدارة المعتمدة</span>
          </Badge>
        )}
      </header>

      <main className="w-full max-w-[460px]">
        <Card
          key={pathname}
          className="animate-herafy-card-enter p-6 sm:p-8"
        >
          {children}
        </Card>
      </main>
    </div>
  );
}
