"use client";

import { Check } from "lucide-react";

/**
 * Animated unlock padlock + checkmark reveal for Password Reset Success (Animation #10).
 */
export function PasswordResetSuccessVisual() {
  return (
    <div className="relative flex h-16 w-16 items-center justify-center rounded-2xl bg-success-bg text-success [.auth-scenic_&]:border [.auth-scenic_&]:border-emerald-400/35 [.auth-scenic_&]:bg-emerald-500/20 [.auth-scenic_&]:text-emerald-300">
      <svg
        className="h-8 w-8"
        viewBox="0 0 24 24"
        fill="none"
        aria-hidden="true"
      >
        {/* Lock shackle lifting open */}
        <path
          d="M7 11V7a5 5 0 0 1 10 0v1"
          stroke="currentColor"
          strokeWidth="2"
          strokeLinecap="round"
          className="animate-herafy-lock-shackle"
        />
        {/* Lock body */}
        <rect
          x="5"
          y="11"
          width="14"
          height="10"
          rx="2.5"
          stroke="currentColor"
          strokeWidth="2"
        />
      </svg>
      <span className="animate-herafy-pop-in absolute -bottom-1 -end-1 flex h-6 w-6 items-center justify-center rounded-full bg-success text-white shadow-xs">
        <Check className="h-3.5 w-3.5 stroke-[3]" aria-hidden="true" />
      </span>
    </div>
  );
}
