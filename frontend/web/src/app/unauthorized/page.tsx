"use client";

import Image from "next/image";
import Link from "next/link";
import { ShieldAlert } from "lucide-react";
import { HerafyLogo } from "@/components/shared/herafy-logo";
import { buttonVariants } from "@/components/ui/button";
import { CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { ROUTES } from "@/config/app.config";
import { getDashboardRouteForRole, useAuth } from "@/features/authentication";
import { cn } from "@/lib/utils";

export default function UnauthorizedPage() {
  const { isAuthenticated, user } = useAuth();
  const returnHref =
    isAuthenticated && user ? getDashboardRouteForRole(user.role) : ROUTES.LOGIN;
  const returnLabel =
    isAuthenticated && user ? "العودة إلى لوحتي" : "الانتقال إلى تسجيل الدخول";

  return (
    <div className="relative flex min-h-screen flex-col items-center justify-start overflow-x-hidden px-4 pt-8 pb-10">
      <div className="fixed inset-0 -z-20">
        <Image
          src="/images/herafy-scenic-hero.jpg"
          alt=""
          fill
          sizes="100vw"
          priority
          aria-hidden="true"
          className="object-cover object-center"
        />
        <div
          aria-hidden="true"
          className="absolute inset-0 bg-gradient-to-l from-[#181310]/82 via-[#1D1714]/56 to-[#120E0B]/86"
        />
      </div>

      <header className="mb-8 flex justify-center">
        <HerafyLogo size="md" className="drop-shadow-[0_2px_10px_rgba(0,0,0,0.55)]" />
      </header>

      <main className="auth-scenic my-auto w-full max-w-[460px]">
        <div className="animate-herafy-card-enter flex flex-col items-center gap-4 rounded-2xl border border-white/20 bg-black/40 p-8 text-center shadow-2xl backdrop-blur-sm">
          <div className="flex h-14 w-14 items-center justify-center rounded-xl border border-amber-400/35 bg-amber-500/20 text-amber-300">
            <ShieldAlert className="h-7 w-7" aria-hidden="true" />
          </div>

          <CardHeader className="items-center text-center">
            <CardTitle className="text-xl sm:text-2xl">
              غير مصرح لك بالوصول إلى هذه الصفحة
            </CardTitle>
            <CardDescription className="text-center">
              لا يملك حسابك الحالي صلاحية الوصول إلى لوحة التحكم المطلوبة. يرجى
              العودة إلى المسار المخصص لدورك.
            </CardDescription>
          </CardHeader>

          <Link
            href={returnHref}
            className={cn(
              buttonVariants({ variant: "primary", size: "lg" }),
              "mt-2 w-full shadow-md",
            )}
          >
            {returnLabel}
          </Link>
        </div>
      </main>
    </div>
  );
}
