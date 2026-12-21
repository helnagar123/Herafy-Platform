"use client";

import { Check } from "lucide-react";
import { cn } from "@/lib/utils";

export interface StepItem {
  id: number;
  label: string;
}

interface AnimatedStepperProps {
  steps: StepItem[];
  currentStep: number;
  ariaLabel?: string;
  className?: string;
}

/**
 * Reusable RTL-aware animated multi-step progress indicator (Animation #8).
 */
export function AnimatedStepper({
  steps,
  currentStep,
  ariaLabel = "مراحل العملية",
  className,
}: AnimatedStepperProps) {
  const maxStep = steps.length;
  const progressRatio =
    maxStep <= 1
      ? 100
      : Math.max(0, Math.min(100, ((currentStep - 1) / (maxStep - 1)) * 100));

  return (
    <div
      className={cn("mb-3", className)}
      aria-label={ariaLabel}
      role="group"
    >
      <div className="relative flex items-start justify-between">
        <div
          aria-hidden="true"
          className="absolute top-3.5 inset-x-6 h-0.5 bg-border"
        />
        <div
          aria-hidden="true"
          className="absolute top-3.5 start-6 h-0.5 bg-primary transition-[width] duration-300 ease-[cubic-bezier(0.22,1,0.36,1)]"
          style={{
            width: `calc(${progressRatio}% - ${progressRatio === 0 ? 0 : 24}px)`,
          }}
        />

        {steps.map(({ id, label }) => {
          const isDone = id < currentStep || currentStep > maxStep;
          const isActive = id === currentStep;

          return (
            <div
              key={id}
              aria-current={isActive ? "step" : undefined}
              className="relative z-10 flex flex-col items-center gap-1.5 text-center"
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
                  <Check
                    className="h-3.5 w-3.5 stroke-[3] animate-herafy-pop-in"
                    aria-hidden="true"
                  />
                ) : (
                  id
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
