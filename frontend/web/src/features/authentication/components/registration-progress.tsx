"use client";

import { Check } from "lucide-react";
import { cn } from "@/lib/utils";

export type RegistrationStage = 1 | 2 | 3;

interface RegistrationProgressProps {
  currentStage: RegistrationStage;
}

const STAGES: Array<{ stage: RegistrationStage; label: string }> = [
  { stage: 1, label: "بيانات الحساب" },
  { stage: 2, label: "التحقق من الحساب" },
  { stage: 3, label: "اكتمال التسجيل" },
];

export function RegistrationProgress({
  currentStage,
}: RegistrationProgressProps) {
  const progressRatio = currentStage === 1 ? 0 : currentStage === 2 ? 50 : 100;

  return (
    <div
      className="mb-1.5"
      aria-label="مراحل إنشاء الحساب"
      role="group"
    >
      <div className="relative flex items-start justify-between">
        {/* Background track */}
        <div
          aria-hidden="true"
          className="absolute top-3.5 inset-x-6 h-0.5 bg-border"
        />
        {/* Animated active track (origin-right for RTL start) */}
        <div
          aria-hidden="true"
          className="absolute top-3.5 start-6 h-0.5 bg-primary transition-[width] duration-300 ease-[cubic-bezier(0.22,1,0.36,1)]"
          style={{ width: `calc(${progressRatio}% - ${progressRatio === 0 ? 0 : 24}px)` }}
        />

        {STAGES.map(({ stage, label }) => {
          const isDone = stage < currentStage || currentStage === 3;
          const isActive = stage === currentStage && currentStage !== 3;

          return (
            <div
              key={stage}
              aria-current={isActive ? "step" : undefined}
              className="relative z-10 flex flex-col items-center gap-1 text-center"
            >
              <span
                className={cn(
                  "flex h-7 w-7 items-center justify-center rounded-full border text-xs font-bold transition-[background-color,border-color,color,transform] duration-240 ease-[cubic-bezier(0.22,1,0.36,1)]",
                  isDone
                    ? "border-success bg-success text-white"
                    : isActive
                      ? "scale-105 border-primary bg-primary text-primary-foreground ring-4 ring-primary-light [.auth-scenic_&]:ring-primary/35"
                      : "border-border bg-surface text-text-muted [.auth-scenic_&]:bg-black/50 [.auth-scenic_&]:text-white/80",
                )}
              >
                {isDone ? (
                  <Check className="h-3.5 w-3.5 stroke-[3] animate-herafy-pop-in" aria-hidden="true" />
                ) : (
                  stage
                )}
              </span>
              <span
                className={cn(
                  "text-[11px] font-medium transition-colors duration-200",
                  isDone
                    ? "text-success [.auth-scenic_&]:text-emerald-300"
                    : isActive
                      ? "text-text-primary font-semibold"
                      : "text-text-muted",
                )}
              >
                {label}
              </span>
            </div>
          );
        })}
      </div>
    </div>
  );
}
