"use client";

import * as React from "react";
import { Check, Loader2 } from "lucide-react";
import { Button, type ButtonProps } from "@/components/ui/button";
import { cn } from "@/lib/utils";

export type SubmitButtonState = "idle" | "loading" | "success" | "error";

export interface AnimatedSubmitButtonProps extends Omit<ButtonProps, "loading"> {
  submitState?: SubmitButtonState;
  loadingLabel?: string;
  successLabel?: string;
}

/**
 * Morphing submission button (Animation #11).
 * Preserves button dimensions across idle, loading, success, and error states.
 */
export function AnimatedSubmitButton({
  submitState = "idle",
  loadingLabel,
  successLabel = "تم بنجاح",
  children,
  className,
  disabled,
  type = "submit",
  ...props
}: AnimatedSubmitButtonProps) {
  const isLoading = submitState === "loading";
  const isSuccess = submitState === "success";
  const isError = submitState === "error";

  return (
    <Button
      type={type}
      disabled={disabled || isLoading || isSuccess}
      aria-busy={isLoading || undefined}
      className={cn(
        "relative overflow-hidden transition-[background-color,transform,box-shadow] duration-240",
        isSuccess && "bg-success hover:bg-success text-white",
        isError && "animate-herafy-btn-nudge",
        className,
      )}
      {...props}
    >
      {isLoading ? (
        <span className="inline-flex items-center gap-2">
          <Loader2 className="h-4 w-4 animate-spin shrink-0" aria-hidden="true" />
          <span>{loadingLabel ?? children}</span>
        </span>
      ) : isSuccess ? (
        <span className="animate-herafy-pop-in inline-flex items-center gap-2">
          <Check className="h-4 w-4 stroke-[3] shrink-0" aria-hidden="true" />
          <span>{successLabel}</span>
        </span>
      ) : (
        children
      )}
    </Button>
  );
}
