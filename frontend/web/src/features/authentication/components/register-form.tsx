"use client";

import * as React from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { zodResolver } from "@hookform/resolvers/zod";
import { User } from "lucide-react";
import { Controller, useForm, useWatch } from "react-hook-form";
import {
  AnimatedSubmitButton,
  type SubmitButtonState,
} from "@/components/shared/animated-submit-button";
import { EmailInput } from "@/components/shared/email-input";
import { PasswordInput } from "@/components/shared/password-input";
import { PhoneInput } from "@/components/shared/phone-input";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { ROUTES } from "@/config/app.config";
import { ApiClientError } from "@/types/api.types";
import { useRegisterMutation } from "../hooks/use-auth-mutations";
import {
  registerSchema,
  type RegisterFormValues,
} from "../schemas/auth.schemas";
import { translateBackendMessageToArabic } from "../services/auth.error-mapper";
import { authDraftStorage } from "../services/auth-draft-storage";
import {
  notifyAuthError,
  notifyEmailDelivery,
  notifyFieldErrorsFromApi,
  notifyValidationErrors,
} from "../services/auth-toast";
import { toBackendRole } from "../services/route-helpers";
import { PasswordStrengthMeter } from "./password-strength-meter";
import { RegistrationProgress } from "./registration-progress";
import { RoleSelectionCards } from "./role-selection-cards";

export function RegisterForm() {
  const router = useRouter();
  const registerMutation = useRegisterMutation();
  const [submitState, setSubmitState] =
    React.useState<SubmitButtonState>("idle");

  const {
    register,
    control,
    handleSubmit,
    setError,
    reset,
    formState: { errors, isSubmitting },
  } = useForm<RegisterFormValues>({
    resolver: zodResolver(registerSchema),
    defaultValues: {
      role: "Client",
      fullName: "",
      email: "",
      phoneNumber: "",
      password: "",
      confirmPassword: "",
    },
  });

  const watchedValues = useWatch({ control });
  const hydratedRef = React.useRef(false);

  React.useEffect(() => {
    if (!hydratedRef.current) {
      hydratedRef.current = true;
      const draft = authDraftStorage.getRegisterDraft();
      if (
        draft.role !== "Client" ||
        draft.fullName ||
        draft.email ||
        draft.phoneNumber ||
        draft.password ||
        draft.confirmPassword
      ) {
        reset(draft);
      }
      return;
    }
    authDraftStorage.saveRegisterDraft({
      role: watchedValues.role,
      fullName: watchedValues.fullName,
      email: watchedValues.email,
      phoneNumber: watchedValues.phoneNumber,
      password: watchedValues.password,
      confirmPassword: watchedValues.confirmPassword,
    });
  }, [reset, watchedValues]);

  const watchedPassword = watchedValues.password ?? "";
  const isPending = isSubmitting || registerMutation.isPending;

  const onSubmit = async (values: RegisterFormValues) => {
    setSubmitState("loading");
    try {
      const result = await registerMutation.mutateAsync({
        fullName: values.fullName.trim(),
        email: values.email.trim(),
        phoneNumber: values.phoneNumber,
        password: values.password,
        role: toBackendRole(values.role),
      });

      setSubmitState("success");
      notifyEmailDelivery(
        "تم إرسال رمز التحقق",
        "تم إرسال رمز التحقق إلى بريدك الإلكتروني، جاري التحويل...",
      );

      const targetEmail = result.email || values.email.trim();
      const params = new URLSearchParams({
        email: targetEmail,
        flow: "register",
      });
      setTimeout(() => {
        router.push(`${ROUTES.VERIFY_OTP}?${params.toString()}`);
      }, 450);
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
          if (lower === "fullname") setError("fullName", { message: msg });
          else if (lower === "email") setError("email", { message: msg });
          else if (lower === "phonenumber") setError("phoneNumber", { message: msg });
          else if (lower === "password") setError("password", { message: msg });
          else if (lower === "role") setError("role", { message: msg });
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
    <div className="flex flex-col gap-2.5">
      <h1 className="text-center font-heading text-2xl sm:text-[28px] font-extrabold text-text-primary">
        إنشاء حساب جديد
      </h1>

      <RegistrationProgress currentStage={1} />

      <form
        onSubmit={handleSubmit(onSubmit, notifyValidationErrors)}
        noValidate
        className="flex flex-col gap-2.5"
      >
        <Controller
          control={control}
          name="role"
          render={({ field }) => (
            <RoleSelectionCards
              value={field.value}
              onChange={field.onChange}
              disabled={isPending || submitState === "success"}
              error={errors.role?.message}
            />
          )}
        />

        {/* Row 1: Full Name + Phone Number */}
        <div className="grid grid-cols-1 gap-2.5 sm:grid-cols-2">
          <div className="flex flex-col gap-1">
            <Label htmlFor="register-fullname" required>
              الاسم بالكامل
            </Label>
            <div className="group relative">
              <Input
                id="register-fullname"
                autoComplete="name"
                placeholder="أحمد محمد علي"
                disabled={isPending || submitState === "success"}
                className="h-10 sm:h-11 pe-10"
                aria-required="true"
                aria-invalid={Boolean(errors.fullName) || undefined}
                {...register("fullName")}
              />
              <User
                aria-hidden="true"
                className="pointer-events-none absolute end-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#A19A93] transition-colors duration-150 group-focus-within:text-primary"
              />
            </div>
          </div>

          <div className="flex flex-col gap-1">
            <Label htmlFor="register-phone" required>
              رقم الهاتف
            </Label>
            <PhoneInput
              id="register-phone"
              placeholder="01019482731"
              disabled={isPending || submitState === "success"}
              className="h-10 sm:h-11"
              aria-required="true"
              aria-invalid={Boolean(errors.phoneNumber) || undefined}
              {...register("phoneNumber")}
            />
          </div>
        </div>

        {/* Row 2: Email */}
        <div className="flex flex-col gap-1">
          <Label htmlFor="register-email" required>
            البريد الإلكتروني
          </Label>
          <EmailInput
            id="register-email"
            placeholder="name@example.com"
            disabled={isPending || submitState === "success"}
            className="h-10 sm:h-11"
            aria-required="true"
            aria-invalid={Boolean(errors.email) || undefined}
            {...register("email")}
          />
        </div>

        {/* Row 3: Password + Confirm Password */}
        <div className="grid grid-cols-1 gap-2.5 sm:grid-cols-2">
          <div className="flex flex-col gap-1">
            <Label htmlFor="register-password" required>
              كلمة المرور
            </Label>
            <PasswordInput
              id="register-password"
              autoComplete="new-password"
              placeholder="••••••••••••"
              disabled={isPending || submitState === "success"}
              className="h-10 sm:h-11"
              aria-required="true"
              aria-invalid={Boolean(errors.password) || undefined}
              {...register("password")}
            />
          </div>

          <div className="flex flex-col gap-1">
            <Label htmlFor="register-confirm-password" required>
              تأكيد كلمة المرور
            </Label>
            <PasswordInput
              id="register-confirm-password"
              autoComplete="new-password"
              placeholder="••••••••••••"
              disabled={isPending || submitState === "success"}
              className="h-10 sm:h-11"
              aria-required="true"
              aria-invalid={Boolean(errors.confirmPassword) || undefined}
              {...register("confirmPassword")}
            />
          </div>
        </div>

        <PasswordStrengthMeter password={watchedPassword} />

        <AnimatedSubmitButton
          size="lg"
          submitState={isPending ? "loading" : submitState}
          loadingLabel="جاري إنشاء الحساب..."
          successLabel="تم إنشاء الحساب"
          className="mt-1 h-11 w-full text-[15px] shadow-md"
        >
          متابعة وتأكيد البريد الإلكتروني
        </AnimatedSubmitButton>
      </form>

      <p className="text-center text-xs sm:text-sm text-text-secondary">
        لديك حساب بالفعل؟{" "}
        <Link
          href={ROUTES.LOGIN}
          className="font-semibold text-primary hover:underline [.auth-scenic_&]:text-[#F1A37F] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary/40 rounded-sm"
        >
          تسجيل الدخول
        </Link>
      </p>
    </div>
  );
}
