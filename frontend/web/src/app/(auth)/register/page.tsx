import type { Metadata } from "next";
import { GuestOnlyGuard, RegisterForm } from "@/features/authentication";

export const metadata: Metadata = {
  title: "إنشاء حساب جديد",
};

export default function RegisterPage() {
  return (
    <GuestOnlyGuard>
      <RegisterForm />
    </GuestOnlyGuard>
  );
}
