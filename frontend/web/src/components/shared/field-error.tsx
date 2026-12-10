import { cn } from "@/lib/utils";

interface FieldErrorProps {
  id?: string;
  message?: string;
  className?: string;
}

export function FieldError({ id, message, className }: FieldErrorProps) {
  if (!message) {
    return null;
  }

  return (
    <p
      id={id}
      role="alert"
      aria-live="polite"
      className={cn(
        "animate-herafy-alert-enter text-xs font-medium text-error leading-relaxed",
        className,
      )}
    >
      {message}
    </p>
  );
}
