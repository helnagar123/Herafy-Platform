/**
 * Centralized API endpoint registry aligned with Herafy.API controllers.
 */
export const API_ENDPOINTS = {
  AUTH: {
    REGISTER: "/api/auth/register",
    CONFIRM_EMAIL: "/api/auth/confirm-email",
    RESEND_CONFIRMATION: "/api/auth/resend-confirmation",
    LOGIN: "/api/auth/login",
    ME: "/api/auth/me",
    FORGOT_PASSWORD: "/api/auth/forgot-password",
    VERIFY_RESET_CODE: "/api/auth/verify-reset-code",
    RESET_PASSWORD: "/api/auth/reset-password",
  },
} as const;
