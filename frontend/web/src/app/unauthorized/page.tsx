"use client";

import Link from "next/link";
import { ShieldAlert } from "lucide-react";
import { HerafyLogo } from "@/components/shared/herafy-logo";
import { buttonVariants } from "@/components/ui/button";
import { Card, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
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
    <div className="flex min-h-screen flex-col items-center justify-center bg-background px-4 py-12">
      <header className="mb-6">
        <HerafyLogo size="lg" />
      </header>

      <main className="w-full max-w-[460px]">
        <Card className="animate-herafy-card-enter flex flex-col items-center gap-4 p-8 text-center">
          <div className="flex h-14 w-14 items-center justify-center rounded-xl bg-warning-bg text-warning">
            <ShieldAlert className="h-7 w-7" aria-hidden="true" />
          </div>

          <CardHeader className="items-center text-center">
            <CardTitle>غير مصرح لك بالوصول إلى هذه الصفحة</CardTitle>
            <CardDescription>
              لا يملك حسابك الحالي صلاحية الوصول إلى لوحة التحكم المطلوبة. يرجى
              العودة إلى المسار المخصص لدورك.
            </CardDescription>
          </CardHeader>

          <Link
            href={returnHref}
            className={cn(
              buttonVariants({ variant: "primary", size: "lg" }),
              "mt-2 w-full",
            )}
          >
            {returnLabel}
          </Link>
        </Card>
      </main>
    </div>
  );
}
