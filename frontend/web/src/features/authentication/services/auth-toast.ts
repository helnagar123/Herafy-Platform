"use client";

import * as React from "react";
import type { FieldErrors } from "react-hook-form";
import { Send } from "lucide-react";
import { toast } from "sonner";
import { ApiClientError } from "@/types/api.types";
import {
  mapAuthErrorToAlert,
  translateBackendMessageToArabic,
} from "./auth.error-mapper";

interface NotifyAuthErrorOptions {
  onVerifyEmail?: () => void;
  onResendOtp?: () => void;
  onRetry?: () => void;
}

export function notifyAuthError(
  error: unknown,
  options: NotifyAuthErrorOptions = {},
): void {
  const mapped = mapAuthErrorToAlert(error);

  const action =
    mapped.actionType === "verify_email" && options.onVerifyEmail
      ? {
          label: mapped.actionLabel ?? "إرسال رمز التحقق",
          onClick: options.onVerifyEmail,
        }
      : mapped.actionType === "resend_otp" && options.onResendOtp
        ? {
            label: mapped.actionLabel ?? "إعادة إرسال الرمز",
            onClick: options.onResendOtp,
          }
        : mapped.actionType === "retry" && options.onRetry
          ? {
              label: mapped.actionLabel ?? "إعادة المحاولة",
              onClick: options.onRetry,
            }
          : undefined;

  const toastData = {
    description: mapped.description,
    duration: 5000,
    ...(action ? { action } : {}),
  };

  if (mapped.variant === "warning") {
    toast.warning(mapped.title, toastData);
    return;
  }
  if (mapped.variant === "info") {
    toast.info(mapped.title, toastData);
    return;
  }
  toast.error(mapped.title, toastData);
}

export function notifyFieldErrorsFromApi(error: unknown): boolean {
  if (!(error instanceof ApiClientError) || !error.fieldErrors) {
    return false;
  }

  const messages: string[] = [];
  for (const entries of Object.values(error.fieldErrors)) {
    const raw = Array.isArray(entries) ? entries[0] : entries;
    if (!raw) continue;
    const translated = translateBackendMessageToArabic(
      raw,
      "يرجى مراجعة القيمة المدخلة.",
    );
    if (!messages.includes(translated)) {
      messages.push(translated);
    }
  }

  if (messages.length === 0) {
    return false;
  }

  toast.error("تعذر إتمام الطلب", {
    description: React.createElement(
      "div",
      { className: "flex flex-col gap-0.5" },
      messages.map((msg) => React.createElement("span", { key: msg }, msg)),
    ),
    duration: 5000,
  });
  return true;
}

export function notifyEmailDelivery(title: string, description: string): void {
  toast.success(title, {
    description,
    duration: 5000,
    icon: React.createElement(Send, {
      className: "animate-herafy-envelope h-4 w-4 shrink-0 text-success",
      "aria-hidden": true,
    }),
  });
}

export function notifyValidationErrors<T extends Record<string, unknown>>(
  errors: FieldErrors<T>,
): void {
  const messages: string[] = [];
  for (const err of Object.values(errors)) {
    const msg =
      err &&
      typeof err === "object" &&
      "message" in err &&
      typeof err.message === "string"
        ? err.message
        : null;
    if (msg && !messages.includes(msg)) {
      messages.push(msg);
    }
  }

  if (messages.length === 0) {
    return;
  }

  toast.error(messages[0], {
    description:
      messages.length > 1
        ? React.createElement(
            "div",
            { className: "flex flex-col gap-0.5" },
            messages
              .slice(1)
              .map((msg) => React.createElement("span", { key: msg }, msg)),
          )
        : undefined,
    duration: 4500,
  });
}
