import { apiClient } from "@/lib/api/api-client";
import { API_ENDPOINTS } from "@/lib/api/api-endpoints";
import type {
  AdminLoginRequestDto,
  AuthUser,
  ForgotPasswordRequestDto,
  ForgotPasswordResponseDto,
  LoginRequestDto,
  LoginResponseDto,
  RefreshTokenResponseDto,
  RegisterRequestDto,
  RegisterResponseDto,
  ResendOtpRequestDto,
  ResendOtpResponseDto,
  ResetPasswordRequestDto,
  ResetPasswordResponseDto,
  VerifyOtpRequestDto,
  VerifyOtpResponseDto,
} from "../types/auth.types";

/**
 * Pure authentication API service adapter.
 * Requests go through apiClient so HTTP boundaries can be mocked cleanly
 * during development/testing until Backend endpoints are finalized.
 */
export const authService = {
  register(payload: RegisterRequestDto): Promise<RegisterResponseDto> {
    return apiClient.post<RegisterResponseDto>(
      API_ENDPOINTS.AUTH.REGISTER,
      payload,
      { skipAuth: true },
    );
  },

  verifyOtp(payload: VerifyOtpRequestDto): Promise<VerifyOtpResponseDto> {
    return apiClient.post<VerifyOtpResponseDto>(
      API_ENDPOINTS.AUTH.VERIFY_OTP,
      payload,
      { skipAuth: true },
    );
  },

  resendOtp(payload: ResendOtpRequestDto): Promise<ResendOtpResponseDto> {
    return apiClient.post<ResendOtpResponseDto>(
      API_ENDPOINTS.AUTH.RESEND_OTP,
      payload,
      { skipAuth: true },
    );
  },

  login(payload: LoginRequestDto): Promise<LoginResponseDto> {
    return apiClient.post<LoginResponseDto>(API_ENDPOINTS.AUTH.LOGIN, payload, {
      skipAuth: true,
    });
  },

  adminLogin(payload: AdminLoginRequestDto): Promise<LoginResponseDto> {
    return apiClient.post<LoginResponseDto>(
      API_ENDPOINTS.AUTH.ADMIN_LOGIN,
      payload,
      { skipAuth: true },
    );
  },

  forgotPassword(
    payload: ForgotPasswordRequestDto,
  ): Promise<ForgotPasswordResponseDto> {
    return apiClient.post<ForgotPasswordResponseDto>(
      API_ENDPOINTS.AUTH.FORGOT_PASSWORD,
      payload,
      { skipAuth: true },
    );
  },

  resetPassword(
    payload: ResetPasswordRequestDto,
  ): Promise<ResetPasswordResponseDto> {
    return apiClient.post<ResetPasswordResponseDto>(
      API_ENDPOINTS.AUTH.RESET_PASSWORD,
      payload,
      { skipAuth: true },
    );
  },

  refresh(refreshToken?: string): Promise<RefreshTokenResponseDto> {
    return apiClient.post<RefreshTokenResponseDto>(
      API_ENDPOINTS.AUTH.REFRESH,
      refreshToken ? { refreshToken } : undefined,
      { skipAuth: true },
    );
  },

  logout(): Promise<void> {
    return apiClient.post<void>(API_ENDPOINTS.AUTH.LOGOUT);
  },

  getCurrentUser(): Promise<AuthUser> {
    return apiClient.get<AuthUser>(API_ENDPOINTS.AUTH.ME);
  },
};
