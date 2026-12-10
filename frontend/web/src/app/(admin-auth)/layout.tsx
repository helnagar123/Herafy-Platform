import type * as React from "react";
import { AuthShell } from "@/components/layouts/auth-shell";

export default function AdminAuthLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return <AuthShell variant="admin">{children}</AuthShell>;
}
