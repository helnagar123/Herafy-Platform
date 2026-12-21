import * as React from "react";
import { Mail } from "lucide-react";
import { Input, type InputProps } from "@/components/ui/input";
import { cn } from "@/lib/utils";

export type EmailInputProps = Omit<InputProps, "type">;

export const EmailInput = React.forwardRef<HTMLInputElement, EmailInputProps>(
  ({ className, ...props }, ref) => {
    return (
      <div className="group relative">
        <Input
          ref={ref}
          type="email"
          inputMode="email"
          dir="ltr"
          autoComplete="email"
          className={cn("pe-10 text-right", className)}
          {...props}
        />
        <Mail
          aria-hidden="true"
          className="pointer-events-none absolute end-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#A19A93] transition-colors duration-150 group-focus-within:text-primary"
        />
      </div>
    );
  },
);
EmailInput.displayName = "EmailInput";
