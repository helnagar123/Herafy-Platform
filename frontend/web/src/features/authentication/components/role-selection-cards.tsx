"use client";

import { cn } from "@/lib/utils";
import type { RegisterableRole } from "../types/auth.types";

interface RoleOption {
  value: RegisterableRole;
  title: string;
  description: string;
}

const ROLE_OPTIONS: RoleOption[] = [
  {
    value: "Client",
    title: "حساب عميل (صاحب شقة / منزل)",
    description:
      "لطلب خدمات التشطيب ومقارنة عروض الأسعار واستخدام حاسبة التكلفة",
  },
  {
    value: "ServiceProvider",
    title: "حساب مقدم خدمة (حرفي أو مقاول)",
    description:
      "لاستقبال الطلبات وتقديم عروض الأسعار وإدارة معرض الأعمال (يتم تحديد التخصص لاحقاً)",
  },
];

interface RoleSelectionCardsProps {
  value: RegisterableRole;
  onChange: (value: RegisterableRole) => void;
  disabled?: boolean;
  error?: string;
}

export function RoleSelectionCards({
  value,
  onChange,
  disabled = false,
  error,
}: RoleSelectionCardsProps) {
  return (
    <fieldset className="flex flex-col gap-2.5" disabled={disabled}>
      <legend className="mb-1 text-[13px] font-medium text-text-primary">
        نوع الحساب
      </legend>

      <div className="flex flex-col gap-2.5">
        {ROLE_OPTIONS.map((option) => {
          const isSelected = value === option.value;

          return (
            <label
              key={option.value}
              className={cn(
                "group relative flex cursor-pointer items-start gap-3 rounded-lg border p-3.5 transition-[background-color,border-color,box-shadow] duration-240 ease-[cubic-bezier(0.22,1,0.36,1)] focus-within:ring-2 focus-within:ring-primary/35",
                isSelected
                  ? "border-primary bg-primary-tint shadow-[0_0_0_1px_rgba(182,93,58,0.12)]"
                  : "border-border bg-surface hover:border-primary/45 hover:bg-primary-tint/40",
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
                  "mt-0.5 flex h-5 w-5 shrink-0 items-center justify-center rounded-full border transition-colors duration-200",
                  isSelected
                    ? "border-primary bg-surface"
                    : "border-border bg-surface group-hover:border-primary/50",
                )}
              >
                <span
                  className={cn(
                    "h-2.5 w-2.5 rounded-full bg-primary transition-transform duration-240 ease-[cubic-bezier(0.22,1,0.36,1)]",
                    isSelected ? "scale-100" : "scale-0",
                  )}
                />
              </span>

              <span className="flex flex-col gap-0.5">
                <span className="text-sm font-semibold text-text-primary leading-snug">
                  {option.title}
                </span>
                <span className="text-xs leading-relaxed text-text-secondary">
                  {option.description}
                </span>
              </span>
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
