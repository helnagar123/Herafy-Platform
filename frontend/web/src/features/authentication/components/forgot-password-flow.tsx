"use client";

import * as React from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { zodResolver } from "@hookform/resolvers/zod";
import { KeyRound } from "lucide-react";
import { useForm, useWatch } from "react-hook-form";
import { toast } from "sonner";
import {
  AnimatedStepper,
  type StepItem,
} from "@/components/shared/animated-stepper";
import {
  AnimatedSubmitButton,
  type SubmitButtonState,
} from "@/components/shared/animated-submit-button";
import { EmailInput } from "@/components/shared/email-input";
import { PasswordInput } from "@/components/shared/password-input";
import { PasswordResetSuccessVisual } from "@/components/shared/password-reset-success";
import { Button } from "@/components/ui/button";
import { CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Label } from "@/components/ui/label";
import { ROUTES } from "@/config/app.config";
import { ApiClientError } from "@/types/api.types";
import {
  useForgotPasswordMutation,
  useResetPasswordMutation,
} from "../hooks/use-auth-mutations";
import {
  forgotPasswordEmailSchema,
  resetPasswordSchema,
  type ForgotPasswordEmailValues,
  type ResetPasswordValues,
} from "../schemas/auth.schemas";
import { authDraftStorage } from "../services/auth-draft-storage";
import {
  notifyAuthError,
  notifyEmailDelivery,
  notifyFieldErrorsFromApi,
  notifyValidationErrors,
} from "../services/auth-toast";
import { OtpVerificationCard } from "./otp-verification-card";
import { PasswordStrengthMeter } from "./password-strength-meter";

type ForgotStep = "email" | "otp" | "new_password" | "success";

const FORGOT_STEPS: StepItem[] = [
  { id: 1, label: "البريد الإلكتروني" },
  { id: 2, label: "رمز التحقق" },
  { id: 3, label: "كلمة المرور الجديدة" },
];

export function ForgotPasswordFlow() {
  const router = useRouter();
  const forgotMutation = useForgotPasswordMutation();
  const resetMutation = useResetPasswordMutation();

  const [step, setStep] = React.useState<ForgotStep>("email");
  const [email, setEmail] = React.useState("");
  const [otpCode, setOtpCode] = React.useState("");
  const [otpError, setOtpError] = React.useState<unknown>(null);
  const [emailRequestAccepted, setEmailRequestAccepted] = React.useState(false);
  const [resetSubmitState, setResetSubmitState] =
    React.useState<SubmitButtonState>("idle");

  const emailForm = useForm<ForgotPasswordEmailValues>({
    resolver: zodResolver(forgotPasswordEmailSchema),
    defaultValues: { email: "" },
  });

  const resetForm = useForm<ResetPasswordValues>({
    resolver: zodResolver(resetPasswordSchema),
    defaultValues: { newPassword: "", confirmNewPassword: "" },
  });

  const emailReset = emailForm.reset;
  const passwordReset = resetForm.reset;
  const watchedEmailValues = useWatch({ control: emailForm.control });
  const watchedPasswordValues = useWatch({ control: resetForm.control });
  const hydratedRef = React.useRef(false);

  React.useEffect(() => {
    if (!hydratedRef.current) {
      hydratedRef.current = true;
      const draft = authDraftStorage.getForgotDraft();
      if (draft.email) {
        emailReset({ email: draft.email });
      }
      if (draft.newPassword || draft.confirmNewPassword) {
        passwordReset({
          newPassword: draft.newPassword,
          confirmNewPassword: draft.confirmNewPassword,
        });
      }
      return;
    }
    authDraftStorage.saveForgotDraft({
      email: watchedEmailValues.email,
      newPassword: watchedPasswordValues.newPassword,
      confirmNewPassword: watchedPasswordValues.confirmNewPassword,
    });
  }, [emailReset, passwordReset, watchedEmailValues, watchedPasswordValues]);

  const watchedNewPassword = watchedPasswordValues.newPassword ?? "";

  const currentStepNumber =
    step === "email" ? 1 : step === "otp" ? 2 : step === "new_password" ? 3 : 4;

  const handleEmailSubmit = async (values: ForgotPasswordEmailValues) => {
    const normalizedEmail = values.email.trim();
    try {
      await forgotMutation.mutateAsync({ email: normalizedEmail });
      setEmail(normalizedEmail);
      setOtpError(null);
      setEmailRequestAccepted(true);
      notifyEmailDelivery(
        "تم استلام الطلب",
        "إذا كان البريد مسجلاً ومؤكداً، سيصلك رمز التحقق.",
      );
      setTimeout(() => {
        setEmailRequestAccepted(false);
        setStep("otp");
      }, 550);
    } catch (error) {
      if (!notifyFieldErrorsFromApi(error)) {
        notifyAuthError(error, {
          onRetry: () =>
            emailForm.handleSubmit(handleEmailSubmit, notifyValidationErrors)(),
        });
      }
    }
  };

  const handleResetSubmit = async (values: ResetPasswordValues) => {
    setResetSubmitState("loading");
    try {
      await resetMutation.mutateAsync({
        email,
        code: otpCode,
        newPassword: values.newPassword,
        confirmPassword: values.confirmNewPassword,
      });
      setResetSubmitState("success");
      authDraftStorage.clearForgotDraft();
      toast.success("تم تغيير كلمة المرور بنجاح", {
        description: "يمكنك الآن تسجيل الدخول باستخدام بريدك الإلكتروني وكلمة المرور الجديدة.",
      });
      setTimeout(() => {
        setStep("success");
      }, 300);
    } catch (error) {
      setResetSubmitState("error");
      if (
        error instanceof ApiClientError &&
        (error.code === "OTP_INVALID" ||
          error.code === "OTP_EXPIRED" ||
          error.code === "RATE_LIMITED")
      ) {
        setOtpCode("");
        setOtpError(error);
        setResetSubmitState("idle");
        setStep("otp");
        return;
      }
      if (!notifyFieldErrorsFromApi(error)) {
        notifyAuthError(error);
      }
    }
  };

  if (step === "otp") {
    return (
      <div key="forgot-otp" className="animate-herafy-card-enter flex flex-col gap-3">
        <AnimatedStepper
          steps={FORGOT_STEPS}
          currentStep={currentStepNumber}
          ariaLabel="مراحل استعادة كلمة المرور"
        />
        <OtpVerificationCard
          email={email}
          purpose="password_reset"
          externalError={otpError}
          onVerified={(enteredCode) => {
            setOtpCode(enteredCode);
            setOtpError(null);
            setResetSubmitState("idle");
            setStep("new_password");
          }}
          footerSlot={
            <button
              type="button"
              onClick={() => {
                setOtpCode("");
                setOtpError(null);
                emailForm.reset({ email: email || authDraftStorage.getForgotDraft().email });
                setStep("email");
              }}
              className="text-center text-sm font-medium text-text-secondary hover:text-primary [.auth-scenic_&]:text-white/85 [.auth-scenic_&]:hover:text-[#F1A37F] cursor-pointer"
            >
              تغيير البريد الإلكتروني
            </button>
          }
        />
      </div>
    );
  }

  if (step === "new_password") {
    const isPending =
      resetForm.formState.isSubmitting || resetMutation.isPending;

    return (
      <div
        key="forgot-new-password"
        className="animate-herafy-card-enter flex flex-col gap-4"
      >
        <AnimatedStepper
          steps={FORGOT_STEPS}
          currentStep={currentStepNumber}
          ariaLabel="مراحل استعادة كلمة المرور"
        />

        <CardHeader className="items-center text-center">
          <CardTitle className="text-xl sm:text-2xl">تعيين كلمة مرور جديدة</CardTitle>
          <CardDescription className="text-center">
            اختر كلمة مرور قوية مكونة من 8 أحرف على الأقل تتضمن حرفاً إنجليزياً صغيراً وحرفاً كبيراً ورقماً.
          </CardDescription>
        </CardHeader>

        <form
          onSubmit={resetForm.handleSubmit(handleResetSubmit, notifyValidationErrors)}
          noValidate
          className="flex flex-col gap-3.5"
        >
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="new-password" required>
              كلمة المرور الجديدة
            </Label>
            <PasswordInput
              id="new-password"
              autoComplete="new-password"
              placeholder="••••••••••••"
              disabled={isPending || resetSubmitState === "success"}
              aria-required="true"
              aria-invalid={
                Boolean(resetForm.formState.errors.newPassword) || undefined
              }
              {...resetForm.register("newPassword")}
            />
          </div>

          <PasswordStrengthMeter password={watchedNewPassword} />

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="confirm-new-password" required>
              تأكيد كلمة المرور الجديدة
            </Label>
            <PasswordInput
              id="confirm-new-password"
              autoComplete="new-password"
              placeholder="••••••••••••"
              disabled={isPending || resetSubmitState === "success"}
              aria-required="true"
              aria-invalid={
                Boolean(resetForm.formState.errors.confirmNewPassword) ||
                undefined
              }
              {...resetForm.register("confirmNewPassword")}
            />
          </div>

          <AnimatedSubmitButton
            size="lg"
            submitState={isPending ? "loading" : resetSubmitState}
            loadingLabel="جاري الحفظ..."
            successLabel="تم التحديث"
            className="mt-1 w-full"
          >
            حفظ كلمة المرور الجديدة
          </AnimatedSubmitButton>
        </form>

        <button
          type="button"
          onClick={() => {
            setOtpCode("");
            setOtpError(null);
            setStep("otp");
          }}
          className="text-center text-sm font-medium text-text-secondary hover:text-primary [.auth-scenic_&]:text-white/85 [.auth-scenic_&]:hover:text-[#F1A37F] cursor-pointer"
        >
          العودة للخطوة السابقة
        </button>
      </div>
    );
  }

  if (step === "success") {
    return (
      <div
        key="forgot-success"
        className="animate-herafy-card-enter flex flex-col items-center gap-4 py-2 text-center"
      >
        <PasswordResetSuccessVisual />

        <CardHeader className="items-center text-center">
          <CardTitle>تم تغيير كلمة المرور بنجاح</CardTitle>
          <CardDescription>
            يمكنك الآن تسجيل الدخول باستخدام بريدك الإلكتروني وكلمة المرور الجديدة.
          </CardDescription>
        </CardHeader>

        <Button
          size="lg"
          className="mt-2 w-full"
          onClick={() => router.push(ROUTES.LOGIN)}
        >
          الانتقال إلى تسجيل الدخول
        </Button>
      </div>
    );
  }

  const isEmailPending =
    emailForm.formState.isSubmitting || forgotMutation.isPending;

  return (
    <div key="forgot-email" className="flex flex-col gap-4">
      <AnimatedStepper
        steps={FORGOT_STEPS}
        currentStep={currentStepNumber}
        ariaLabel="مراحل استعادة كلمة المرور"
      />

      <div className="mx-auto flex h-11 w-11 items-center justify-center rounded-xl bg-primary-light text-primary [.auth-scenic_&]:border [.auth-scenic_&]:border-white/25 [.auth-scenic_&]:bg-white/15 [.auth-scenic_&]:text-white">
        <KeyRound className="h-5 w-5" aria-hidden="true" />
      </div>

      <CardHeader className="items-center text-center">
        <CardTitle className="text-xl sm:text-2xl">استعادة كلمة المرور</CardTitle>
        <CardDescription className="text-center">
          أدخل بريدك الإلكتروني لإرسال رمز التحقق.
        </CardDescription>
      </CardHeader>

      <form
        onSubmit={emailForm.handleSubmit(handleEmailSubmit, notifyValidationErrors)}
        noValidate
        className="flex flex-col gap-4"
      >
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="forgot-email" required>
            البريد الإلكتروني المسجل
          </Label>
          <EmailInput
            id="forgot-email"
            placeholder="name@example.com"
            disabled={isEmailPending || emailRequestAccepted}
            aria-required="true"
            aria-invalid={
              Boolean(emailForm.formState.errors.email) || undefined
            }
            {...emailForm.register("email")}
          />
        </div>

        <AnimatedSubmitButton
          size="lg"
          submitState={
            isEmailPending
              ? "loading"
              : emailRequestAccepted
                ? "success"
                : "idle"
          }
          loadingLabel="جاري الإرسال..."
          successLabel="تم استلام الطلب"
          className="mt-1 w-full"
        >
          إرسال رمز التحقق
        </AnimatedSubmitButton>
      </form>

      <div className="text-center">
        <Link
          href={ROUTES.LOGIN}
          className="text-sm font-medium text-text-secondary hover:text-primary hover:underline [.auth-scenic_&]:text-white/85 [.auth-scenic_&]:hover:text-[#F1A37F] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary/40 rounded-sm"
        >
          العودة لتسجيل الدخول
        </Link>
      </div>
    </div>
  );
}
