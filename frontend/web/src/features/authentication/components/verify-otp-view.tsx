"use client";

import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { MailWarning } from "lucide-react";
import { buttonVariants } from "@/components/ui/button";
import { CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { ROUTES } from "@/config/app.config";
import { OtpVerificationCard } from "@/features/authentication";
import { authDraftStorage } from "@/features/authentication/services/auth-draft-storage";
import { cn } from "@/lib/utils";

export function VerifyOtpView() {
  const router = useRouter();
  const searchParams = useSearchParams();

  const email = searchParams.get("email")?.trim() ?? "";
  const flow = searchParams.get("flow") ?? "register";
  const cooldownParam = Number(searchParams.get("cooldown"));
  const initialCooldown =
    Number.isFinite(cooldownParam) && cooldownParam > 0 ? cooldownParam : 60;

  if (!email) {
    return (
      <div className="flex flex-col items-center gap-4 text-center">
        <div className="flex h-12 w-12 items-center justify-center rounded-xl border border-amber-400/35 bg-amber-500/20 text-amber-300">
          <MailWarning className="h-6 w-6" aria-hidden="true" />
        </div>
        <CardHeader className="items-center text-center">
          <CardTitle className="text-xl">البريد الإلكتروني غير محدد</CardTitle>
          <CardDescription className="text-center">
            يرجى بدء عملية التسجيل أو تسجيل الدخول أولاً لإرسال رمز التحقق.
          </CardDescription>
        </CardHeader>
        <Link
          href={ROUTES.REGISTER}
          className={cn(
            buttonVariants({ variant: "primary", size: "md" }),
            "w-full shadow-md",
          )}
        >
          العودة إلى إنشاء حساب
        </Link>
      </div>
    );
  }

  return (
    <OtpVerificationCard
      email={email}
      purpose="registration"
      showRegistrationProgress={flow === "register"}
      initialCooldownSeconds={initialCooldown}
      onVerified={() => {
        authDraftStorage.clearRegisterDraft();
        router.replace(`${ROUTES.LOGIN}?confirmed=1`);
      }}
      footerSlot={
        <p className="text-center text-sm text-text-secondary">
          <Link
            href={ROUTES.REGISTER}
            className="font-medium text-text-secondary hover:text-primary hover:underline [.auth-scenic_&]:text-white/85 [.auth-scenic_&]:hover:text-[#F1A37F]"
          >
            تعديل بيانات الحساب
          </Link>
        </p>
      }
    />
  );
}
