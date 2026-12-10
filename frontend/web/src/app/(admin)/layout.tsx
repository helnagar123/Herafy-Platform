import type * as React from "react";
import { DashboardShell } from "@/components/layouts/dashboard-shell";
import { AuthGuard } from "@/features/authentication";

export default function AdminLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <AuthGuard allowedRole="Administrator">
      <DashboardShell role="Administrator">{children}</DashboardShell>
    </AuthGuard>
  );
}
