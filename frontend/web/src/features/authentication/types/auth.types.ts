import type { ProviderType, UserRole } from "@/types/common.types";

/**
 * Mutually exclusive registration roles available on the public registration page.
 * Administrators cannot self-register.
 */
export type RegisterableRole = Extract<UserRole, "Client" | "ServiceProvider">;

export type BackendRoleName = "Customer" | "Craftsman" | "Admin";
export type BackendRegisterableRole = "Customer" | "Craftsman";

export type OtpPurpose = "registration" | "password_reset";

export interface AuthUser {
  id: string;
  email: string;
  fullName: string;
  phoneNumber?: string;
  role: UserRole;
  providerType?: ProviderType;
  isEmailConfirmed: boolean;
}

export interface JwtTokens {
  accessToken: string;
  expiresAt?: string;
}

export type AuthStatus = "loading" | "authenticated" | "unauthenticated";

/**
 * Backend DTOs aligned with Herafy.Application.Modules.Auth.DTOs
 */
export interface RegisterRequestDto {
  fullName: string;
  email: string;
  phoneNumber: string;
  password: string;
  role: BackendRegisterableRole;
}

export interface RegisterResponseDto {
  message: string;
  email: string;
}

export interface ConfirmEmailRequestDto {
  email: string;
  code: string;
}

export interface ConfirmEmailResponseDto {
  message: string;
}

export interface ResendConfirmationRequestDto {
  email: string;
}

export interface ResendConfirmationResponseDto {
  message: string;
  email: string;
}

export interface LoginRequestDto {
  email: string;
  password: string;
}

export interface BackendAuthResponseDto {
  token: string;
  expiresAt: string;
  userId: string;
  fullName: string;
  email: string;
  roles: string[];
}

export interface CurrentUserResponseDto {
  userId: string;
  fullName: string;
  email: string;
  roles: string[];
}

export interface ForgotPasswordRequestDto {
  email: string;
}

export interface ForgotPasswordResponseDto {
  message: string;
}

export interface VerifyResetCodeRequestDto {
  email: string;
  code: string;
}

export interface VerifyResetCodeResponseDto {
  message: string;
}

export interface ResetPasswordRequestDto {
  email: string;
  code: string;
  newPassword: string;
  confirmPassword: string;
}

export interface ResetPasswordResponseDto {
  message: string;
}
