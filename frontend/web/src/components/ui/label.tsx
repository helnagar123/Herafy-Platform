import * as React from "react";
import { cn } from "@/lib/utils";

export interface LabelProps
  extends React.LabelHTMLAttributes<HTMLLabelElement> {
  required?: boolean;
}

export const Label = React.forwardRef<HTMLLabelElement, LabelProps>(
  ({ className, children, required, ...props }, ref) => {
    return (
      <label
        ref={ref}
        className={cn(
          "inline-flex items-center gap-1 text-[13px] font-medium text-text-primary leading-snug",
          className,
        )}
        {...props}
      >
        <span>{children}</span>
        {required && (
          <span
            className="text-primary [.auth-scenic_&]:text-[#F1A37F]"
            aria-hidden="true"
          >
            *
          </span>
        )}
      </label>
    );
  },
);
Label.displayName = "Label";
