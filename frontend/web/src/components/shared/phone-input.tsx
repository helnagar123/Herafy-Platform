import * as React from "react";
import { Phone, Smartphone } from "lucide-react";
import { Input, type InputProps } from "@/components/ui/input";
import { cn } from "@/lib/utils";

export interface PhoneInputProps extends Omit<InputProps, "type"> {
  iconVariant?: "smartphone" | "phone";
}

export const PhoneInput = React.forwardRef<HTMLInputElement, PhoneInputProps>(
  ({ className, iconVariant = "smartphone", ...props }, ref) => {
    const Icon = iconVariant === "phone" ? Phone : Smartphone;

    return (
      <div className="group relative">
        <Input
          ref={ref}
          type="tel"
          inputMode="tel"
          dir="ltr"
          autoComplete="tel"
          className={cn("pe-10 text-right tabular-nums", className)}
          {...props}
        />
        <Icon
          aria-hidden="true"
          className="pointer-events-none absolute end-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#A19A93] transition-colors duration-150 group-focus-within:text-primary"
        />
      </div>
    );
  },
);
PhoneInput.displayName = "PhoneInput";
