"use client";

import * as React from "react";
import Image from "next/image";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { ShieldCheck } from "lucide-react";
import { AuthBackground } from "@/components/shared/auth-background";
import { HerafyLogo } from "@/components/shared/herafy-logo";
import { Badge } from "@/components/ui/badge";
import { ROUTES } from "@/config/app.config";
import { cn } from "@/lib/utils";

interface AuthShellProps {
  children: React.ReactNode;
  variant?: "default" | "admin";
}

export function AuthShell({ children, variant = "default" }: AuthShellProps) {
  const pathname = usePathname();
  const [navState, setNavState] = React.useState({
    current: pathname,
    prev: pathname,
  });

  if (pathname !== navState.current) {
    setNavState({
      current: pathname,
      prev: navState.current,
    });
  }

  const isLogin = pathname === ROUTES.LOGIN;
  const isRegister = pathname === ROUTES.REGISTER;
  const showAuthToggle = variant === "default" && (isLogin || isRegister);

  // Animation #1: Directional 3D Card Flip between /login and /register only
  const cardAnimationClass =
    variant === "admin"
      ? "animate-herafy-card-enter"
      : navState.prev === ROUTES.LOGIN && pathname === ROUTES.REGISTER
        ? "animate-herafy-card-flip"
        : navState.prev === ROUTES.REGISTER && pathname === ROUTES.LOGIN
          ? "animate-herafy-card-flip-reverse"
          : pathname === ROUTES.REGISTER || pathname === ROUTES.LOGIN
            ? "animate-herafy-card-flip"
            : "animate-herafy-card-enter";

  return (
    <div className="relative flex min-h-screen w-full flex-col items-center justify-start overflow-x-hidden px-4 pt-[clamp(2rem,7vh,4.25rem)] pb-6 sm:px-6">
      {/* Full-Viewport Scenic Background + Balanced Center Scrim */}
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
          className="absolute inset-0 bg-[radial-gradient(ellipse_at_center,rgba(18,13,10,0.72)_0%,rgba(14,10,8,0.82)_100%)]"
        />
      </div>

      <AuthBackground />

      {/* Centered Static Top-of-Page Logo (No Box Background) + Stationary Toggle / Admin Badge */}
      <header className="relative z-10 mb-4 flex w-full max-w-[540px] flex-col items-center gap-2.5">
        <HerafyLogo size="md" className="drop-shadow-[0_2px_10px_rgba(0,0,0,0.55)]" />

        <div className="flex min-h-[42px] w-full items-center justify-center">
          {variant === "admin" ? (
            <Badge
              variant="primary"
              className="gap-1.5 border border-white/25 bg-black/45 px-3.5 py-1.5 text-white shadow-sm backdrop-blur-xs"
            >
              <ShieldCheck className="h-3.5 w-3.5 text-[#F1A37F]" aria-hidden="true" />
              <span>بوابة الإدارة المعتمدة</span>
            </Badge>
          ) : (
            showAuthToggle && (
              <div
                role="tablist"
                aria-label="التبديل بين تسجيل الدخول وإنشاء حساب"
                className="grid w-full max-w-[330px] grid-cols-2 rounded-xl border border-white/25 bg-white/95 p-1 shadow-lg backdrop-blur-xs"
              >
                <Link
                  href={ROUTES.LOGIN}
                  role="tab"
                  aria-selected={isLogin}
                  className={cn(
                    "rounded-lg py-1.5 text-center text-xs sm:text-sm font-semibold transition-colors duration-200 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary/40",
                    isLogin
                      ? "bg-primary text-white shadow-xs"
                      : "text-[#77716B] hover:text-[#292521]",
                  )}
                >
                  تسجيل الدخول
                </Link>
                <Link
                  href={ROUTES.REGISTER}
                  role="tab"
                  aria-selected={isRegister}
                  className={cn(
                    "rounded-lg py-1.5 text-center text-xs sm:text-sm font-semibold transition-colors duration-200 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary/40",
                    isRegister
                      ? "bg-primary text-white shadow-xs"
                      : "text-[#77716B] hover:text-[#292521]",
                  )}
                >
                  إنشاء حساب جديد
                </Link>
              </div>
            )
          )}
        </div>
      </header>

      {/* Centered Single-Column Auth Form Tightly Paired Under Static Header */}
      <main className="relative z-10 mx-auto flex w-full max-w-[540px] flex-col items-center px-2 py-1 sm:px-4 [perspective:1400px]">
        <div
          key={pathname}
          className={cn(
            "auth-scenic mx-auto flex w-full flex-col justify-center rounded-2xl bg-black/30 p-5 backdrop-blur-xs sm:p-6 lg:bg-transparent lg:p-2 lg:backdrop-blur-none",
            cardAnimationClass,
          )}
        >
          {children}
        </div>
      </main>
    </div>
  );
}
