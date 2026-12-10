import Link from "next/link";
import { cn } from "@/lib/utils";
import { ROUTES } from "@/config/app.config";

interface HerafyLogoProps {
  href?: string;
  size?: "sm" | "md" | "lg";
  className?: string;
}

export function HerafyLogo({
  href = ROUTES.PUBLIC_HOME,
  size = "md",
  className,
}: HerafyLogoProps) {
  const boxSize =
    size === "sm"
      ? "h-8 w-8 text-lg rounded-[8px]"
      : size === "lg"
        ? "h-11 w-11 text-2xl rounded-[10px]"
        : "h-9 w-9 text-xl rounded-[9px]";

  const textSize =
    size === "sm" ? "text-lg" : size === "lg" ? "text-2xl" : "text-xl";

  const content = (
    <span className={cn("inline-flex items-center gap-2.5 select-none", className)}>
      <span
        aria-hidden="true"
        className={cn(
          "inline-flex items-center justify-center bg-primary font-heading font-bold text-primary-foreground shadow-xs",
          boxSize,
        )}
      >
        ح
      </span>
      <span
        className={cn(
          "font-heading font-bold tracking-normal text-text-primary",
          textSize,
        )}
      >
        حرفي
      </span>
    </span>
  );

  if (!href) {
    return content;
  }

  return (
    <Link
      href={href}
      className="inline-flex items-center rounded-md focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary/40 focus-visible:ring-offset-2"
      aria-label="حرفي - الصفحة الرئيسية"
    >
      {content}
    </Link>
  );
}
