import type { Metadata } from "next";
import { Briefcase, FolderKanban } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Card } from "@/components/ui/card";

export const metadata: Metadata = {
  title: "لوحة تحكم مقدم الخدمة",
};

export default function ProviderDashboardPage() {
  return (
    <div className="flex flex-col gap-6">
      <Card className="p-6">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="flex flex-col gap-1">
            <h1 className="font-heading text-2xl font-bold text-text-primary">
              لوحة تحكم مقدم الخدمة
            </h1>
            <p className="text-sm text-text-secondary">
              تم تسجيل دخولك بنجاح كمقدم خدمة (حرفي أو مقاول). يمكنك استكمال التخصص والملف المهني في الوحدة القادمة.
            </p>
          </div>
          <Badge variant="success">حساب مقدم خدمة نشط</Badge>
        </div>
      </Card>

      <div className="grid gap-4 sm:grid-cols-2">
        <Card className="flex items-start gap-3 p-5">
          <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-primary-light text-primary">
            <Briefcase className="h-5 w-5" aria-hidden="true" />
          </div>
          <div>
            <h2 className="font-heading text-base font-bold text-text-primary">
              استقبال الطلبات وتقديم العروض
            </h2>
            <p className="mt-1 text-xs text-text-secondary leading-relaxed">
              يتوفر في الوحدات القادمة (الوحدة 04: طلبات المشاريع وعروض الأسعار).
            </p>
          </div>
        </Card>

        <Card className="flex items-start gap-3 p-5">
          <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-primary-light text-primary">
            <FolderKanban className="h-5 w-5" aria-hidden="true" />
          </div>
          <div>
            <h2 className="font-heading text-base font-bold text-text-primary">
              التخصص ومعرض الأعمال
            </h2>
            <p className="mt-1 text-xs text-text-secondary leading-relaxed">
              يتوفر في الوحدات القادمة (إدارة الملف الشخصي ومعرض الأعمال).
            </p>
          </div>
        </Card>
      </div>
    </div>
  );
}
