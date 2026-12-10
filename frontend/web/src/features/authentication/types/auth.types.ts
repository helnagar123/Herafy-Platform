import type { ProviderType, UserRole } from "@/types/common.types";

/**
 * Mutually exclusive registration roles available on the public registration page.
 * Administrators cannot self-register.
 */
export type RegisterableRole = Extract<UserRole, "Client" | "ServiceProvider">;

export type OtpPurpose = "registration" | "password_reset";

export interface AuthUser {
  id: string;
  phoneNumber: string;
  fullName?: string;
  role: UserRole;
  providerType?: ProviderType;
  isPhoneVerified: boolean;
}

/**
 * JWT session payload managed through the session adapter.
 * Exact token delivery (cookie vs JSON body) remains coordinated with Backend.
 */
export interface JwtTokens {
  accessToken: string;
  refreshToken?: string;
  expiresAt?: string;
}

export type AuthStatus = "loading" | "authenticated" | "unauthenticated";

/**
 * PROVISIONAL CONTRACT SHAPES — pending finalized Backend DTOs.
 * Kept isolated here so Backend contract updates require minimal mapping changes.
 */
export interface RegisterRequestDto {
  role: RegisterableRole;
  phoneNumber: string;
  password: string;
  confirmPassword: string;
}

export interface RegisterResponseDto {
  userId?: string;
  phoneNumber: string;
  requiresOtpVerification: boolean;
  resendCooldownSeconds?: number;
  message?: string;
}

export interface VerifyOtpRequestDto {
  phoneNumber: string;
  code: string;
  purpose: OtpPurpose;
}

export interface VerifyOtpResponseDto {
  verified: boolean;
  accessToken?: string;
  refreshToken?: string;
  expiresAt?: string;
  user?: AuthUser;
  resetToken?: string;
  message?: string;
}

export interface ResendOtpRequestDto {
  phoneNumber: string;
  purpose: OtpPurpose;
}

export interface ResendOtpResponseDto {
  sent: boolean;
  resendCooldownSeconds?: number;
  message?: string;
}

export interface LoginRequestDto {
  phoneNumber: string;
  password: string;
  rememberMe: boolean;
}

export interface AdminLoginRequestDto {
  identifier: string;
  password: string;
}

export interface LoginResponseDto {
  accessToken: string;
  refreshToken?: string;
  expiresAt?: string;
  user: AuthUser;
}

export interface ForgotPasswordRequestDto {
  phoneNumber: string;
}

export interface ForgotPasswordResponseDto {
  sent: boolean;
  phoneNumber: string;
  resendCooldownSeconds?: number;
  message?: string;
}

export interface ResetPasswordRequestDto {
  phoneNumber: string;
  resetToken?: string;
  otpCode?: string;
  newPassword: string;
  confirmNewPassword: string;
}

export interface ResetPasswordResponseDto {
  reset: boolean;
  message?: string;
}

export interface RefreshTokenResponseDto {
  accessToken: string;
  refreshToken?: string;
  expiresAt?: string;
}
