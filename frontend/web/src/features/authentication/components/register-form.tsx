"use client";

import * as React from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { zodResolver } from "@hookform/resolvers/zod";
import { Controller, useForm } from "react-hook-form";
import { FieldError } from "@/components/shared/field-error";
import { FormAlert } from "@/components/shared/form-alert";
import { PasswordInput } from "@/components/shared/password-input";
import { PhoneInput } from "@/components/shared/phone-input";
import { Button } from "@/components/ui/button";
import { CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Label } from "@/components/ui/label";
import { Separator } from "@/components/ui/separator";
import { ROUTES } from "@/config/app.config";
import { ApiClientError } from "@/types/api.types";
import { useRegisterMutation } from "../hooks/use-auth-mutations";
import {
  registerSchema,
  type RegisterFormValues,
} from "../schemas/auth.schemas";
import { mapAuthErrorToAlert } from "../services/auth.error-mapper";
import { RegistrationProgress } from "./registration-progress";
import { RoleSelectionCards } from "./role-selection-cards";

export function RegisterForm() {
  const router = useRouter();
  const registerMutation = useRegisterMutation();
  const [serverError, setServerError] = React.useState<unknown>(null);

  const {
    register,
    control,
    handleSubmit,
    setError,
    formState: { errors, isSubmitting },
  } = useForm<RegisterFormValues>({
    resolver: zodResolver(registerSchema),
    defaultValues: {
      role: "Client",
      phoneNumber: "",
      password: "",
      confirmPassword: "",
    },
  });

  const isPending = isSubmitting || registerMutation.isPending;

  const onSubmit = async (values: RegisterFormValues) => {
    setServerError(null);
    try {
      const result = await registerMutation.mutateAsync(values);
      const targetPhone = result.phoneNumber || values.phoneNumber;
      const params = new URLSearchParams({
        phone: targetPhone,
        flow: "register",
      });
      if (typeof result.resendCooldownSeconds === "number") {
        params.set("cooldown", String(result.resendCooldownSeconds));
      }
      router.push(`${ROUTES.VERIFY_OTP}?${params.toString()}`);
    } catch (error) {
      if (error instanceof ApiClientError && error.fieldErrors) {
        for (const [field, messages] of Object.entries(error.fieldErrors)) {
          const msg = Array.isArray(messages) ? messages[0] : messages;
          if (
            msg &&
            (field === "phoneNumber" ||
              field === "password" ||
              field === "confirmPassword" ||
              field === "role")
          ) {
            setError(field, { message: msg });
          }
        }
      }
      setServerError(error);
    }
  };

  const mappedAlert = serverError ? mapAuthErrorToAlert(serverError) : null;

  return (
    <div className="flex flex-col gap-5">
      <RegistrationProgress currentStage={1} />

      <CardHeader>
        <CardTitle>إنشاء حساب جديد</CardTitle>
        <CardDescription>
          اختر نوع الحساب المناسب. يتم تأكيد الحساب عبر رسالة نصية SMS.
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
        <Controller
          control={control}
          name="role"
          render={({ field }) => (
            <RoleSelectionCards
              value={field.value}
              onChange={field.onChange}
              disabled={isPending}
              error={errors.role?.message}
            />
          )}
        />

        <div className="flex flex-col gap-1.5">
          <Label htmlFor="register-phone" required>
            رقم الهاتف المصري
          </Label>
          <PhoneInput
            id="register-phone"
            placeholder="01019482731"
            disabled={isPending}
            aria-required="true"
            aria-invalid={Boolean(errors.phoneNumber) || undefined}
            aria-describedby={
              errors.phoneNumber ? "register-phone-error" : undefined
            }
            {...register("phoneNumber")}
          />
          <FieldError
            id="register-phone-error"
            message={errors.phoneNumber?.message}
          />
        </div>

        <div className="flex flex-col gap-1.5">
          <Label htmlFor="register-password" required>
            كلمة المرور
          </Label>
          <PasswordInput
            id="register-password"
            autoComplete="new-password"
            placeholder="••••••••••••"
            disabled={isPending}
            aria-required="true"
            aria-invalid={Boolean(errors.password) || undefined}
            aria-describedby={
              errors.password
                ? "register-password-hint register-password-error"
                : "register-password-hint"
            }
            {...register("password")}
          />
          <p
            id="register-password-hint"
            className="text-xs text-text-secondary"
          >
            8 أحرف على الأقل تتضمن أرقاماً وحروفاً
          </p>
          <FieldError
            id="register-password-error"
            message={errors.password?.message}
          />
        </div>

        <div className="flex flex-col gap-1.5">
          <Label htmlFor="register-confirm-password" required>
            تأكيد كلمة المرور
          </Label>
          <PasswordInput
            id="register-confirm-password"
            autoComplete="new-password"
            placeholder="••••••••••••"
            disabled={isPending}
            aria-required="true"
            aria-invalid={Boolean(errors.confirmPassword) || undefined}
            aria-describedby={
              errors.confirmPassword
                ? "register-confirm-password-error"
                : undefined
            }
            {...register("confirmPassword")}
          />
          <FieldError
            id="register-confirm-password-error"
            message={errors.confirmPassword?.message}
          />
        </div>

        <Button
          type="submit"
          size="lg"
          loading={isPending}
          className="mt-1 w-full"
        >
          متابعة وتأكيد رقم الهاتف
        </Button>
      </form>

      <Separator />

      <p className="text-center text-sm text-text-secondary">
        لديك حساب بالفعل؟{" "}
        <Link
          href={ROUTES.LOGIN}
          className="font-semibold text-primary hover:text-primary-hover hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary/40 rounded-sm"
        >
          تسجيل الدخول
        </Link>
      </p>
    </div>
  );
}
