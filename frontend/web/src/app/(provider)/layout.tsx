import type * as React from "react";
import { DashboardShell } from "@/components/layouts/dashboard-shell";
import { AuthGuard } from "@/features/authentication";

export default function ProviderLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <AuthGuard allowedRole="ServiceProvider">
      <DashboardShell role="ServiceProvider">{children}</DashboardShell>
    </AuthGuard>
  );
}
