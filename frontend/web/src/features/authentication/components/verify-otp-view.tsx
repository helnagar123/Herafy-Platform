"use client";

import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { FormAlert } from "@/components/shared/form-alert";
import { buttonVariants } from "@/components/ui/button";
import { ROUTES } from "@/config/app.config";
import {
  getDashboardRouteForRole,
  OtpVerificationCard,
} from "@/features/authentication";
import { cn } from "@/lib/utils";

export function VerifyOtpView() {
  const router = useRouter();
  const searchParams = useSearchParams();

  const phoneNumber = searchParams.get("phone")?.trim() ?? "";
  const flow = searchParams.get("flow") ?? "register";
  const cooldownParam = Number(searchParams.get("cooldown"));
  const initialCooldown =
    Number.isFinite(cooldownParam) && cooldownParam > 0 ? cooldownParam : 60;

  if (!phoneNumber) {
    return (
      <div className="flex flex-col gap-4">
        <FormAlert
          variant="warning"
          title="رقم الهاتف غير محدد"
          description="يرجى بدء عملية التسجيل أو تسجيل الدخول أولاً لإرسال رمز التحقق."
        />
        <Link
          href={ROUTES.REGISTER}
          className={cn(buttonVariants({ variant: "primary", size: "md" }), "w-full")}
        >
          العودة إلى إنشاء حساب
        </Link>
      </div>
    );
  }

  return (
    <OtpVerificationCard
      phoneNumber={phoneNumber}
      purpose="registration"
      showRegistrationProgress={flow === "register"}
      initialCooldownSeconds={initialCooldown}
      onVerified={(result) => {
        if (result.accessToken && result.user) {
          router.replace(getDashboardRouteForRole(result.user.role));
        } else {
          router.replace(ROUTES.LOGIN);
        }
      }}
      footerSlot={
        <p className="text-center text-sm text-text-secondary">
          <Link
            href={ROUTES.REGISTER}
            className="font-medium text-text-secondary hover:text-primary hover:underline"
          >
            تعديل رقم الهاتف
          </Link>
        </p>
      }
    />
  );
}
