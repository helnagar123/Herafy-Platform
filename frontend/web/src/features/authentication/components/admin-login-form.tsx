"use client";

import * as React from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { zodResolver } from "@hookform/resolvers/zod";
import { ShieldCheck } from "lucide-react";
import { useForm } from "react-hook-form";
import {
  AnimatedSubmitButton,
  type SubmitButtonState,
} from "@/components/shared/animated-submit-button";
import { EmailInput } from "@/components/shared/email-input";
import { PasswordInput } from "@/components/shared/password-input";
import { CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Label } from "@/components/ui/label";
import { ROUTES } from "@/config/app.config";
import { ApiClientError } from "@/types/api.types";
import { useAdminLoginMutation } from "../hooks/use-auth-mutations";
import {
  adminLoginSchema,
  type AdminLoginFormValues,
} from "../schemas/auth.schemas";
import { translateBackendMessageToArabic } from "../services/auth.error-mapper";
import {
  notifyAuthError,
  notifyFieldErrorsFromApi,
  notifyValidationErrors,
} from "../services/auth-toast";
import { mapAuthResponseToUser } from "../services/auth.service";

export function AdminLoginForm() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const adminLoginMutation = useAdminLoginMutation();
  const [submitState, setSubmitState] =
    React.useState<SubmitButtonState>("idle");

  const redirectParam = searchParams.get("redirect");

  const {
    register,
    handleSubmit,
    setError,
    formState: { errors, isSubmitting },
  } = useForm<AdminLoginFormValues>({
    resolver: zodResolver(adminLoginSchema),
    defaultValues: {
      email: "",
      password: "",
    },
  });

  const isPending = isSubmitting || adminLoginMutation.isPending;

  const onSubmit = async (values: AdminLoginFormValues) => {
    setSubmitState("loading");
    try {
      const response = await adminLoginMutation.mutateAsync({
        email: values.email.trim(),
        password: values.password,
      });
      const user = mapAuthResponseToUser(response);

      if (user.role !== "Administrator") {
        setSubmitState("error");
        notifyAuthError(
          new ApiClientError({
            message: "هذا الحساب لا يملك صلاحية الدخول إلى لوحة الإدارة.",
            status: 403,
            code: "FORBIDDEN",
          }),
        );
        return;
      }

      setSubmitState("success");
      const safeRedirect =
        redirectParam && redirectParam.startsWith("/admin")
          ? redirectParam
          : ROUTES.ADMIN_DASHBOARD;
      setTimeout(() => {
        router.replace(safeRedirect);
      }, 280);
    } catch (error) {
      setSubmitState("error");
      if (error instanceof ApiClientError && error.fieldErrors) {
        for (const [field, messages] of Object.entries(error.fieldErrors)) {
          const rawMsg = Array.isArray(messages) ? messages[0] : messages;
          const lower = field.toLowerCase();
          if (!rawMsg) continue;
          const msg = translateBackendMessageToArabic(
            rawMsg,
            "يرجى التحقق من القيمة المدخلة.",
          );
          if (lower === "email") setError("email", { message: msg });
          else if (lower === "password") setError("password", { message: msg });
        }
      }
      if (!notifyFieldErrorsFromApi(error)) {
        notifyAuthError(error, {
          onRetry: () => handleSubmit(onSubmit, notifyValidationErrors)(),
        });
      }
    }
  };

  return (
    <div className="flex flex-col gap-5">
      <div className="mx-auto flex h-11 w-11 items-center justify-center rounded-xl bg-primary-light text-primary [.auth-scenic_&]:border [.auth-scenic_&]:border-white/25 [.auth-scenic_&]:bg-white/15 [.auth-scenic_&]:text-white">
        <ShieldCheck className="h-5 w-5" aria-hidden="true" />
      </div>

      <CardHeader className="items-center text-center">
        <CardTitle className="text-xl sm:text-2xl">تسجيل دخول الإدارة</CardTitle>
        <CardDescription className="text-center">
          بوابة مخصصة لمديري منصة حرفي فقط. تُنشأ حسابات الإدارة عبر الإجراء المعتمد.
        </CardDescription>
      </CardHeader>

      <form
        onSubmit={handleSubmit(onSubmit, notifyValidationErrors)}
        noValidate
        className="flex flex-col gap-4"
      >
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="admin-email" required>
            البريد الإلكتروني للإدارة
          </Label>
          <EmailInput
            id="admin-email"
            placeholder="admin@herafy.com"
            disabled={isPending || submitState === "success"}
            aria-required="true"
            aria-invalid={Boolean(errors.email) || undefined}
            {...register("email")}
          />
        </div>

        <div className="flex flex-col gap-1.5">
          <Label htmlFor="admin-password" required>
            كلمة المرور
          </Label>
          <PasswordInput
            id="admin-password"
            autoComplete="current-password"
            placeholder="••••••••••••"
            disabled={isPending || submitState === "success"}
            aria-required="true"
            aria-invalid={Boolean(errors.password) || undefined}
            {...register("password")}
          />
        </div>

        <AnimatedSubmitButton
          size="lg"
          submitState={isPending ? "loading" : submitState}
          loadingLabel="جاري التحقق..."
          successLabel="تم تسجيل الدخول"
          className="mt-1 w-full"
        >
          تسجيل الدخول إلى لوحة الإدارة
        </AnimatedSubmitButton>
      </form>
    </div>
  );
}
