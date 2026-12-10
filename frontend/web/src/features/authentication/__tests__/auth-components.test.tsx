import * as React from "react";
import { render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi, beforeEach } from "vitest";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { AuthProvider } from "../context/auth-context";
import { RegisterForm } from "../components/register-form";
import { OtpVerificationCard } from "../components/otp-verification-card";
import { LoginForm } from "../components/login-form";
import { AdminLoginForm } from "../components/admin-login-form";
import { ForgotPasswordFlow } from "../components/forgot-password-flow";
import { DashboardShell } from "@/components/layouts/dashboard-shell";
import { sessionStorageAdapter } from "../services/session-storage";

const mockPush = vi.fn();
const mockReplace = vi.fn();
let mockPathname = "/register";
let mockSearchParams = new URLSearchParams();

vi.mock("next/navigation", () => ({
  useRouter: () => ({
    push: mockPush,
    replace: mockReplace,
  }),
  usePathname: () => mockPathname,
  useSearchParams: () => mockSearchParams,
}));

function renderWithProviders(ui: React.ReactElement) {
  const queryClient = new QueryClient({
    defaultOptions: {
      queries: { retry: false },
      mutations: { retry: false },
    },
  });
  return render(
    <QueryClientProvider client={queryClient}>
      <AuthProvider>{ui}</AuthProvider>
    </QueryClientProvider>,
  );
}

describe("Authentication UI Components", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    sessionStorageAdapter.clear();
    mockPathname = "/register";
    mockSearchParams = new URLSearchParams();
  });

  it("RegisterForm enforces mutually exclusive role selection and inline validation", async () => {
    const user = userEvent.setup();
    renderWithProviders(<RegisterForm />);

    const clientRadio = screen.getByRole("radio", { name: /حساب عميل/ });
    const providerRadio = screen.getByRole("radio", { name: /حساب مقدم خدمة/ });

    expect(clientRadio).toBeChecked();
    expect(providerRadio).not.toBeChecked();

    await user.click(providerRadio);
    expect(providerRadio).toBeChecked();
    expect(clientRadio).not.toBeChecked();

    await user.click(
      screen.getByRole("button", { name: "متابعة وتأكيد رقم الهاتف" }),
    );

    expect(
      await screen.findByText("يرجى إدخال رقم الهاتف المصري"),
    ).toBeInTheDocument();
  });

  it("OtpVerificationCard auto-advances and auto-submits on 6th digit without manual button", async () => {
    const user = userEvent.setup();
    const onVerified = vi.fn();

    const fetchMock = vi.fn().mockResolvedValue(
      new Response(
        JSON.stringify({
          verified: true,
          accessToken: "jwt-token",
          user: {
            id: "u1",
            phoneNumber: "01019482731",
            role: "Client",
            isPhoneVerified: true,
          },
        }),
        { status: 200, headers: { "content-type": "application/json" } },
      ),
    );
    globalThis.fetch = fetchMock as typeof fetch;

    renderWithProviders(
      <OtpVerificationCard
        phoneNumber="01019482731"
        purpose="registration"
        showRegistrationProgress
        onVerified={onVerified}
      />,
    );

    expect(
      screen.queryByRole("button", { name: /تأكيد الرمز/ }),
    ).not.toBeInTheDocument();

    const firstDigit = screen.getByLabelText("الرقم 1 من 6");
    await user.click(firstDigit);
    await user.keyboard("482910");

    await waitFor(() => {
      expect(fetchMock).toHaveBeenCalledTimes(1);
    });
    expect(await screen.findByText("تم تأكيد رقم الهاتف بنجاح")).toBeInTheDocument();
  });

  it("LoginForm toggles password visibility and renders INVALID_CREDENTIALS alert", async () => {
    const user = userEvent.setup();
    globalThis.fetch = vi.fn().mockResolvedValue(
      new Response(
        JSON.stringify({
          code: "INVALID_CREDENTIALS",
          message: "بيانات الدخول غير صحيحة",
        }),
        { status: 401, headers: { "content-type": "application/json" } },
      ),
    ) as typeof fetch;

    renderWithProviders(<LoginForm />);

    const passwordInput = screen.getByLabelText(/^كلمة المرور/);
    expect(passwordInput).toHaveAttribute("type", "password");
    await user.click(screen.getByRole("button", { name: "إظهار كلمة المرور" }));
    expect(passwordInput).toHaveAttribute("type", "text");

    await user.type(screen.getByLabelText(/رقم الهاتف/), "01019482731");
    await user.type(passwordInput, "WrongPass1");
    await user.click(screen.getByRole("button", { name: "تسجيل الدخول" }));

    expect(
      await screen.findByText("بيانات الدخول غير صحيحة"),
    ).toBeInTheDocument();
  });

  it("AdminLoginForm has no registration link and rejects non-admin accounts", async () => {
    const user = userEvent.setup();
    globalThis.fetch = vi.fn().mockResolvedValue(
      new Response(
        JSON.stringify({
          accessToken: "jwt",
          user: {
            id: "u1",
            phoneNumber: "01019482731",
            role: "Client",
            isPhoneVerified: true,
          },
        }),
        { status: 200, headers: { "content-type": "application/json" } },
      ),
    ) as typeof fetch;

    renderWithProviders(<AdminLoginForm />);

    expect(screen.queryByText(/إنشاء حساب جديد/)).not.toBeInTheDocument();

    await user.type(screen.getByLabelText(/معرّف حساب الإدارة/), "admin@herafy.com");
    await user.type(screen.getByLabelText(/^كلمة المرور/), "AdminPass123");
    await user.click(
      screen.getByRole("button", { name: "تسجيل الدخول إلى لوحة الإدارة" }),
    );

    expect(
      await screen.findByText("هذا الحساب لا يملك صلاحية الدخول إلى لوحة الإدارة."),
    ).toBeInTheDocument();
  });

  it("ForgotPasswordFlow completes phone -> OTP -> new password -> success", async () => {
    const user = userEvent.setup();
    const fetchMock = vi
      .fn()
      .mockResolvedValueOnce(
        new Response(
          JSON.stringify({ sent: true, phoneNumber: "01019482731" }),
          { status: 200, headers: { "content-type": "application/json" } },
        ),
      )
      .mockResolvedValueOnce(
        new Response(
          JSON.stringify({ verified: true, resetToken: "rst-123" }),
          { status: 200, headers: { "content-type": "application/json" } },
        ),
      )
      .mockResolvedValueOnce(
        new Response(JSON.stringify({ reset: true }), {
          status: 200,
          headers: { "content-type": "application/json" },
        }),
      );
    globalThis.fetch = fetchMock as typeof fetch;

    renderWithProviders(<ForgotPasswordFlow />);

    await user.type(screen.getByLabelText(/رقم الهاتف المسجل/), "01019482731");
    await user.click(screen.getByRole("button", { name: "إرسال رمز التحقق" }));

    const firstDigit = await screen.findByLabelText("الرقم 1 من 6");
    await user.click(firstDigit);
    await user.keyboard("123456");

    const newPasswordInput = await screen.findByLabelText(/^كلمة المرور الجديدة/);
    await user.type(newPasswordInput, "StrongPass1");
    await user.type(
      screen.getByLabelText(/^تأكيد كلمة المرور الجديدة/),
      "StrongPass1",
    );
    await user.click(
      screen.getByRole("button", { name: "حفظ كلمة المرور الجديدة" }),
    );

    expect(
      await screen.findByText("تم تغيير كلمة المرور بنجاح"),
    ).toBeInTheDocument();
  });

  it("DashboardShell renders role-specific navigation and handles logout", async () => {
    const user = userEvent.setup();
    mockPathname = "/provider/dashboard";
    globalThis.fetch = vi.fn().mockResolvedValue(new Response(null, { status: 204 })) as typeof fetch;

    renderWithProviders(
      <DashboardShell role="ServiceProvider">
        <div>Provider Content</div>
      </DashboardShell>,
    );

    expect(screen.getByText("مقدم خدمة")).toBeInTheDocument();
    expect(screen.getByText("معرض الأعمال")).toBeInTheDocument();
    expect(screen.queryByText("إدارة المستخدمين")).not.toBeInTheDocument();

    await user.click(screen.getByRole("button", { name: "تسجيل الخروج" }));
    await waitFor(() => {
      expect(mockReplace).toHaveBeenCalledWith("/login");
    });
  });
});
