"use client";

import * as React from "react";
import { Input, type InputProps } from "@/components/ui/input";
import { cn } from "@/lib/utils";

export type PasswordInputProps = Omit<InputProps, "type">;

/**
 * Animated password reveal input (Animation #2).
 * Smoothly animates the eye/slash SVG, preserves input value & cursor selection,
 * and avoids layout shift.
 */
export const PasswordInput = React.forwardRef<
  HTMLInputElement,
  PasswordInputProps
>(({ className, disabled, ...props }, ref) => {
  const [visible, setVisible] = React.useState(false);
  const localRef = React.useRef<HTMLInputElement | null>(null);

  const setRefs = React.useCallback(
    (node: HTMLInputElement | null) => {
      localRef.current = node;
      if (typeof ref === "function") {
        ref(node);
      } else if (ref) {
        ref.current = node;
      }
    },
    [ref],
  );

  const handleToggle = () => {
    const input = localRef.current;
    const start = input?.selectionStart ?? null;
    const end = input?.selectionEnd ?? null;

    setVisible((prev) => !prev);

    if (input && start !== null && end !== null) {
      window.requestAnimationFrame(() => {
        if (document.activeElement === input) {
          input.setSelectionRange(start, end);
        }
      });
    }
  };

  return (
    <div className="group relative">
      <Input
        ref={setRefs}
        type={visible ? "text" : "password"}
        disabled={disabled}
        className={cn("pe-11 transition-colors duration-150", className)}
        {...props}
      />
      <button
        type="button"
        disabled={disabled}
        onClick={handleToggle}
        aria-label={visible ? "إخفاء كلمة المرور" : "إظهار كلمة المرور"}
        aria-pressed={visible}
        className={cn(
          "absolute end-1.5 top-1/2 flex h-7 w-7 -translate-y-1/2 items-center justify-center rounded-md transition-[background-color,color,transform] duration-150 active:scale-90 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary/40 disabled:pointer-events-none disabled:opacity-50 cursor-pointer",
          visible
            ? "bg-primary-light text-primary"
            : "text-[#77716B] hover:bg-[#F5F2EE] hover:text-[#292521]",
        )}
      >
        <svg
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          strokeWidth="2"
          strokeLinecap="round"
          strokeLinejoin="round"
          aria-hidden="true"
          className="h-4 w-4 transition-transform duration-200"
        >
          <path d="M2.062 12.348a1 1 0 0 1 0-.696 10.75 10.75 0 0 1 19.876 0 1 1 0 0 1 0 .696 10.75 10.75 0 0 1-19.876 0" />
          <circle cx="12" cy="12" r="3" />
          {/* Animated diagonal slash when password is visible */}
          <line
            x1="3"
            y1="3"
            x2="21"
            y2="21"
            className="transition-[stroke-dashoffset,opacity] duration-200 ease-out"
            style={{
              strokeDasharray: 26,
              strokeDashoffset: visible ? 0 : 26,
              opacity: visible ? 1 : 0,
            }}
          />
        </svg>
      </button>
    </div>
  );
});
PasswordInput.displayName = "PasswordInput";
