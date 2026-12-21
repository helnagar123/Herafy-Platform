import type * as React from "react";
import { AuthShell } from "@/components/layouts/auth-shell";

export default function AuthLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return <AuthShell variant="default">{children}</AuthShell>;
}
