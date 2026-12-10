"use client";

import * as React from "react";
import { usePathname, useRouter } from "next/navigation";
import { Loader2 } from "lucide-react";
import { ROUTES } from "@/config/app.config";
import type { UserRole } from "@/types/common.types";
import { useAuth } from "../context/auth-context";
import {
  getDashboardRouteForRole,
  getLoginRouteForPathname,
} from "../services/route-helpers";

interface AuthGuardProps {
  allowedRole: UserRole;
  children: React.ReactNode;
}

export function AuthGuard({ allowedRole, children }: AuthGuardProps) {
  const router = useRouter();
  const pathname = usePathname();
  const { status, user } = useAuth();

  React.useEffect(() => {
    if (status === "loading") return;

    if (status === "unauthenticated" || !user) {
      const loginPath = getLoginRouteForPathname(pathname);
      router.replace(`${loginPath}?redirect=${encodeURIComponent(pathname)}`);
      return;
    }

    if (user.role !== allowedRole) {
      router.replace(ROUTES.UNAUTHORIZED);
    }
  }, [status, user, allowedRole, pathname, router]);

  if (status === "loading" || !user || user.role !== allowedRole) {
    return (
      <div
        className="flex min-h-[60vh] flex-col items-center justify-center gap-3 text-text-secondary"
        role="status"
        aria-live="polite"
      >
        <Loader2 className="h-6 w-6 animate-spin text-primary" aria-hidden="true" />
        <p className="text-sm font-medium">جاري التحقق من صلاحيات الجلسة...</p>
      </div>
    );
  }

  return <>{children}</>;
}

export function GuestOnlyGuard({ children }: { children: React.ReactNode }) {
  const router = useRouter();
  const { status, user } = useAuth();

  React.useEffect(() => {
    if (status === "authenticated" && user) {
      router.replace(getDashboardRouteForRole(user.role));
    }
  }, [status, user, router]);

  if (status === "authenticated" && user) {
    return (
      <div
        className="flex min-h-[220px] flex-col items-center justify-center gap-3 text-text-secondary"
        role="status"
        aria-live="polite"
      >
        <Loader2 className="h-5 w-5 animate-spin text-primary" aria-hidden="true" />
        <p className="text-sm">جاري توجيهك إلى لوحة التحكم...</p>
      </div>
    );
  }

  return <>{children}</>;
}
