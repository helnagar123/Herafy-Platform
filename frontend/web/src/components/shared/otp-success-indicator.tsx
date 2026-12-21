"use client";

interface OtpSuccessIndicatorProps {
  message: string;
}

/**
 * Animated SVG stroke-drawn checkmark inside a green circle (Animation #6).
 */
export function OtpSuccessIndicator({ message }: OtpSuccessIndicatorProps) {
  return (
    <div
      role="status"
      aria-label={message}
      className="animate-herafy-pop-in flex flex-col items-center justify-center py-2"
    >
      <div className="flex h-12 w-12 items-center justify-center rounded-full bg-success-bg text-success [.auth-scenic_&]:border [.auth-scenic_&]:border-emerald-400/35 [.auth-scenic_&]:bg-emerald-500/20 [.auth-scenic_&]:text-emerald-300">
        <svg
          className="h-7 w-7"
          viewBox="0 0 24 24"
          fill="none"
          aria-hidden="true"
        >
          <path
            d="M5 13l4 4L19 7"
            stroke="currentColor"
            strokeWidth="2.5"
            strokeLinecap="round"
            strokeLinejoin="round"
            className="animate-herafy-stroke-draw"
          />
        </svg>
      </div>
    </div>
  );
}
