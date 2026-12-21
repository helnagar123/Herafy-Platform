import { apiClient } from "@/lib/api/api-client";
import { API_ENDPOINTS } from "@/lib/api/api-endpoints";
import type {
  AuthUser,
  BackendAuthResponseDto,
  ConfirmEmailRequestDto,
  ConfirmEmailResponseDto,
  CurrentUserResponseDto,
  ForgotPasswordRequestDto,
  ForgotPasswordResponseDto,
  LoginRequestDto,
  RegisterRequestDto,
  RegisterResponseDto,
  ResendConfirmationRequestDto,
  ResendConfirmationResponseDto,
  ResetPasswordRequestDto,
  ResetPasswordResponseDto,
  VerifyResetCodeRequestDto,
  VerifyResetCodeResponseDto,
} from "../types/auth.types";
import { fromBackendRoles } from "./route-helpers";

export function mapAuthResponseToUser(dto: BackendAuthResponseDto): AuthUser {
  return {
    id: dto.userId,
    email: dto.email,
    fullName: dto.fullName,
    role: fromBackendRoles(dto.roles),
    isEmailConfirmed: true,
  };
}

export function mapCurrentUserToAuthUser(
  dto: CurrentUserResponseDto,
): AuthUser {
  return {
    id: dto.userId,
    email: dto.email,
    fullName: dto.fullName,
    role: fromBackendRoles(dto.roles),
    isEmailConfirmed: true,
  };
}

export const authService = {
  register(payload: RegisterRequestDto): Promise<RegisterResponseDto> {
    return apiClient.post<RegisterResponseDto>(
      API_ENDPOINTS.AUTH.REGISTER,
      payload,
      { skipAuth: true },
    );
  },

  confirmEmail(
    payload: ConfirmEmailRequestDto,
  ): Promise<ConfirmEmailResponseDto> {
    return apiClient.post<ConfirmEmailResponseDto>(
      API_ENDPOINTS.AUTH.CONFIRM_EMAIL,
      payload,
      { skipAuth: true },
    );
  },

  resendConfirmation(
    payload: ResendConfirmationRequestDto,
  ): Promise<ResendConfirmationResponseDto> {
    return apiClient.post<ResendConfirmationResponseDto>(
      API_ENDPOINTS.AUTH.RESEND_CONFIRMATION,
      payload,
      { skipAuth: true },
    );
  },

  login(payload: LoginRequestDto): Promise<BackendAuthResponseDto> {
    return apiClient.post<BackendAuthResponseDto>(
      API_ENDPOINTS.AUTH.LOGIN,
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

  verifyResetCode(
    payload: VerifyResetCodeRequestDto,
  ): Promise<VerifyResetCodeResponseDto> {
    return apiClient.post<VerifyResetCodeResponseDto>(
      API_ENDPOINTS.AUTH.VERIFY_RESET_CODE,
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

  async getCurrentUser(): Promise<AuthUser> {
    const dto = await apiClient.get<CurrentUserResponseDto>(
      API_ENDPOINTS.AUTH.ME,
    );
    return mapCurrentUserToAuthUser(dto);
  },
};
