import type { Metadata } from "next";
import { ShieldCheck, Users } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Card } from "@/components/ui/card";

export const metadata: Metadata = {
  title: "لوحة تحكم الإدارة",
};

export default function AdminDashboardPage() {
  return (
    <div className="flex flex-col gap-6">
      <Card className="p-6">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="flex flex-col gap-1">
            <h1 className="font-heading text-2xl font-bold text-text-primary">
              لوحة تحكم الإدارة
            </h1>
            <p className="text-sm text-text-secondary">
              مرحباً بك في بوابة إدارة منصة حرفي. ستتوفر أدوات إدارة المستخدمين والتوثيق والخدمات في الوحدات اللاحقة.
            </p>
          </div>
          <Badge variant="primary">صلاحية مدير النظام</Badge>
        </div>
      </Card>

      <div className="grid gap-4 sm:grid-cols-2">
        <Card className="flex items-start gap-3 p-5">
          <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-primary-light text-primary">
            <Users className="h-5 w-5" aria-hidden="true" />
          </div>
          <div>
            <h2 className="font-heading text-base font-bold text-text-primary">
              إدارة المستخدمين
            </h2>
            <p className="mt-1 text-xs text-text-secondary leading-relaxed">
              يتوفر في وحدة إدارة المنصة (الوحدة 11: إدارة النظام).
            </p>
          </div>
        </Card>

        <Card className="flex items-start gap-3 p-5">
          <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-primary-light text-primary">
            <ShieldCheck className="h-5 w-5" aria-hidden="true" />
          </div>
          <div>
            <h2 className="font-heading text-base font-bold text-text-primary">
              مراجعة طلبات توثيق الحرفيين
            </h2>
            <p className="mt-1 text-xs text-text-secondary leading-relaxed">
              يتوفر في وحدة إدارة المنصة (الوحدة 11: إدارة النظام).
            </p>
          </div>
        </Card>
      </div>
    </div>
  );
}
