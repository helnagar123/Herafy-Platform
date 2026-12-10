import type { Metadata } from "next";
import { ClipboardList, Wrench } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Card } from "@/components/ui/card";

export const metadata: Metadata = {
  title: "لوحة تحكم العميل",
};

export default function ClientDashboardPage() {
  return (
    <div className="flex flex-col gap-6">
      <Card className="p-6">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="flex flex-col gap-1">
            <h1 className="font-heading text-2xl font-bold text-text-primary">
              لوحة تحكم العميل
            </h1>
            <p className="text-sm text-text-secondary">
              تم تسجيل دخولك بنجاح بحساب عميل. ستظهر هنا طلبات التشطيب وعروض الأسعار وحاسبة التكلفة.
            </p>
          </div>
          <Badge variant="success">حساب عميل نشط</Badge>
        </div>
      </Card>

      <div className="grid gap-4 sm:grid-cols-2">
        <Card className="flex items-start gap-3 p-5">
          <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-primary-light text-primary">
            <Wrench className="h-5 w-5" aria-hidden="true" />
          </div>
          <div>
            <h2 className="font-heading text-base font-bold text-text-primary">
              تصفح الخدمات والحرفيين
            </h2>
            <p className="mt-1 text-xs text-text-secondary leading-relaxed">
              يتوفر في الوحدات القادمة (الوحدة 03: الخدمات والبحث).
            </p>
          </div>
        </Card>

        <Card className="flex items-start gap-3 p-5">
          <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-primary-light text-primary">
            <ClipboardList className="h-5 w-5" aria-hidden="true" />
          </div>
          <div>
            <h2 className="font-heading text-base font-bold text-text-primary">
              طلبات المشاريع وعروض الأسعار
            </h2>
            <p className="mt-1 text-xs text-text-secondary leading-relaxed">
              يتوفر في الوحدات القادمة (الوحدة 04: طلبات المشاريع).
            </p>
          </div>
        </Card>
      </div>
    </div>
  );
}
