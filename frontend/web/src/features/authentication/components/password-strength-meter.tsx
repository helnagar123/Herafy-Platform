"use client";

import * as React from "react";
import { Check } from "lucide-react";
import { cn } from "@/lib/utils";

interface PasswordStrengthMeterProps {
  password: string;
  showWhenEmpty?: boolean;
}

interface StrengthEvaluation {
  score: number;
  label: string;
  barClass: string;
  textClass: string;
  hasMinLength: boolean;
  hasLowercase: boolean;
  hasUppercase: boolean;
  hasDigit: boolean;
}

function evaluatePassword(password: string): StrengthEvaluation {
  const hasMinLength = password.length >= 8;
  const hasLowercase = /[a-z]/.test(password);
  const hasUppercase = /[A-Z]/.test(password);
  const hasDigit = /\d/.test(password);

  const metCount = [
    hasMinLength,
    hasLowercase,
    hasUppercase,
    hasDigit,
  ].filter(Boolean).length;

  if (!password) {
    return {
      score: 0,
      label: "",
      barClass: "bg-border",
      textClass: "text-text-muted",
      hasMinLength,
      hasLowercase,
      hasUppercase,
      hasDigit,
    };
  }

  if (metCount <= 1) {
    return {
      score: 25,
      label: "ضعيفة",
      barClass: "bg-error",
      textClass: "text-error",
      hasMinLength,
      hasLowercase,
      hasUppercase,
      hasDigit,
    };
  }

  if (metCount === 2) {
    return {
      score: 50,
      label: "مقبولة",
      barClass: "bg-warning",
      textClass: "text-warning",
      hasMinLength,
      hasLowercase,
      hasUppercase,
      hasDigit,
    };
  }

  if (metCount === 3) {
    return {
      score: 75,
      label: "جيدة",
      barClass: "bg-primary",
      textClass: "text-primary",
      hasMinLength,
      hasLowercase,
      hasUppercase,
      hasDigit,
    };
  }

  return {
    score: 100,
    label: "قوية",
    barClass: "bg-success",
    textClass: "text-success",
    hasMinLength,
    hasLowercase,
    hasUppercase,
    hasDigit,
  };
}

/**
 * Animated password strength visualization (Animation #3).
 * UX feedback only — Backend Identity rules remain authoritative.
 */
export function PasswordStrengthMeter({
  password,
  showWhenEmpty = false,
}: PasswordStrengthMeterProps) {
  const result = React.useMemo(() => evaluatePassword(password), [password]);

  if (!password && !showWhenEmpty) {
    return null;
  }

  const requirements = [
    { label: "8 أحرف على الأقل", met: result.hasMinLength },
    { label: "حرف إنجليزي صغير (a-z)", met: result.hasLowercase },
    { label: "حرف إنجليزي كبير (A-Z)", met: result.hasUppercase },
    { label: "رقم واحد على الأقل (0-9)", met: result.hasDigit },
  ];

  return (
    <div
      className="animate-herafy-alert-enter flex flex-col gap-1.5 pt-0.5 [.auth-scenic_&]:rounded-lg [.auth-scenic_&]:bg-black/45 [.auth-scenic_&]:px-2.5 [.auth-scenic_&]:py-1.5 [.auth-scenic_&]:backdrop-blur-xs"
      aria-live="polite"
    >
      {password && (
        <>
          <div className="flex items-center justify-between gap-2 text-[11px]">
            <span className="text-text-secondary">قوة كلمة المرور:</span>
            <span
              className={cn(
                "font-semibold transition-colors duration-200 [.auth-scenic_&]:brightness-125",
                result.textClass,
              )}
            >
              {result.label}
            </span>
          </div>

          <div className="h-1.5 w-full overflow-hidden rounded-full bg-surface-muted [.auth-scenic_&]:bg-white/20">
            <div
              className={cn(
                "h-full rounded-full transition-[width,background-color] duration-300 ease-[cubic-bezier(0.22,1,0.36,1)]",
                result.barClass,
              )}
              style={{ width: `${result.score}%` }}
            />
          </div>
        </>
      )}

      <ul className="grid grid-cols-1 gap-1 sm:grid-cols-2">
        {requirements.map((req) => (
          <li
            key={req.label}
            className={cn(
              "inline-flex items-center gap-1 text-[11px] transition-colors duration-200",
              req.met
                ? "text-success font-medium [.auth-scenic_&]:text-emerald-300"
                : "text-text-muted",
            )}
          >
            <span
              aria-hidden="true"
              className={cn(
                "flex h-3.5 w-3.5 items-center justify-center rounded-full border transition-all duration-200",
                req.met
                  ? "border-success bg-success text-white scale-100"
                  : "border-border bg-surface scale-90 [.auth-scenic_&]:bg-white/15",
              )}
            >
              {req.met && <Check className="h-2.5 w-2.5 stroke-[3] animate-herafy-pop-in" />}
            </span>
            <span>{req.label}</span>
          </li>
        ))}
      </ul>
    </div>
  );
}
