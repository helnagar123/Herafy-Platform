import { Suspense } from "react";
import type { Metadata } from "next";
import { Loader2 } from "lucide-react";
import { GuestOnlyGuard } from "@/features/authentication";
import { VerifyOtpView } from "@/features/authentication/components/verify-otp-view";

export const metadata: Metadata = {
  title: "تأكيد رقم الهاتف",
};

export default function VerifyOtpPage() {
  return (
    <GuestOnlyGuard>
      <Suspense
        fallback={
          <div className="flex min-h-[240px] items-center justify-center">
            <Loader2 className="h-6 w-6 animate-spin text-primary" aria-hidden="true" />
          </div>
        }
      >
        <VerifyOtpView />
      </Suspense>
    </GuestOnlyGuard>
  );
}
