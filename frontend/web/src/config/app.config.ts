/**
 * Global application configuration and approved route registry.
 */

export const ROUTES = {
  PUBLIC_HOME: "/",
  LOGIN: "/login",
  REGISTER: "/register",
  VERIFY_OTP: "/verify-otp",
  FORGOT_PASSWORD: "/forgot-password",
  ADMIN_LOGIN: "/admin/login",
  CLIENT_DASHBOARD: "/client/dashboard",
  PROVIDER_DASHBOARD: "/provider/dashboard",
  ADMIN_DASHBOARD: "/admin/dashboard",
  UNAUTHORIZED: "/unauthorized",
} as const;

export const APP_CONFIG = {
  appName: "حرفي",
  appNameEn: "Herafy",
  appDescription: "منصة حرفي لربط العملاء بمقدمي خدمات التشطيب والحرفيين",
  apiBaseUrl: process.env.NEXT_PUBLIC_API_BASE_URL ?? "",
  requestTimeoutMs: 30_000,
  /**
   * Lightweight session marker cookie name used by Next.js proxy.ts for
   * optimistic redirects. Authoritative JWT validation remains Backend-owned.
   */
  sessionCookieName: "herafy_session_role",
} as const;
