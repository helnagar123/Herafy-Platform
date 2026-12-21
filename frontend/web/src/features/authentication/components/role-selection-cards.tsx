"use client";

import { Check, Home, Wrench } from "lucide-react";
import { cn } from "@/lib/utils";
import type { RegisterableRole } from "../types/auth.types";

interface RoleOption {
  value: RegisterableRole;
  title: string;
  subtitle: string;
  icon: typeof Home;
}

const ROLE_OPTIONS: RoleOption[] = [
  {
    value: "Client",
    title: "حساب عميل",
    subtitle: "صاحب منزل / شقة",
    icon: Home,
  },
  {
    value: "ServiceProvider",
    title: "حساب مقدم خدمة",
    subtitle: "حرفي أو مقاول",
    icon: Wrench,
  },
];

interface RoleSelectionCardsProps {
  value: RegisterableRole;
  onChange: (value: RegisterableRole) => void;
  disabled?: boolean;
  error?: string;
}

/**
 * Interactive single-selection Role Cards (Animation #12).
 */
export function RoleSelectionCards({
  value,
  onChange,
  disabled = false,
  error,
}: RoleSelectionCardsProps) {
  return (
    <fieldset className="flex flex-col gap-1.5" disabled={disabled}>
      <legend className="mb-1 text-[13px] font-medium text-text-primary">
        نوع الحساب
      </legend>

      <div className="grid grid-cols-2 gap-3">
        {ROLE_OPTIONS.map((option) => {
          const isSelected = value === option.value;
          const Icon = option.icon;

          return (
            <label
              key={option.value}
              className={cn(
                "group relative flex cursor-pointer items-center gap-3 rounded-lg border px-3.5 py-2.5 transition-[background-color,border-color,box-shadow,transform] duration-240 ease-[cubic-bezier(0.22,1,0.36,1)] active:scale-[0.98] focus-within:ring-2 focus-within:ring-primary/35",
                isSelected
                  ? "scale-[1.015] border-primary bg-primary-tint shadow-[0_4px_12px_rgba(182,93,58,0.14)] [.auth-scenic_&]:bg-white [.auth-scenic_&]:shadow-md"
                  : "border-border bg-surface hover:border-primary/45 hover:bg-primary-tint/40 [.auth-scenic_&]:border-white/25 [.auth-scenic_&]:bg-black/35 [.auth-scenic_&]:hover:bg-black/50",
                disabled && "cursor-not-allowed opacity-60",
              )}
            >
              <input
                type="radio"
                name="accountRole"
                value={option.value}
                checked={isSelected}
                onChange={() => onChange(option.value)}
                disabled={disabled}
                className="sr-only"
              />

              <span
                aria-hidden="true"
                className={cn(
                  "flex h-9 w-9 shrink-0 items-center justify-center rounded-md transition-[background-color,color,transform] duration-240",
                  isSelected
                    ? "bg-primary text-primary-foreground scale-105"
                    : "bg-surface-muted text-text-secondary group-hover:text-primary [.auth-scenic_&]:bg-white/15 [.auth-scenic_&]:text-white",
                )}
              >
                <Icon className="h-4 w-4" />
              </span>

              <span className="flex min-w-0 flex-1 flex-col">
                <span
                  className={cn(
                    "text-sm font-semibold leading-tight",
                    isSelected
                      ? "text-text-primary [.auth-scenic_&]:text-[#292521]"
                      : "text-text-primary [.auth-scenic_&]:text-white",
                  )}
                >
                  {option.title}
                </span>
                <span
                  className={cn(
                    "text-[11px] leading-snug",
                    isSelected
                      ? "text-text-secondary [.auth-scenic_&]:text-[#77716B]"
                      : "text-text-secondary [.auth-scenic_&]:text-white/75",
                  )}
                >
                  {option.subtitle}
                </span>
              </span>

              {isSelected && (
                <span
                  aria-hidden="true"
                  className="animate-herafy-pop-in flex h-5 w-5 shrink-0 items-center justify-center rounded-full bg-primary text-primary-foreground"
                >
                  <Check className="h-3 w-3 stroke-[3]" />
                </span>
              )}
            </label>
          );
        })}
      </div>

      {error && (
        <p role="alert" className="text-xs font-medium text-error">
          {error}
        </p>
      )}
    </fieldset>
  );
}
