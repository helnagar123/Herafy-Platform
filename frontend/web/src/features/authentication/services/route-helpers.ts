import { ROUTES } from "@/config/app.config";
import type { UserRole } from "@/types/common.types";

export function getDashboardRouteForRole(role: UserRole): string {
  switch (role) {
    case "Client":
      return ROUTES.CLIENT_DASHBOARD;
    case "ServiceProvider":
      return ROUTES.PROVIDER_DASHBOARD;
    case "Administrator":
      return ROUTES.ADMIN_DASHBOARD;
  }
}

export function getLoginRouteForRole(role?: UserRole | null): string {
  return role === "Administrator" ? ROUTES.ADMIN_LOGIN : ROUTES.LOGIN;
}

export function getRequiredRoleForPathname(
  pathname: string,
): UserRole | null {
  if (pathname === "/client" || pathname.startsWith("/client/")) {
    return "Client";
  }
  if (pathname === "/provider" || pathname.startsWith("/provider/")) {
    return "ServiceProvider";
  }
  if (
    pathname !== ROUTES.ADMIN_LOGIN &&
    (pathname === "/admin" || pathname.startsWith("/admin/"))
  ) {
    return "Administrator";
  }
  return null;
}

export function getLoginRouteForPathname(pathname: string): string {
  if (
    pathname !== ROUTES.ADMIN_LOGIN &&
    (pathname === "/admin" || pathname.startsWith("/admin/"))
  ) {
    return ROUTES.ADMIN_LOGIN;
  }
  return ROUTES.LOGIN;
}

export function isAuthEntryPathname(pathname: string): boolean {
  return (
    pathname === ROUTES.LOGIN ||
    pathname === ROUTES.REGISTER ||
    pathname === ROUTES.VERIFY_OTP ||
    pathname === ROUTES.FORGOT_PASSWORD ||
    pathname === ROUTES.ADMIN_LOGIN
  );
}

export function getRoleLabelAr(role: UserRole): string {
  switch (role) {
    case "Client":
      return "عميل";
    case "ServiceProvider":
      return "مقدم خدمة";
    case "Administrator":
      return "مدير النظام";
  }
}
