"use client";

import * as React from "react";
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { zodResolver } from "@hookform/resolvers/zod";
import { useForm } from "react-hook-form";
import { FieldError } from "@/components/shared/field-error";
import { FormAlert } from "@/components/shared/form-alert";
import { PasswordInput } from "@/components/shared/password-input";
import { PhoneInput } from "@/components/shared/phone-input";
import { Button } from "@/components/ui/button";
import { CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Checkbox } from "@/components/ui/checkbox";
import { Label } from "@/components/ui/label";
import { Separator } from "@/components/ui/separator";
import { ROUTES } from "@/config/app.config";
import { ApiClientError } from "@/types/api.types";
import {
  useLoginMutation,
  useResendOtpMutation,
} from "../hooks/use-auth-mutations";
import { loginSchema, type LoginFormValues } from "../schemas/auth.schemas";
import { mapAuthErrorToAlert } from "../services/auth.error-mapper";
import { getDashboardRouteForRole } from "../services/route-helpers";

export function LoginForm() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const loginMutation = useLoginMutation();
  const resendOtpMutation = useResendOtpMutation();
  const [serverError, setServerError] = React.useState<unknown>(null);

  const reason = searchParams.get("reason");
  const redirectParam = searchParams.get("redirect");

  const {
    register,
    handleSubmit,
    getValues,
    setError,
    formState: { errors, isSubmitting },
  } = useForm<LoginFormValues>({
    resolver: zodResolver(loginSchema),
    defaultValues: {
      phoneNumber: "",
      password: "",
      rememberMe: true,
    },
  });

  const isPending = isSubmitting || loginMutation.isPending;

  const onSubmit = async (values: LoginFormValues) => {
    setServerError(null);
    try {
      const response = await loginMutation.mutateAsync(values);
      if (response.user.role === "Administrator") {
        // Admin accounts must use the isolated /admin/login portal
        router.replace(ROUTES.ADMIN_LOGIN);
        return;
      }

      const defaultDest = getDashboardRouteForRole(response.user.role);
      const safeRedirect =
        redirectParam &&
        redirectParam.startsWith("/") &&
        !redirectParam.startsWith("//") &&
        !redirectParam.startsWith("/admin")
          ? redirectParam
          : defaultDest;

      router.replace(safeRedirect);
    } catch (error) {
      if (error instanceof ApiClientError && error.fieldErrors) {
        for (const [field, messages] of Object.entries(error.fieldErrors)) {
          const msg = Array.isArray(messages) ? messages[0] : messages;
          if (msg && (field === "phoneNumber" || field === "password")) {
            setError(field, { message: msg });
          }
        }
      }
      setServerError(error);
    }
  };

  const handleVerifyUnverifiedPhone = async () => {
    const phone = getValues("phoneNumber").trim();
    if (!phone) return;
    try {
      await resendOtpMutation.mutateAsync({
        phoneNumber: phone,
        purpose: "registration",
      });
    } catch {
      // Proceed to verify-otp so user can request again there if needed
    }
    router.push(
      `${ROUTES.VERIFY_OTP}?${new URLSearchParams({
        phone,
        flow: "register",
      }).toString()}`,
    );
  };

  const mappedAlert = serverError ? mapAuthErrorToAlert(serverError) : null;

  return (
    <div className="flex flex-col gap-5">
      <CardHeader>
        <CardTitle>تسجيل الدخول إلى حرفي</CardTitle>
        <CardDescription>
          الدخول برقم الهاتف المصري المسجل فقط (لا يُستخدم البريد الإلكتروني للدخول)
        </CardDescription>
      </CardHeader>

      {reason === "session_expired" && !mappedAlert && (
        <FormAlert
          variant="info"
          title="انتهت جلسة العمل (Session Expired)"
          description="لأسباب أمنية تم تسجيل خروجك بعد فترة عدم نشاط. يرجى تسجيل الدخول مرة أخرى."
        />
      )}

      {mappedAlert && (
        <FormAlert
          variant={mappedAlert.variant}
          icon={mappedAlert.icon}
          title={mappedAlert.title}
          description={mappedAlert.description}
          actionLabel={
            mappedAlert.actionType === "verify_phone" ||
            mappedAlert.actionType === "retry"
              ? mappedAlert.actionLabel
              : undefined
          }
          actionVariant={
            mappedAlert.actionType === "verify_phone" ? "primary" : "outline"
          }
          actionLoading={
            mappedAlert.actionType === "verify_phone" &&
            resendOtpMutation.isPending
          }
          onAction={
            mappedAlert.actionType === "verify_phone"
              ? handleVerifyUnverifiedPhone
              : mappedAlert.actionType === "retry"
                ? () => handleSubmit(onSubmit)()
                : undefined
          }
        />
      )}

      <form
        onSubmit={handleSubmit(onSubmit)}
        noValidate
        className="flex flex-col gap-4"
      >
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="login-phone" required>
            رقم الهاتف
          </Label>
          <PhoneInput
            id="login-phone"
            iconVariant="phone"
            placeholder="01019482731"
            disabled={isPending}
            aria-required="true"
            aria-invalid={Boolean(errors.phoneNumber) || undefined}
            aria-describedby={
              errors.phoneNumber ? "login-phone-error" : undefined
            }
            {...register("phoneNumber")}
          />
          <FieldError
            id="login-phone-error"
            message={errors.phoneNumber?.message}
          />
        </div>

        <div className="flex flex-col gap-1.5">
          <Label htmlFor="login-password" required>
            كلمة المرور
          </Label>
          <PasswordInput
            id="login-password"
            autoComplete="current-password"
            placeholder="••••••••••••"
            disabled={isPending}
            aria-required="true"
            aria-invalid={Boolean(errors.password) || undefined}
            aria-describedby={
              errors.password ? "login-password-error" : undefined
            }
            {...register("password")}
          />
          <FieldError
            id="login-password-error"
            message={errors.password?.message}
          />
        </div>

        <div className="flex flex-wrap items-center justify-between gap-2">
          <Checkbox
            label="تذكرني على هذا الجهاز"
            disabled={isPending}
            {...register("rememberMe")}
          />

          <Link
            href={ROUTES.FORGOT_PASSWORD}
            className="text-sm font-medium text-primary hover:text-primary-hover hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary/40 rounded-sm"
          >
            نسيت كلمة المرور؟
          </Link>
        </div>

        <Button
          type="submit"
          size="lg"
          loading={isPending}
          className="mt-1 w-full"
        >
          تسجيل الدخول
        </Button>
      </form>

      <Separator />

      <p className="text-center text-sm text-text-secondary">
        ليس لديك حساب بعد؟{" "}
        <Link
          href={ROUTES.REGISTER}
          className="font-semibold text-primary hover:text-primary-hover hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary/40 rounded-sm"
        >
          إنشاء حساب جديد
        </Link>
      </p>
    </div>
  );
}
