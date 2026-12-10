/**
 * Centralized API endpoint registry.
 *
 * IMPORTANT: Authentication endpoints below are PROVISIONAL PLACEHOLDERS for
 * mocked HTTP boundaries and integration scaffolding only. Replace with the
 * finalized paths published by the Herafy Backend team before live integration.
 */
export const API_ENDPOINTS = {
  AUTH: {
    REGISTER: "/api/v1/auth/register",
    VERIFY_OTP: "/api/v1/auth/verify-otp",
    RESEND_OTP: "/api/v1/auth/resend-otp",
    LOGIN: "/api/v1/auth/login",
    ADMIN_LOGIN: "/api/v1/auth/admin/login",
    REFRESH: "/api/v1/auth/refresh",
    LOGOUT: "/api/v1/auth/logout",
    ME: "/api/v1/auth/me",
    FORGOT_PASSWORD: "/api/v1/auth/forgot-password",
    VERIFY_RESET_OTP: "/api/v1/auth/forgot-password/verify-otp",
    RESET_PASSWORD: "/api/v1/auth/reset-password",
  },
} as const;
