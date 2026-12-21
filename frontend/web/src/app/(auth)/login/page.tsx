import { Suspense } from "react";
import type { Metadata } from "next";
import { Loader2 } from "lucide-react";
import { GuestOnlyGuard, LoginForm } from "@/features/authentication";

export const metadata: Metadata = {
  title: "تسجيل الدخول",
};

export default function LoginPage() {
  return (
    <GuestOnlyGuard>
      <Suspense
        fallback={
          <div className="flex min-h-[240px] items-center justify-center">
            <Loader2 className="h-6 w-6 animate-spin text-primary" aria-hidden="true" />
          </div>
        }
      >
        <LoginForm />
      </Suspense>
    </GuestOnlyGuard>
  );
}
