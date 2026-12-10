"use client";

import * as React from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { zodResolver } from "@hookform/resolvers/zod";
import { CheckCircle2, KeyRound } from "lucide-react";
import { useForm } from "react-hook-form";
import { FieldError } from "@/components/shared/field-error";
import { FormAlert } from "@/components/shared/form-alert";
import { PasswordInput } from "@/components/shared/password-input";
import { PhoneInput } from "@/components/shared/phone-input";
import { Button } from "@/components/ui/button";
import { CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Label } from "@/components/ui/label";
import { ROUTES } from "@/config/app.config";
import {
  useForgotPasswordMutation,
  useResetPasswordMutation,
} from "../hooks/use-auth-mutations";
import {
  forgotPasswordPhoneSchema,
  resetPasswordSchema,
  type ForgotPasswordPhoneValues,
  type ResetPasswordValues,
} from "../schemas/auth.schemas";
import { mapAuthErrorToAlert } from "../services/auth.error-mapper";
import { OtpVerificationCard } from "./otp-verification-card";

type ForgotStep = "phone" | "otp" | "new_password" | "success";

export function ForgotPasswordFlow() {
  const router = useRouter();
  const forgotMutation = useForgotPasswordMutation();
  const resetMutation = useResetPasswordMutation();

  const [step, setStep] = React.useState<ForgotStep>("phone");
  const [phoneNumber, setPhoneNumber] = React.useState("");
  const [resetToken, setResetToken] = React.useState<string | undefined>(
    undefined,
  );
  const [cooldownSeconds, setCooldownSeconds] = React.useState<number>(60);
  const [serverError, setServerError] = React.useState<unknown>(null);

  const phoneForm = useForm<ForgotPasswordPhoneValues>({
    resolver: zodResolver(forgotPasswordPhoneSchema),
    defaultValues: { phoneNumber: "" },
  });

  const resetForm = useForm<ResetPasswordValues>({
    resolver: zodResolver(resetPasswordSchema),
    defaultValues: { newPassword: "", confirmNewPassword: "" },
  });

  const handlePhoneSubmit = async (values: ForgotPasswordPhoneValues) => {
    setServerError(null);
    try {
      const response = await forgotMutation.mutateAsync(values);
      setPhoneNumber(response.phoneNumber || values.phoneNumber);
      setCooldownSeconds(response.resendCooldownSeconds ?? 60);
      setStep("otp");
    } catch (error) {
      setServerError(error);
    }
  };

  const handleResetSubmit = async (values: ResetPasswordValues) => {
    setServerError(null);
    try {
      await resetMutation.mutateAsync({
        phoneNumber,
        resetToken,
        newPassword: values.newPassword,
        confirmNewPassword: values.confirmNewPassword,
      });
      setStep("success");
    } catch (error) {
      setServerError(error);
    }
  };

  const mappedAlert = serverError ? mapAuthErrorToAlert(serverError) : null;

  if (step === "otp") {
    return (
      <div key="forgot-otp" className="animate-herafy-card-enter">
        <OtpVerificationCard
          phoneNumber={phoneNumber}
          purpose="password_reset"
          initialCooldownSeconds={cooldownSeconds}
          onVerified={(result) => {
            setResetToken(result.resetToken);
            setServerError(null);
            setStep("new_password");
          }}
          footerSlot={
            <button
              type="button"
              onClick={() => {
                setServerError(null);
                setStep("phone");
              }}
              className="text-center text-sm font-medium text-text-secondary hover:text-primary cursor-pointer"
            >
              تغيير رقم الهاتف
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
        className="animate-herafy-card-enter flex flex-col gap-5"
      >
        <CardHeader>
          <CardTitle>تعيين كلمة مرور جديدة</CardTitle>
          <CardDescription>
            اختر كلمة مرور قوية مكونة من 8 أحرف على الأقل مع أرقام.
          </CardDescription>
        </CardHeader>

        {mappedAlert && (
          <FormAlert
            variant={mappedAlert.variant}
            icon={mappedAlert.icon}
            title={mappedAlert.title}
            description={mappedAlert.description}
          />
        )}

        <form
          onSubmit={resetForm.handleSubmit(handleResetSubmit)}
          noValidate
          className="flex flex-col gap-4"
        >
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="new-password" required>
              كلمة المرور الجديدة
            </Label>
            <PasswordInput
              id="new-password"
              autoComplete="new-password"
              placeholder="••••••••••••"
              disabled={isPending}
              aria-required="true"
              aria-invalid={
                Boolean(resetForm.formState.errors.newPassword) || undefined
              }
              aria-describedby={
                resetForm.formState.errors.newPassword
                  ? "new-password-error"
                  : undefined
              }
              {...resetForm.register("newPassword")}
            />
            <FieldError
              id="new-password-error"
              message={resetForm.formState.errors.newPassword?.message}
            />
          </div>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="confirm-new-password" required>
              تأكيد كلمة المرور الجديدة
            </Label>
            <PasswordInput
              id="confirm-new-password"
              autoComplete="new-password"
              placeholder="••••••••••••"
              disabled={isPending}
              aria-required="true"
              aria-invalid={
                Boolean(resetForm.formState.errors.confirmNewPassword) ||
                undefined
              }
              aria-describedby={
                resetForm.formState.errors.confirmNewPassword
                  ? "confirm-new-password-error"
                  : undefined
              }
              {...resetForm.register("confirmNewPassword")}
            />
            <FieldError
              id="confirm-new-password-error"
              message={resetForm.formState.errors.confirmNewPassword?.message}
            />
          </div>

          <Button
            type="submit"
            size="lg"
            loading={isPending}
            className="mt-1 w-full"
          >
            حفظ كلمة المرور الجديدة
          </Button>
        </form>
      </div>
    );
  }

  if (step === "success") {
    return (
      <div
        key="forgot-success"
        className="animate-herafy-card-enter flex flex-col items-center gap-4 py-2 text-center"
      >
        <div className="animate-herafy-pop-in flex h-14 w-14 items-center justify-center rounded-xl bg-success-bg text-success">
          <CheckCircle2 className="h-7 w-7" aria-hidden="true" />
        </div>

        <CardHeader className="items-center text-center">
          <CardTitle>تم تغيير كلمة المرور بنجاح</CardTitle>
          <CardDescription>
            يمكنك الآن تسجيل الدخول باستخدام رقم هاتفك وكلمة المرور الجديدة.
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

  const isPhonePending =
    phoneForm.formState.isSubmitting || forgotMutation.isPending;

  return (
    <div key="forgot-phone" className="flex flex-col gap-5">
      <div className="flex h-11 w-11 items-center justify-center rounded-lg bg-primary-light text-primary">
        <KeyRound className="h-5 w-5" aria-hidden="true" />
      </div>

      <CardHeader>
        <CardTitle>استعادة كلمة المرور</CardTitle>
        <CardDescription>
          أدخل رقم الهاتف المسجل في حسابك لإرسال رمز تحقق SMS وإعادة تعيين كلمة المرور.
        </CardDescription>
      </CardHeader>

      {mappedAlert && (
        <FormAlert
          variant={mappedAlert.variant}
          icon={mappedAlert.icon}
          title={mappedAlert.title}
          description={mappedAlert.description}
          actionLabel={
            mappedAlert.actionType === "retry"
              ? mappedAlert.actionLabel
              : undefined
          }
          onAction={
            mappedAlert.actionType === "retry"
              ? () => phoneForm.handleSubmit(handlePhoneSubmit)()
              : undefined
          }
        />
      )}

      <form
        onSubmit={phoneForm.handleSubmit(handlePhoneSubmit)}
        noValidate
        className="flex flex-col gap-4"
      >
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="forgot-phone" required>
            رقم الهاتف المسجل
          </Label>
          <PhoneInput
            id="forgot-phone"
            iconVariant="phone"
            placeholder="01019482731"
            disabled={isPhonePending}
            aria-required="true"
            aria-invalid={
              Boolean(phoneForm.formState.errors.phoneNumber) || undefined
            }
            aria-describedby={
              phoneForm.formState.errors.phoneNumber
                ? "forgot-phone-error"
                : undefined
            }
            {...phoneForm.register("phoneNumber")}
          />
          <FieldError
            id="forgot-phone-error"
            message={phoneForm.formState.errors.phoneNumber?.message}
          />
        </div>

        <Button
          type="submit"
          size="lg"
          loading={isPhonePending}
          className="mt-1 w-full"
        >
          إرسال رمز التحقق
        </Button>
      </form>

      <div className="text-center">
        <Link
          href={ROUTES.LOGIN}
          className="text-sm font-medium text-text-secondary hover:text-primary hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary/40 rounded-sm"
        >
          العودة لتسجيل الدخول
        </Link>
      </div>
    </div>
  );
}
