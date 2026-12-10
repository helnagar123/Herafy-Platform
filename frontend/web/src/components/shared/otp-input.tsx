"use client";

import * as React from "react";
import { cn } from "@/lib/utils";

const ARABIC_DIGIT_MAP: Record<string, string> = {
  "٠": "0",
  "١": "1",
  "٢": "2",
  "٣": "3",
  "٤": "4",
  "٥": "5",
  "٦": "6",
  "٧": "7",
  "٨": "8",
  "٩": "9",
};

function normalizeDigits(input: string): string {
  return input
    .split("")
    .map((ch) => ARABIC_DIGIT_MAP[ch] ?? ch)
    .filter((ch) => /^[0-9]$/.test(ch))
    .join("");
}

export interface OtpInputProps {
  length?: number;
  value: string;
  onChange: (value: string) => void;
  onComplete?: (code: string) => void;
  disabled?: boolean;
  status?: "idle" | "verifying" | "success" | "error";
  autoFocus?: boolean;
  className?: string;
}

export function OtpInput({
  length = 6,
  value,
  onChange,
  onComplete,
  disabled = false,
  status = "idle",
  autoFocus = true,
  className,
}: OtpInputProps) {
  const inputRefs = React.useRef<Array<HTMLInputElement | null>>([]);
  const lastSubmittedRef = React.useRef<string | null>(null);

  const digits = React.useMemo(() => {
    const clean = normalizeDigits(value).slice(0, length);
    return Array.from({ length }, (_, idx) => clean[idx] ?? "");
  }, [value, length]);

  React.useEffect(() => {
    if (autoFocus && !disabled) {
      inputRefs.current[0]?.focus();
    }
  }, [autoFocus, disabled]);

  React.useEffect(() => {
    if (value.length < length) {
      lastSubmittedRef.current = null;
    }
  }, [value, length]);

  const emitChange = (nextDigits: string[]) => {
    const joined = nextDigits.join("").slice(0, length);
    onChange(joined);

    if (
      joined.length === length &&
      !disabled &&
      lastSubmittedRef.current !== joined
    ) {
      lastSubmittedRef.current = joined;
      onComplete?.(joined);
    }
  };

  const handleChange = (index: number, raw: string) => {
    if (disabled) return;

    const normalized = normalizeDigits(raw);
    if (!normalized) {
      if (raw === "") {
        const next = [...digits];
        next[index] = "";
        emitChange(next);
      }
      return;
    }

    // Handle multi-character input (autofill or fast typing)
    if (normalized.length > 1) {
      const next = [...digits];
      for (let offset = 0; offset < normalized.length && index + offset < length; offset++) {
        next[index + offset] = normalized[offset];
      }
      const nextFocus = Math.min(index + normalized.length, length - 1);
      inputRefs.current[nextFocus]?.focus();
      emitChange(next);
      return;
    }

    const next = [...digits];
    next[index] = normalized;
    emitChange(next);

    if (index < length - 1) {
      inputRefs.current[index + 1]?.focus();
    }
  };

  const handleKeyDown = (
    index: number,
    e: React.KeyboardEvent<HTMLInputElement>,
  ) => {
    if (disabled) return;

    if (e.key === "Backspace") {
      e.preventDefault();
      const next = [...digits];
      if (next[index]) {
        next[index] = "";
        emitChange(next);
        return;
      }
      if (index > 0) {
        next[index - 1] = "";
        emitChange(next);
        inputRefs.current[index - 1]?.focus();
      }
      return;
    }

    if (e.key === "ArrowLeft" && index > 0) {
      e.preventDefault();
      inputRefs.current[index - 1]?.focus();
    } else if (e.key === "ArrowRight" && index < length - 1) {
      e.preventDefault();
      inputRefs.current[index + 1]?.focus();
    }
  };

  const handlePaste = (
    index: number,
    e: React.ClipboardEvent<HTMLInputElement>,
  ) => {
    if (disabled) return;
    e.preventDefault();
    const pasted = normalizeDigits(e.clipboardData.getData("text"));
    if (!pasted) return;

    const next = [...digits];
    const startIndex = pasted.length >= length ? 0 : index;
    for (let offset = 0; offset < pasted.length && startIndex + offset < length; offset++) {
      next[startIndex + offset] = pasted[offset];
    }

    const targetFocus = Math.min(startIndex + pasted.length, length - 1);
    inputRefs.current[targetFocus]?.focus();
    emitChange(next);
  };

  return (
    <div
      dir="ltr"
      role="group"
      aria-label={`رمز التحقق المكون من ${length} أرقام`}
      className={cn(
        "grid grid-cols-6 gap-2 sm:gap-2.5",
        status === "error" && "animate-herafy-otp-shake",
        className,
      )}
    >
      {digits.map((digit, index) => (
        <input
          key={index}
          ref={(el) => {
            inputRefs.current[index] = el;
          }}
          type="text"
          inputMode="numeric"
          pattern="[0-9]*"
          autoComplete={index === 0 ? "one-time-code" : "off"}
          maxLength={length}
          disabled={disabled}
          value={digit}
          aria-label={`الرقم ${index + 1} من ${length}`}
          aria-invalid={status === "error" || undefined}
          onChange={(e) => handleChange(index, e.target.value)}
          onKeyDown={(e) => handleKeyDown(index, e)}
          onPaste={(e) => handlePaste(index, e)}
          onFocus={(e) => e.currentTarget.select()}
          className={cn(
            "h-12 sm:h-13 w-full rounded-md border bg-surface text-center font-heading text-xl font-bold tabular-nums text-text-primary transition-[border-color,box-shadow,transform,background-color] duration-150 focus:outline-none focus:scale-[1.03] focus:border-primary focus:ring-3 focus:ring-primary/20 disabled:cursor-not-allowed disabled:opacity-65",
            status === "error"
              ? "border-error bg-error-bg/40 focus:border-error focus:ring-error/20"
              : status === "success"
                ? "border-success bg-success-bg text-success"
                : digit
                  ? "border-primary/60 bg-primary-tint/50"
                  : "border-border",
          )}
        />
      ))}
    </div>
  );
}
