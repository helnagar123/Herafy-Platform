"use client";

import { cn } from "@/lib/utils";

interface OtpCountdownProps {
  remainingSeconds: number;
  totalSeconds: number;
  disabled: boolean;
  isResending: boolean;
  onResend: () => void;
}

function formatCountdown(seconds: number): string {
  const mins = Math.floor(seconds / 60);
  const secs = seconds % 60;
  return `${String(mins).padStart(2, "0")}:${String(secs).padStart(2, "0")}`;
}

/**
 * Circular OTP resend countdown indicator (Animation #7).
 */
export function OtpCountdown({
  remainingSeconds,
  totalSeconds,
  disabled,
  isResending,
  onResend,
}: OtpCountdownProps) {
  const radius = 12;
  const circumference = 2 * Math.PI * radius;
  const safeTotal = totalSeconds > 0 ? totalSeconds : 60;
  const ratio = Math.max(0, Math.min(1, remainingSeconds / safeTotal));
  const strokeDashoffset = circumference * (1 - ratio);

  return (
    <div className="flex flex-wrap items-center justify-between gap-2 text-xs sm:text-sm">
      <div className="flex items-center gap-2 text-text-secondary">
        {remainingSeconds > 0 ? (
          <>
            <svg
              className="h-7 w-7 -rotate-90 shrink-0"
              viewBox="0 0 32 32"
              aria-hidden="true"
            >
              <circle
                cx="16"
                cy="16"
                r={radius}
                fill="none"
                stroke="currentColor"
                strokeWidth="2.5"
                className="text-border [.auth-scenic_&]:text-white/25"
              />
              <circle
                cx="16"
                cy="16"
                r={radius}
                fill="none"
                stroke="currentColor"
                strokeWidth="2.5"
                strokeLinecap="round"
                strokeDasharray={circumference}
                strokeDashoffset={strokeDashoffset}
                className="text-primary transition-[stroke-dashoffset] duration-700 ease-linear [.auth-scenic_&]:text-[#F1A37F]"
              />
            </svg>
            <span className="tabular-nums">
              يمكنك إعادة الإرسال خلال {formatCountdown(remainingSeconds)}
            </span>
          </>
        ) : (
          <span>لم يصلك الرمز؟</span>
        )}
      </div>

      <button
        type="button"
        disabled={disabled || remainingSeconds > 0 || isResending}
        onClick={onResend}
        className={cn(
          "font-semibold text-primary transition-all duration-150 hover:text-primary-hover disabled:cursor-not-allowed disabled:text-text-muted cursor-pointer [.auth-scenic_&]:text-[#F1A37F] [.auth-scenic_&]:hover:text-white [.auth-scenic_&]:disabled:text-white/45 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary/40 rounded-sm",
          remainingSeconds === 0 && !disabled && "hover:scale-[1.02]",
        )}
      >
        {isResending ? "جاري الإرسال..." : "إعادة إرسال الرمز"}
      </button>
    </div>
  );
}
