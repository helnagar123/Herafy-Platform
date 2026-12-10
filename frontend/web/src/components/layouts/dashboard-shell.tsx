"use client";

import * as React from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import {
  Briefcase,
  Calculator,
  ClipboardList,
  FolderKanban,
  Home,
  LogOut,
  Menu,
  ShieldCheck,
  Users,
  Wrench,
  X,
  type LucideIcon,
} from "lucide-react";
import { HerafyLogo } from "@/components/shared/herafy-logo";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { useAuth } from "@/features/authentication/context/auth-context";
import {
  getDashboardRouteForRole,
  getLoginRouteForRole,
  getRoleLabelAr,
} from "@/features/authentication/services/route-helpers";
import { cn } from "@/lib/utils";
import { useUiStore } from "@/stores/ui.store";
import type { UserRole } from "@/types/common.types";

interface NavItem {
  label: string;
  href?: string;
  icon: LucideIcon;
  upcoming?: boolean;
}

const ROLE_NAV_ITEMS: Record<UserRole, NavItem[]> = {
  Client: [
    { label: "الرئيسية", href: "/client/dashboard", icon: Home },
    { label: "الخدمات والحرفيون", icon: Wrench, upcoming: true },
    { label: "طلباتي", icon: ClipboardList, upcoming: true },
    { label: "حاسبة التكلفة", icon: Calculator, upcoming: true },
  ],
  ServiceProvider: [
    { label: "الرئيسية", href: "/provider/dashboard", icon: Home },
    { label: "الطلبات المتاحة", icon: ClipboardList, upcoming: true },
    { label: "عروضي", icon: Briefcase, upcoming: true },
    { label: "معرض الأعمال", icon: FolderKanban, upcoming: true },
    { label: "توثيق الحساب", icon: ShieldCheck, upcoming: true },
  ],
  Administrator: [
    { label: "الرئيسية", href: "/admin/dashboard", icon: Home },
    { label: "إدارة المستخدمين", icon: Users, upcoming: true },
    { label: "توثيق مقدمي الخدمة", icon: ShieldCheck, upcoming: true },
    { label: "إدارة الخدمات", icon: Wrench, upcoming: true },
  ],
};

interface DashboardShellProps {
  role: UserRole;
  children: React.ReactNode;
}

export function DashboardShell({ role, children }: DashboardShellProps) {
  const pathname = usePathname();
  const router = useRouter();
  const { user, logout } = useAuth();
  const { isMobileNavOpen, setMobileNavOpen, toggleMobileNav } = useUiStore();
  const [loggingOut, setLoggingOut] = React.useState(false);

  const navItems = ROLE_NAV_ITEMS[role];
  const homeRoute = getDashboardRouteForRole(role);

  const handleLogout = async () => {
    if (loggingOut) return;
    setLoggingOut(true);
    const redirectTarget = getLoginRouteForRole(role);
    await logout();
    setMobileNavOpen(false);
    router.replace(redirectTarget);
  };

  const renderNavList = (onNavigate?: () => void) => (
    <nav aria-label="التنقل الرئيسي للوحة التحكم" className="flex flex-col gap-1.5">
      {navItems.map((item) => {
        const Icon = item.icon;
        const isActive = item.href ? pathname === item.href : false;

        if (item.upcoming || !item.href) {
          return (
            <div
              key={item.label}
              aria-disabled="true"
              className="flex items-center justify-between rounded-md px-3 py-2.5 text-sm text-text-muted select-none"
            >
              <span className="flex items-center gap-2.5">
                <Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
                <span>{item.label}</span>
              </span>
              <span className="rounded-sm bg-surface-muted px-1.5 py-0.5 text-[11px] font-medium text-text-muted">
                قريباً
              </span>
            </div>
          );
        }

        return (
          <Link
            key={item.label}
            href={item.href}
            onClick={onNavigate}
            aria-current={isActive ? "page" : undefined}
            className={cn(
              "flex items-center gap-2.5 rounded-md px-3 py-2.5 text-sm font-medium transition-colors duration-150 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary/40",
              isActive
                ? "bg-primary-light text-primary"
                : "text-text-secondary hover:bg-surface-muted hover:text-text-primary",
            )}
          >
            <Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
            <span>{item.label}</span>
          </Link>
        );
      })}
    </nav>
  );

  return (
    <div className="flex min-h-screen flex-col bg-background">
      {/* Top Bar */}
      <header className="sticky top-0 z-30 border-b border-border bg-surface">
        <div className="mx-auto flex h-16 max-w-7xl items-center justify-between px-4 sm:px-6">
          <div className="flex items-center gap-3">
            <button
              type="button"
              onClick={toggleMobileNav}
              aria-label={isMobileNavOpen ? "إغلاق القائمة" : "فتح القائمة"}
              aria-expanded={isMobileNavOpen}
              className="inline-flex h-9 w-9 items-center justify-center rounded-md border border-border bg-surface text-text-primary hover:bg-surface-muted lg:hidden cursor-pointer"
            >
              {isMobileNavOpen ? (
                <X className="h-5 w-5" aria-hidden="true" />
              ) : (
                <Menu className="h-5 w-5" aria-hidden="true" />
              )}
            </button>
            <HerafyLogo href={homeRoute} size="sm" />
            <Badge variant="primary" className="hidden sm:inline-flex">
              {getRoleLabelAr(role)}
            </Badge>
          </div>

          <div className="flex items-center gap-3">
            {user?.phoneNumber && (
              <span
                dir="ltr"
                className="hidden text-sm font-medium tabular-nums text-text-secondary sm:inline"
              >
                {user.phoneNumber}
              </span>
            )}
            <Button
              variant="outline"
              size="sm"
              loading={loggingOut}
              onClick={handleLogout}
            >
              <LogOut className="h-4 w-4" aria-hidden="true" />
              <span>تسجيل الخروج</span>
            </Button>
          </div>
        </div>
      </header>

      {/* Mobile Drawer */}
      {isMobileNavOpen && (
        <div className="fixed inset-0 z-40 lg:hidden">
          <div
            className="fixed inset-0 bg-text-primary/30 backdrop-blur-[1px]"
            onClick={() => setMobileNavOpen(false)}
            aria-hidden="true"
          />
          <aside className="animate-herafy-card-enter fixed inset-y-0 start-0 flex w-72 flex-col border-e border-border bg-surface p-5 shadow-lg">
            <div className="mb-6 flex items-center justify-between">
              <HerafyLogo href={homeRoute} size="sm" />
              <button
                type="button"
                onClick={() => setMobileNavOpen(false)}
                aria-label="إغلاق القائمة"
                className="rounded-md p-1.5 text-text-secondary hover:bg-surface-muted cursor-pointer"
              >
                <X className="h-5 w-5" aria-hidden="true" />
              </button>
            </div>
            <div className="mb-4">
              <Badge variant="primary">{getRoleLabelAr(role)}</Badge>
            </div>
            <div className="flex-1">{renderNavList(() => setMobileNavOpen(false))}</div>
          </aside>
        </div>
      )}

      {/* Body Grid */}
      <div className="mx-auto flex w-full max-w-7xl flex-1 gap-6 px-4 py-6 sm:px-6">
        <aside className="hidden w-64 shrink-0 lg:block">
          <div className="sticky top-22 rounded-lg border border-border bg-surface p-4">
            <p className="mb-3 px-2 text-xs font-semibold text-text-muted">
              القائمة الرئيسية
            </p>
            {renderNavList()}
          </div>
        </aside>

        <main className="animate-herafy-dashboard-enter min-w-0 flex-1">
          {children}
        </main>
      </div>
    </div>
  );
}
