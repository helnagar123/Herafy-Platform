import * as React from "react";
import { cn } from "@/lib/utils";

export type InputProps = React.InputHTMLAttributes<HTMLInputElement>;

export const Input = React.forwardRef<HTMLInputElement, InputProps>(
  ({ className, type = "text", ...props }, ref) => {
    return (
      <input
        ref={ref}
        type={type}
        className={cn(
          "flex h-10 w-full rounded-md border border-border bg-white px-3.5 py-2 text-sm text-[#292521] placeholder:text-[#A19A93] transition-[border-color,box-shadow] duration-150 focus-visible:outline-none focus-visible:border-primary focus-visible:ring-3 focus-visible:ring-primary/20 disabled:cursor-not-allowed disabled:bg-surface-muted disabled:opacity-60 aria-invalid:border-error aria-invalid:focus-visible:ring-error/25 [.auth-scenic_&]:border-white/30 [.auth-scenic_&]:shadow-sm",
          className,
        )}
        {...props}
      />
    );
  },
);
Input.displayName = "Input";
