"use client";

import { Mail, Send } from "lucide-react";

interface EmailDeliveryAnimationProps {
  message: string;
}

/**
 * Animated envelope dispatch feedback (Animation #9).
 * Rendered only after Backend confirms request acceptance.
 */
export function EmailDeliveryAnimation({ message }: EmailDeliveryAnimationProps) {
  return (
    <div
      role="status"
      aria-live="polite"
      className="animate-herafy-alert-enter flex items-center gap-3 rounded-lg border border-primary/25 bg-primary-tint px-3.5 py-2.5 text-xs text-text-primary"
    >
      <div className="relative flex h-8 w-10 shrink-0 items-center justify-center">
        <Send
          aria-hidden="true"
          className="animate-herafy-envelope-fly h-4 w-4 text-primary"
        />
        <Mail
          aria-hidden="true"
          className="absolute end-0 bottom-0.5 h-3 w-3 text-primary/60"
        />
      </div>
      <span className="leading-relaxed font-medium">{message}</span>
    </div>
  );
}
