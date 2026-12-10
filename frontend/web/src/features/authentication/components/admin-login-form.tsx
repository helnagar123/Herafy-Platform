"use client";

import * as React from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { zodResolver } from "@hookform/resolvers/zod";
import { ShieldCheck, UserCog } from "lucide-react";
import { useForm } from "react-hook-form";
import { FieldError } from "@/components/shared/field-error";
import { FormAlert } from "@/components/shared/form-alert";
import { PasswordInput } from "@/components/shared/password-input";
import { Button } from "@/components/ui/button";
import { CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { ROUTES } from "@/config/app.config";
import { ApiClientError } from "@/types/api.types";
import { useAdminLoginMutation } from "../hooks/use-auth-mutations";
import {
  adminLoginSchema,
  type AdminLoginFormValues,
} from "../schemas/auth.schemas";
import { mapAuthErrorToAlert } from "../services/auth.error-mapper";

export function AdminLoginForm() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const adminLoginMutation = useAdminLoginMutation();
  const [serverError, setServerError] = React.useState<unknown>(null);

  const redirectParam = searchParams.get("redirect");

  const {
    register,
    handleSubmit,
    setError,
    formState: { errors, isSubmitting },
  } = useForm<AdminLoginFormValues>({
    resolver: zodResolver(adminLoginSchema),
    defaultValues: {
      identifier: "",
      password: "",
    },
  });

  const isPending = isSubmitting || adminLoginMutation.isPending;

  const onSubmit = async (values: AdminLoginFormValues) => {
    setServerError(null);
    try {
      const response = await adminLoginMutation.mutateAsync(values);
      if (response.user.role !== "Administrator") {
        setServerError(
          new ApiClientError({
            message: "هذا الحساب لا يملك صلاحية الدخول إلى لوحة الإدارة.",
            status: 403,
            code: "FORBIDDEN",
          }),
        );
        return;
      }

      const safeRedirect =
        redirectParam && redirectParam.startsWith("/admin")
          ? redirectParam
          : ROUTES.ADMIN_DASHBOARD;
      router.replace(safeRedirect);
    } catch (error) {
      if (error instanceof ApiClientError && error.fieldErrors) {
        for (const [field, messages] of Object.entries(error.fieldErrors)) {
          const msg = Array.isArray(messages) ? messages[0] : messages;
          if (msg && (field === "identifier" || field === "password")) {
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
      <div className="flex h-11 w-11 items-center justify-center rounded-lg bg-primary-light text-primary">
        <ShieldCheck className="h-5 w-5" aria-hidden="true" />
      </div>

      <CardHeader>
        <CardTitle>تسجيل دخول الإدارة</CardTitle>
        <CardDescription>
          بوابة مخصصة لمديري منصة حرفي فقط. تُنشأ حسابات الإدارة عبر الإجراء المعتمد.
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
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="admin-identifier" required>
            معرّف حساب الإدارة
          </Label>
          <div className="relative">
            <UserCog
              aria-hidden="true"
              className="pointer-events-none absolute start-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-text-muted"
            />
            <Input
              id="admin-identifier"
              autoComplete="username"
              dir="ltr"
              placeholder="admin@herafy.com"
              disabled={isPending}
              className="ps-10 text-right"
              aria-required="true"
              aria-invalid={Boolean(errors.identifier) || undefined}
              aria-describedby={
                errors.identifier ? "admin-identifier-error" : undefined
              }
              {...register("identifier")}
            />
          </div>
          <FieldError
            id="admin-identifier-error"
            message={errors.identifier?.message}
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
            disabled={isPending}
            aria-required="true"
            aria-invalid={Boolean(errors.password) || undefined}
            aria-describedby={
              errors.password ? "admin-password-error" : undefined
            }
            {...register("password")}
          />
          <FieldError
            id="admin-password-error"
            message={errors.password?.message}
          />
        </div>

        <Button
          type="submit"
          size="lg"
          loading={isPending}
          className="mt-1 w-full"
        >
          تسجيل الدخول إلى لوحة الإدارة
        </Button>
      </form>
    </div>
  );
}
