"use client";

import { useMutation } from "@tanstack/react-query";
import { useAuth } from "../context/auth-context";
import { authService, mapAuthResponseToUser } from "../services/auth.service";
import type {
  ConfirmEmailRequestDto,
  ForgotPasswordRequestDto,
  LoginRequestDto,
  RegisterRequestDto,
  ResendConfirmationRequestDto,
  ResetPasswordRequestDto,
  VerifyResetCodeRequestDto,
} from "../types/auth.types";

export function useRegisterMutation() {
  return useMutation({
    mutationFn: (payload: RegisterRequestDto) => authService.register(payload),
  });
}

export function useConfirmEmailMutation() {
  return useMutation({
    mutationFn: (payload: ConfirmEmailRequestDto) =>
      authService.confirmEmail(payload),
  });
}

export function useResendConfirmationMutation() {
  return useMutation({
    mutationFn: (payload: ResendConfirmationRequestDto) =>
      authService.resendConfirmation(payload),
  });
}

export function useLoginMutation() {
  const { setAuthenticatedSession } = useAuth();

  return useMutation({
    mutationFn: (payload: LoginRequestDto & { rememberMe?: boolean }) =>
      authService.login({ email: payload.email, password: payload.password }),
    onSuccess: (data, variables) => {
      const user = mapAuthResponseToUser(data);
      if (user.role === "Administrator") {
        // Do not persist Admin session from public Client/Provider login portal
        return;
      }
      setAuthenticatedSession({
        user,
        tokens: {
          accessToken: data.token,
          expiresAt: data.expiresAt,
        },
        rememberMe: Boolean(variables.rememberMe),
      });
    },
  });
}

export function useAdminLoginMutation() {
  const { setAuthenticatedSession } = useAuth();

  return useMutation({
    mutationFn: (payload: LoginRequestDto) => authService.login(payload),
    onSuccess: (data) => {
      const user = mapAuthResponseToUser(data);
      if (user.role !== "Administrator") {
        // Do not persist non-admin session from /admin/login
        return;
      }
      setAuthenticatedSession({
        user,
        tokens: {
          accessToken: data.token,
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

export function useVerifyResetCodeMutation() {
  return useMutation({
    mutationFn: (payload: VerifyResetCodeRequestDto) =>
      authService.verifyResetCode(payload),
  });
}

export function useResetPasswordMutation() {
  return useMutation({
    mutationFn: (payload: ResetPasswordRequestDto) =>
      authService.resetPassword(payload),
  });
}
