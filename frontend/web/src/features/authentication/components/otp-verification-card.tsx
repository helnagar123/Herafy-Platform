"use client";

import * as React from "react";
import { Loader2, MailCheck } from "lucide-react";
import { toast } from "sonner";
import { OtpCountdown } from "@/components/shared/otp-countdown";
import { OtpInput } from "@/components/shared/otp-input";
import { OtpSuccessIndicator } from "@/components/shared/otp-success-indicator";
import { CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { ApiClientError } from "@/types/api.types";
import {
  useConfirmEmailMutation,
  useForgotPasswordMutation,
  useResendConfirmationMutation,
  useVerifyResetCodeMutation,
} from "../hooks/use-auth-mutations";
import {
  notifyAuthError,
  notifyEmailDelivery,
} from "../services/auth-toast";
import type { OtpPurpose } from "../types/auth.types";
import { RegistrationProgress } from "./registration-progress";

interface OtpVerificationCardProps {
  email: string;
  purpose: OtpPurpose;
  showRegistrationProgress?: boolean;
  initialCooldownSeconds?: number;
  externalError?: unknown;
  onVerified: (code: string) => void;
  footerSlot?: React.ReactNode;
}

export function OtpVerificationCard({
  email,
  purpose,
  showRegistrationProgress = false,
  initialCooldownSeconds = 60,
  externalError = null,
  onVerified,
  footerSlot,
}: OtpVerificationCardProps) {
  const confirmEmailMutation = useConfirmEmailMutation();
  const resendConfirmationMutation = useResendConfirmationMutation();
  const forgotPasswordMutation = useForgotPasswordMutation();
  const verifyResetCodeMutation = useVerifyResetCodeMutation();

  const [code, setCode] = React.useState("");
  const [otpStatus, setOtpStatus] = React.useState<
    "idle" | "verifying" | "success" | "error"
  >(externalError ? "error" : "idle");
  const [serverError, setServerError] = React.useState<unknown>(externalError);
  const [cooldown, setCooldown] = React.useState<number>(initialCooldownSeconds);

  React.useEffect(() => {
    if (!externalError) return;
    notifyAuthError(externalError);
  }, [externalError]);

  React.useEffect(() => {
    if (cooldown <= 0) return;
    const timer = setInterval(() => {
      setCooldown((prev) => (prev > 0 ? prev - 1 : 0));
    }, 1000);
    return () => clearInterval(timer);
  }, [cooldown]);

  const isResending =
    resendConfirmationMutation.isPending || forgotPasswordMutation.isPending;

  const shouldShake =
    serverError instanceof ApiClientError &&
    (serverError.code === "OTP_INVALID" || serverError.code === "OTP_EXPIRED");

  const resendRef = React.useRef<() => Promise<void> | void>(() => {});

  const handleResend = React.useCallback(async () => {
    if (cooldown > 0 || isResending || !email) return;
    setServerError(null);

    try {
      if (purpose === "registration") {
        await resendConfirmationMutation.mutateAsync({ email });
      } else {
        await forgotPasswordMutation.mutateAsync({ email });
      }
      setCode("");
      setOtpStatus("idle");
      setCooldown(initialCooldownSeconds);
      notifyEmailDelivery(
        "تم إرسال رمز التحقق",
        purpose === "registration"
          ? "تم إرسال رمز تحقق جديد إلى بريدك الإلكتروني."
          : "تم استلام طلب إعادة الإرسال. إذا كان البريد مسجلاً ومؤكداً سيصلك الرمز.",
      );
    } catch (error) {
      if (error instanceof ApiClientError && error.retryAfterSeconds) {
        setCooldown(error.retryAfterSeconds);
      }
      setServerError(error);
      notifyAuthError(error, {
        onRetry: () => {
          void resendRef.current();
        },
      });
    }
  }, [
    cooldown,
    email,
    forgotPasswordMutation,
    initialCooldownSeconds,
    isResending,
    purpose,
    resendConfirmationMutation,
  ]);

  React.useEffect(() => {
    resendRef.current = handleResend;
  }, [handleResend]);

  const handleVerifyCode = React.useCallback(
    async (enteredCode: string) => {
      if (!email || otpStatus === "verifying" || otpStatus === "success") {
        return;
      }

      setServerError(null);
      setOtpStatus("verifying");

      try {
        if (purpose === "password_reset") {
          await verifyResetCodeMutation.mutateAsync({
            email,
            code: enteredCode,
          });

          setOtpStatus("success");
          toast.success("تم التحقق من الرمز، جاري الانتقال لتعيين كلمة المرور");
          setTimeout(() => {
            onVerified(enteredCode);
          }, 450);
          return;
        }

        await confirmEmailMutation.mutateAsync({
          email,
          code: enteredCode,
        });

        setOtpStatus("success");
        toast.success("تم تأكيد البريد الإلكتروني بنجاح");
        setTimeout(() => {
          onVerified(enteredCode);
        }, 650);
      } catch (error) {
        setOtpStatus("error");
        setServerError(error);
        notifyAuthError(error, {
          onResendOtp: handleResend,
          onRetry: () => {
            setCode("");
            setOtpStatus("idle");
            setServerError(null);
          },
        });
      }
    },
    [
      email,
      otpStatus,
      purpose,
      confirmEmailMutation,
      verifyResetCodeMutation,
      handleResend,
      onVerified,
    ],
  );

  const handleCodeChange = (nextCode: string) => {
    if (otpStatus === "error") {
      setOtpStatus("idle");
      setServerError(null);
    }
    setCode(nextCode);
  };

  return (
    <div className="flex flex-col gap-4">
      {showRegistrationProgress && (
        <RegistrationProgress currentStage={otpStatus === "success" ? 3 : 2} />
      )}

      <div className="mx-auto flex h-11 w-11 items-center justify-center rounded-xl bg-primary-light text-primary [.auth-scenic_&]:border [.auth-scenic_&]:border-white/25 [.auth-scenic_&]:bg-white/15 [.auth-scenic_&]:text-white">
        <MailCheck className="h-5 w-5" aria-hidden="true" />
      </div>

      <CardHeader className="items-center text-center">
        <CardTitle className="text-xl sm:text-2xl">
          {purpose === "password_reset"
            ? "تأكيد رمز الاستعادة"
            : "تأكيد البريد الإلكتروني"}
        </CardTitle>
        <CardDescription className="text-center">
          أرسلنا رمز تحقق مكون من 6 أرقام إلى البريد الإلكتروني{" "}
          <span dir="ltr" className="font-semibold text-text-primary">
            {email}
          </span>
        </CardDescription>
      </CardHeader>

      {otpStatus === "success" ? (
        <OtpSuccessIndicator
          message={
            purpose === "registration"
              ? "تم تأكيد البريد الإلكتروني بنجاح"
              : "تم التحقق من الرمز، جاري الانتقال لتعيين كلمة المرور"
          }
        />
      ) : (
        <div className="flex flex-col gap-3">
          <OtpInput
            value={code}
            onChange={handleCodeChange}
            onComplete={handleVerifyCode}
            disabled={otpStatus === "verifying"}
            status={otpStatus}
            shakeOnError={shouldShake}
          />

          <div
            aria-live="polite"
            className="flex min-h-6 items-center justify-center text-sm"
          >
            {otpStatus === "verifying" && (
              <span className="animate-herafy-alert-enter inline-flex items-center gap-2 font-medium text-primary">
                <Loader2 className="h-4 w-4 animate-spin" aria-hidden="true" />
                <span>جاري التحقق من الرمز...</span>
              </span>
            )}
          </div>
        </div>
      )}

      <OtpCountdown
        remainingSeconds={cooldown}
        totalSeconds={initialCooldownSeconds}
        disabled={otpStatus === "success"}
        isResending={isResending}
        onResend={handleResend}
      />

      {footerSlot}
    </div>
  );
}
