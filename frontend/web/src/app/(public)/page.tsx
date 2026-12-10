"use client";

import Link from "next/link";
import { ArrowLeft, ShieldCheck, Wrench } from "lucide-react";
import { HerafyLogo } from "@/components/shared/herafy-logo";
import { buttonVariants } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { ROUTES } from "@/config/app.config";
import {
  getDashboardRouteForRole,
  getRoleLabelAr,
  useAuth,
} from "@/features/authentication";
import { cn } from "@/lib/utils";

export default function PublicHomePage() {
  const { isAuthenticated, user } = useAuth();

  return (
    <div className="flex min-h-screen flex-col bg-background">
      <header className="border-b border-border bg-surface">
        <div className="mx-auto flex h-16 max-w-6xl items-center justify-between px-4 sm:px-6">
          <HerafyLogo size="md" />
          <nav aria-label="التنقل العام" className="flex items-center gap-2.5">
            {isAuthenticated && user ? (
              <Link
                href={getDashboardRouteForRole(user.role)}
                className={buttonVariants({ variant: "primary", size: "sm" })}
              >
                <span>لوحة تحكم {getRoleLabelAr(user.role)}</span>
                <ArrowLeft className="h-4 w-4" aria-hidden="true" />
              </Link>
            ) : (
              <>
                <Link
                  href={ROUTES.LOGIN}
                  className={buttonVariants({ variant: "ghost", size: "sm" })}
                >
                  تسجيل الدخول
                </Link>
                <Link
                  href={ROUTES.REGISTER}
                  className={buttonVariants({ variant: "primary", size: "sm" })}
                >
                  إنشاء حساب جديد
                </Link>
              </>
            )}
          </nav>
        </div>
      </header>

      <main className="flex flex-1 items-center justify-center px-4 py-12">
        <Card className="animate-herafy-card-enter w-full max-w-2xl p-6 sm:p-10 text-center">
          <div className="mx-auto mb-4 flex h-12 w-12 items-center justify-center rounded-xl bg-primary-light text-primary">
            <Wrench className="h-6 w-6" aria-hidden="true" />
          </div>

          <h1 className="font-heading text-3xl sm:text-4xl font-extrabold text-text-primary leading-tight">
            مرحباً بك في منصة حرفي
          </h1>
          <p className="mx-auto mt-3 max-w-lg text-base text-text-secondary leading-relaxed">
            منصة عربية تربط أصحاب المنازل والشقق بأفضل الحرفيين والمقاولين
            المعتمدين في أعمال التشطيب والصيانة.
          </p>

          <div className="mt-8 flex flex-col items-center justify-center gap-3 sm:flex-row">
            {isAuthenticated && user ? (
              <Link
                href={getDashboardRouteForRole(user.role)}
                className={cn(
                  buttonVariants({ variant: "primary", size: "lg" }),
                  "w-full sm:w-auto",
                )}
              >
                <span>الانتقال إلى لوحة التحكم</span>
                <ArrowLeft className="h-4 w-4" aria-hidden="true" />
              </Link>
            ) : (
              <>
                <Link
                  href={ROUTES.REGISTER}
                  className={cn(
                    buttonVariants({ variant: "primary", size: "lg" }),
                    "w-full sm:w-auto",
                  )}
                >
                  إنشاء حساب جديد
                </Link>
                <Link
                  href={ROUTES.LOGIN}
                  className={cn(
                    buttonVariants({ variant: "outline", size: "lg" }),
                    "w-full sm:w-auto",
                  )}
                >
                  تسجيل الدخول
                </Link>
              </>
            )}
          </div>

          <div className="mt-8 flex items-center justify-center gap-2 text-xs text-text-muted">
            <ShieldCheck className="h-4 w-4 text-primary" aria-hidden="true" />
            <span>التسجيل والدخول محميان عبر التحقق برمز SMS</span>
          </div>
        </Card>
      </main>
    </div>
  );
}
