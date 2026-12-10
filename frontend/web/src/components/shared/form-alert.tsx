import * as React from "react";
import {
  AlertCircle,
  AlertTriangle,
  CheckCircle2,
  Info,
  WifiOff,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

export type FormAlertVariant = "error" | "warning" | "info" | "success";

export interface FormAlertProps {
  variant?: FormAlertVariant;
  icon?: "default" | "wifi-off";
  title: string;
  description?: string;
  actionLabel?: string;
  onAction?: () => void;
  actionVariant?: "primary" | "outline";
  actionLoading?: boolean;
  className?: string;
}

const variantStyles: Record<FormAlertVariant, string> = {
  error: "border-error/25 bg-error-bg text-error",
  warning: "border-warning/30 bg-warning-bg text-warning",
  info: "border-border bg-primary-tint text-text-primary",
  success: "border-success/25 bg-success-bg text-success",
};

export function FormAlert({
  variant = "error",
  icon = "default",
  title,
  description,
  actionLabel,
  onAction,
  actionVariant = "outline",
  actionLoading = false,
  className,
}: FormAlertProps) {
  const Icon =
    icon === "wifi-off"
      ? WifiOff
      : variant === "success"
        ? CheckCircle2
        : variant === "warning"
          ? AlertTriangle
          : variant === "info"
            ? Info
            : AlertCircle;

  return (
    <div
      role={variant === "error" || variant === "warning" ? "alert" : "status"}
      aria-live="polite"
      className={cn(
        "animate-herafy-alert-enter flex flex-col gap-3 rounded-lg border p-3.5 sm:flex-row sm:items-center sm:justify-between",
        variantStyles[variant],
        className,
      )}
    >
      <div className="flex items-start gap-2.5">
        <Icon className="mt-0.5 h-4 w-4 shrink-0" aria-hidden="true" />
        <div className="flex flex-col gap-0.5">
          <p className="text-sm font-semibold leading-snug text-text-primary">
            {title}
          </p>
          {description && (
            <p className="text-xs leading-relaxed text-text-secondary">
              {description}
            </p>
          )}
        </div>
      </div>

      {actionLabel && onAction && (
        <Button
          type="button"
          size="sm"
          variant={actionVariant}
          loading={actionLoading}
          onClick={onAction}
          className="shrink-0 self-end sm:self-center"
        >
          {actionLabel}
        </Button>
      )}
    </div>
  );
}
