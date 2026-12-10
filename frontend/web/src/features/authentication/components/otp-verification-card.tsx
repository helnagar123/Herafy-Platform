"use client";

import * as React from "react";
import { CheckCircle2, Loader2, UserCheck } from "lucide-react";
import { FormAlert } from "@/components/shared/form-alert";
import { OtpInput } from "@/components/shared/otp-input";
import { CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import {
  useResendOtpMutation,
  useVerifyOtpMutation,
} from "../hooks/use-auth-mutations";
import { mapAuthErrorToAlert } from "../services/auth.error-mapper";
import type { OtpPurpose, VerifyOtpResponseDto } from "../types/auth.types";
import { RegistrationProgress } from "./registration-progress";

interface OtpVerificationCardProps {
  phoneNumber: string;
  purpose: OtpPurpose;
  showRegistrationProgress?: boolean;
  initialCooldownSeconds?: number;
  onVerified: (result: VerifyOtpResponseDto) => void;
  footerSlot?: React.ReactNode;
}

function formatCountdown(seconds: number): string {
  const mins = Math.floor(seconds / 60);
  const secs = seconds % 60;
  return `${String(mins).padStart(2, "0")}:${String(secs).padStart(2, "0")}`;
}

export function OtpVerificationCard({
  phoneNumber,
  purpose,
  showRegistrationProgress = false,
  initialCooldownSeconds = 60,
  onVerified,
  footerSlot,
}: OtpVerificationCardProps) {
  const verifyMutation = useVerifyOtpMutation();
  const resendMutation = useResendOtpMutation();

  const [code, setCode] = React.useState("");
  const [otpStatus, setOtpStatus] = React.useState<
    "idle" | "verifying" | "success" | "error"
  >("idle");
  const [serverError, setServerError] = React.useState<unknown>(null);
  const [cooldown, setCooldown] = React.useState<number>(initialCooldownSeconds);

  React.useEffect(() => {
    if (cooldown <= 0) return;
    const timer = setInterval(() => {
      setCooldown((prev) => (prev > 0 ? prev - 1 : 0));
    }, 1000);
    return () => clearInterval(timer);
  }, [cooldown]);

  const handleVerifyCode = React.useCallback(
    async (enteredCode: string) => {
      if (!phoneNumber || otpStatus === "verifying" || otpStatus === "success") {
        return;
      }

      setServerError(null);
      setOtpStatus("verifying");

      try {
        const response = await verifyMutation.mutateAsync({
          phoneNumber,
          code: enteredCode,
          purpose,
        });

        setOtpStatus("success");
        // Brief confirmation animation before transitioning to the next workflow step
        setTimeout(() => {
          onVerified(response);
        }, 550);
      } catch (error) {
        setOtpStatus("error");
        setServerError(error);
      }
    },
    [phoneNumber, otpStatus, verifyMutation, purpose, onVerified],
  );

  const handleCodeChange = (nextCode: string) => {
    if (otpStatus === "error") {
      setOtpStatus("idle");
      setServerError(null);
    }
    setCode(nextCode);
  };

  const handleResend = async () => {
    if (cooldown > 0 || resendMutation.isPending || !phoneNumber) return;
    setServerError(null);

    try {
      const response = await resendMutation.mutateAsync({
        phoneNumber,
        purpose,
      });
      setCode("");
      setOtpStatus("idle");
      setCooldown(response.resendCooldownSeconds ?? initialCooldownSeconds);
    } catch (error) {
      setServerError(error);
    }
  };

  const mappedAlert = serverError ? mapAuthErrorToAlert(serverError) : null;

  return (
    <div className="flex flex-col gap-5">
      {showRegistrationProgress && (
        <RegistrationProgress currentStage={otpStatus === "success" ? 3 : 2} />
      )}

      <div className="flex h-11 w-11 items-center justify-center rounded-lg bg-primary-light text-primary">
        <UserCheck className="h-5 w-5" aria-hidden="true" />
      </div>

      <CardHeader>
        <CardTitle>تأكيد رقم الهاتف (SMS)</CardTitle>
        <CardDescription>
          أرسلنا رمز تحقق مكون من 6 أرقام إلى الرقم{" "}
          <span dir="ltr" className="font-semibold text-text-primary tabular-nums">
            {phoneNumber}
          </span>
        </CardDescription>
      </CardHeader>

      <div className="flex flex-col gap-3">
        <OtpInput
          value={code}
          onChange={handleCodeChange}
          onComplete={handleVerifyCode}
          disabled={otpStatus === "verifying" || otpStatus === "success"}
          status={otpStatus}
        />

        {/* Automatic verification feedback slot (no manual Verify button required) */}
        <div
          aria-live="polite"
          className="flex min-h-8 items-center justify-center text-sm"
        >
          {otpStatus === "verifying" && (
            <span className="animate-herafy-alert-enter inline-flex items-center gap-2 font-medium text-primary">
              <Loader2 className="h-4 w-4 animate-spin" aria-hidden="true" />
              <span>جاري التحقق من الرمز...</span>
            </span>
          )}

          {otpStatus === "success" && (
            <span className="animate-herafy-pop-in inline-flex items-center gap-2 font-semibold text-success">
              <CheckCircle2 className="h-4 w-4" aria-hidden="true" />
              <span>تم تأكيد رقم الهاتف بنجاح</span>
            </span>
          )}
        </div>
      </div>

      {mappedAlert && (
        <FormAlert
          variant={mappedAlert.variant}
          icon={mappedAlert.icon}
          title={mappedAlert.title}
          description={mappedAlert.description}
          actionLabel={
            mappedAlert.actionType === "resend_otp"
              ? mappedAlert.actionLabel
              : mappedAlert.actionType === "retry"
                ? mappedAlert.actionLabel
                : undefined
          }
          actionVariant={
            mappedAlert.actionType === "resend_otp" ? "primary" : "outline"
          }
          actionLoading={
            mappedAlert.actionType === "resend_otp" && resendMutation.isPending
          }
          onAction={
            mappedAlert.actionType === "resend_otp"
              ? handleResend
              : mappedAlert.actionType === "retry"
                ? () => {
                    setCode("");
                    setOtpStatus("idle");
                    setServerError(null);
                  }
                : undefined
          }
        />
      )}

      <div className="flex flex-wrap items-center justify-between gap-2 text-xs sm:text-sm">
        <span className="text-text-secondary tabular-nums">
          {cooldown > 0
            ? `يمكنك إعادة الإرسال خلال ${formatCountdown(cooldown)}`
            : "لم يصلك الرمز؟"}
        </span>

        <button
          type="button"
          disabled={cooldown > 0 || resendMutation.isPending || otpStatus === "success"}
          onClick={handleResend}
          className="font-semibold text-primary transition-colors duration-150 hover:text-primary-hover disabled:cursor-not-allowed disabled:text-text-muted cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary/40 rounded-sm"
        >
          {resendMutation.isPending ? "جاري الإرسال..." : "إعادة إرسال الرمز"}
        </button>
      </div>

      {footerSlot}
    </div>
  );
}
