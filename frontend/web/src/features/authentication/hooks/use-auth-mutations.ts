"use client";

import { useMutation } from "@tanstack/react-query";
import { useAuth } from "../context/auth-context";
import { authService } from "../services/auth.service";
import type {
  AdminLoginRequestDto,
  ForgotPasswordRequestDto,
  LoginRequestDto,
  RegisterRequestDto,
  ResendOtpRequestDto,
  ResetPasswordRequestDto,
  VerifyOtpRequestDto,
} from "../types/auth.types";

export function useRegisterMutation() {
  return useMutation({
    mutationFn: (payload: RegisterRequestDto) => authService.register(payload),
  });
}

export function useVerifyOtpMutation() {
  const { setAuthenticatedSession } = useAuth();

  return useMutation({
    mutationFn: (payload: VerifyOtpRequestDto) => authService.verifyOtp(payload),
    onSuccess: (data, variables) => {
      if (
        variables.purpose === "registration" &&
        data.verified &&
        data.accessToken &&
        data.user
      ) {
        setAuthenticatedSession({
          user: data.user,
          tokens: {
            accessToken: data.accessToken,
            refreshToken: data.refreshToken,
            expiresAt: data.expiresAt,
          },
          rememberMe: false,
        });
      }
    },
  });
}

export function useResendOtpMutation() {
  return useMutation({
    mutationFn: (payload: ResendOtpRequestDto) => authService.resendOtp(payload),
  });
}

export function useLoginMutation() {
  const { setAuthenticatedSession } = useAuth();

  return useMutation({
    mutationFn: (payload: LoginRequestDto) => authService.login(payload),
    onSuccess: (data, variables) => {
      setAuthenticatedSession({
        user: data.user,
        tokens: {
          accessToken: data.accessToken,
          refreshToken: data.refreshToken,
          expiresAt: data.expiresAt,
        },
        rememberMe: variables.rememberMe,
      });
    },
  });
}

export function useAdminLoginMutation() {
  const { setAuthenticatedSession } = useAuth();

  return useMutation({
    mutationFn: (payload: AdminLoginRequestDto) =>
      authService.adminLogin(payload),
    onSuccess: (data) => {
      setAuthenticatedSession({
        user: data.user,
        tokens: {
          accessToken: data.accessToken,
          refreshToken: data.refreshToken,
          expiresAt: data.expiresAt,
        },
        rememberMe: false,
      });
    },
  });
}

export function useForgotPasswordMutation() {
  return useMutation({
    mutationFn: (payload: ForgotPasswordRequestDto) =>
      authService.forgotPassword(payload),
  });
}

export function useResetPasswordMutation() {
  return useMutation({
    mutationFn: (payload: ResetPasswordRequestDto) =>
      authService.resetPassword(payload),
  });
}
