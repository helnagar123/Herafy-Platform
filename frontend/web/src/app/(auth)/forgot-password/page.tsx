import type { Metadata } from "next";
import { ForgotPasswordFlow, GuestOnlyGuard } from "@/features/authentication";

export const metadata: Metadata = {
  title: "استعادة كلمة المرور",
};

export default function ForgotPasswordPage() {
  return (
    <GuestOnlyGuard>
      <ForgotPasswordFlow />
    </GuestOnlyGuard>
  );
}
