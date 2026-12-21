"use client";

import * as React from "react";
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { zodResolver } from "@hookform/resolvers/zod";
import { useForm, useWatch } from "react-hook-form";
import { toast } from "sonner";
import {
  AnimatedSubmitButton,
  type SubmitButtonState,
} from "@/components/shared/animated-submit-button";
import { EmailInput } from "@/components/shared/email-input";
import { PasswordInput } from "@/components/shared/password-input";
import { Checkbox } from "@/components/ui/checkbox";
import { Label } from "@/components/ui/label";
import { ROUTES } from "@/config/app.config";
import { ApiClientError } from "@/types/api.types";
import {
  useLoginMutation,
  useResendConfirmationMutation,
} from "../hooks/use-auth-mutations";
import { loginSchema, type LoginFormValues } from "../schemas/auth.schemas";
import { translateBackendMessageToArabic } from "../services/auth.error-mapper";
import { authDraftStorage } from "../services/auth-draft-storage";
import {
  notifyAuthError,
  notifyFieldErrorsFromApi,
  notifyValidationErrors,
} from "../services/auth-toast";
import { mapAuthResponseToUser } from "../services/auth.service";
import { getDashboardRouteForRole } from "../services/route-helpers";

export function LoginForm() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const loginMutation = useLoginMutation();
  const resendConfirmationMutation = useResendConfirmationMutation();
  const [submitState, setSubmitState] =
    React.useState<SubmitButtonState>("idle");
  const statusNotifiedRef = React.useRef<string | null>(null);

  const reason = searchParams.get("reason");
  const confirmed = searchParams.get("confirmed") === "1";
  const redirectParam = searchParams.get("redirect");

  React.useEffect(() => {
    const key = confirmed ? "confirmed" : reason ?? null;
    if (!key || statusNotifiedRef.current === key) return;
    statusNotifiedRef.current = key;
    if (confirmed) {
      toast.success("تم تأكيد البريد الإلكتروني بنجاح", {
        description: "يمكنك الآن تسجيل الدخول باستخدام بريدك الإلكتروني وكلمة المرور.",
      });
    } else if (reason === "session_expired") {
      toast.info("انتهت جلسة العمل", {
        description: "لأسباب أمنية تم تسجيل خروجك. يرجى تسجيل الدخول مرة أخرى.",
      });
    }
  }, [confirmed, reason]);

  const {
    register,
    control,
    handleSubmit,
    getValues,
    setError,
    reset,
    formState: { errors, isSubmitting },
  } = useForm<LoginFormValues>({
    resolver: zodResolver(loginSchema),
    defaultValues: {
      email: "",
      password: "",
      rememberMe: true,
    },
  });

  const watchedValues = useWatch({ control });
  const hydratedRef = React.useRef(false);

  React.useEffect(() => {
    if (!hydratedRef.current) {
      hydratedRef.current = true;
      const draft = authDraftStorage.getLoginDraft();
      if (draft.email || draft.password || draft.rememberMe === false) {
        reset(draft);
      }
      return;
    }
    authDraftStorage.saveLoginDraft({
      email: watchedValues.email,
      password: watchedValues.password,
      rememberMe: watchedValues.rememberMe,
    });
  }, [reset, watchedValues]);

  const isPending = isSubmitting || loginMutation.isPending;

  const handleVerifyUnconfirmedEmail = React.useCallback(async () => {
    const email = getValues("email").trim();
    if (!email) return;
    try {
      await resendConfirmationMutation.mutateAsync({ email });
    } catch {
      // Proceed to verify-otp so user can see cooldown/retry there
    }
    router.push(
      `${ROUTES.VERIFY_OTP}?${new URLSearchParams({
        email,
        flow: "register",
      }).toString()}`,
    );
  }, [getValues, resendConfirmationMutation, router]);

  const onSubmit = async (values: LoginFormValues) => {
    setSubmitState("loading");
    try {
      const response = await loginMutation.mutateAsync({
        email: values.email.trim(),
        password: values.password,
        rememberMe: values.rememberMe,
      });

      const user = mapAuthResponseToUser(response);
      if (user.role === "Administrator") {
        setSubmitState("error");
        notifyAuthError(
          new ApiClientError({
            message:
              "يرجى استخدام بوابة دخول الإدارة المخصصة لتسجيل دخول حسابات المديرين.",
            status: 403,
            code: "FORBIDDEN",
          }),
        );
        return;
      }

      setSubmitState("success");
      authDraftStorage.clearLoginDraft();
      const defaultDest = getDashboardRouteForRole(user.role);
      const safeRedirect =
        redirectParam &&
        redirectParam.startsWith("/") &&
        !redirectParam.startsWith("//") &&
        !redirectParam.startsWith("/admin")
          ? redirectParam
          : defaultDest;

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
          onVerifyEmail: handleVerifyUnconfirmedEmail,
          onRetry: () => handleSubmit(onSubmit, notifyValidationErrors)(),
        });
      }
    }
  };

  return (
    <div className="flex flex-col gap-5 py-1">
      <h1 className="text-center font-heading text-2xl sm:text-[28px] font-extrabold text-text-primary">
        تسجيل الدخول
      </h1>

      <form
        onSubmit={handleSubmit(onSubmit, notifyValidationErrors)}
        noValidate
        className="flex flex-col gap-4"
      >
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="login-email" required>
            البريد الإلكتروني
          </Label>
          <EmailInput
            id="login-email"
            placeholder="name@example.com"
            disabled={isPending || submitState === "success"}
            className="h-11"
            aria-required="true"
            aria-invalid={Boolean(errors.email) || undefined}
            {...register("email")}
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
            disabled={isPending || submitState === "success"}
            className="h-11"
            aria-required="true"
            aria-invalid={Boolean(errors.password) || undefined}
            {...register("password")}
          />
        </div>

        <div className="pt-0.5">
          <Checkbox
            label="تذكرني على هذا الجهاز"
            disabled={isPending || submitState === "success"}
            {...register("rememberMe")}
          />
        </div>

        <AnimatedSubmitButton
          size="lg"
          submitState={isPending ? "loading" : submitState}
          loadingLabel="جاري تسجيل الدخول..."
          successLabel="تم تسجيل الدخول"
          className="mt-1 h-11 w-full text-[15px] shadow-md"
        >
          تسجيل الدخول
        </AnimatedSubmitButton>
      </form>

      <div className="flex flex-col items-center gap-2.5 text-center">
        <Link
          href={ROUTES.FORGOT_PASSWORD}
          className="text-xs sm:text-sm font-medium text-text-secondary underline-offset-4 hover:underline [.auth-scenic_&]:text-white/90 [.auth-scenic_&]:hover:text-[#F1A37F] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary/40 rounded-sm"
        >
          نسيت كلمة المرور؟
        </Link>

        <p className="text-xs sm:text-sm text-text-secondary">
          ليس لديك حساب بعد؟{" "}
          <Link
            href={ROUTES.REGISTER}
            className="font-semibold text-primary hover:underline [.auth-scenic_&]:text-[#F1A37F] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary/40 rounded-sm"
          >
            إنشاء حساب جديد
          </Link>
        </p>

        <p className="pt-1 text-[11px] leading-relaxed text-text-muted">
          بتسجيل دخولك فإنك توافق على شروط الخدمة وسياسة الخصوصية لمنصة حِرفي.
        </p>
      </div>
    </div>
  );
}
