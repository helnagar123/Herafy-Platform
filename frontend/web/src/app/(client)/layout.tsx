import type * as React from "react";
import { DashboardShell } from "@/components/layouts/dashboard-shell";
import { AuthGuard } from "@/features/authentication";

export default function ClientLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <AuthGuard allowedRole="Client">
      <DashboardShell role="Client">{children}</DashboardShell>
    </AuthGuard>
  );
}
