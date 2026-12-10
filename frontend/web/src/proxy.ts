import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";
import { APP_CONFIG, ROUTES } from "@/config/app.config";
import {
  getDashboardRouteForRole,
  getLoginRouteForPathname,
  getRequiredRoleForPathname,
  isAuthEntryPathname,
} from "@/features/authentication/services/route-helpers";
import type { UserRole } from "@/types/common.types";

const VALID_ROLES = new Set<UserRole>([
  "Client",
  "ServiceProvider",
  "Administrator",
]);

function readSessionRoleCookie(request: NextRequest): UserRole | null {
  const raw = request.cookies.get(APP_CONFIG.sessionCookieName)?.value;
  if (!raw) return null;
  const decoded = decodeURIComponent(raw) as UserRole;
  return VALID_ROLES.has(decoded) ? decoded : null;
}

/**
 * Next.js 16 Proxy for optimistic route protection & role-based redirects.
 * Authoritative JWT authentication and authorization remain Backend-enforced.
 */
export function proxy(request: NextRequest) {
  const { pathname } = request.nextUrl;
  const sessionRole = readSessionRoleCookie(request);
  const requiredRole = getRequiredRoleForPathname(pathname);

  if (requiredRole) {
    if (!sessionRole) {
      const loginUrl = new URL(getLoginRouteForPathname(pathname), request.url);
      loginUrl.searchParams.set("redirect", pathname);
      return NextResponse.redirect(loginUrl);
    }

    if (sessionRole !== requiredRole) {
      return NextResponse.redirect(new URL(ROUTES.UNAUTHORIZED, request.url));
    }

    return NextResponse.next();
  }

  if (sessionRole && isAuthEntryPathname(pathname)) {
    return NextResponse.redirect(
      new URL(getDashboardRouteForRole(sessionRole), request.url),
    );
  }

  return NextResponse.next();
}

export const config = {
  matcher: [
    "/((?!api|_next/static|_next/image|favicon.ico|.*\\.(?:svg|png|jpg|jpeg|gif|webp|ico)$).*)",
  ],
};
