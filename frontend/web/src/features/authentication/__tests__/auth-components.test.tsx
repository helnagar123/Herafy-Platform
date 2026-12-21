import * as React from "react";
import { render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { Toaster, toast } from "sonner";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { DashboardShell } from "@/components/layouts/dashboard-shell";
import { AdminLoginForm } from "../components/admin-login-form";
import { ForgotPasswordFlow } from "../components/forgot-password-flow";
import { LoginForm } from "../components/login-form";
import { OtpVerificationCard } from "../components/otp-verification-card";
import { RegisterForm } from "../components/register-form";
import { AuthProvider } from "../context/auth-context";
import { authDraftStorage } from "../services/auth-draft-storage";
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
      <AuthProvider>
        {ui}
        <Toaster dir="rtl" position="top-center" richColors closeButton />
      </AuthProvider>
    </QueryClientProvider>,
  );
}

describe("Authentication UI Components (Backend Contract Aligned)", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    toast.dismiss();
    sessionStorageAdapter.clear();
    authDraftStorage.clearAll();
    mockPathname = "/register";
    mockSearchParams = new URLSearchParams();
  });

  it("RegisterForm enforces mutually exclusive role selection and inline validation", async () => {
    const user = userEvent.setup();
    renderWithProviders(<RegisterForm />);

    const clientRadio = screen.getByRole("radio", { name: /حساب عميل/ });
    const providerRadio = screen.getByRole("radio", { name: /حساب مقدم خدمة/ });

    expect(clientRadio).toBeChecked();
    await user.click(providerRadio);
    expect(providerRadio).toBeChecked();
    expect(clientRadio).not.toBeChecked();

    await user.click(
      screen.getByRole("button", { name: "متابعة وتأكيد البريد الإلكتروني" }),
    );

    expect(await screen.findByText("يرجى إدخال الاسم الكامل")).toBeInTheDocument();
    expect(
      await screen.findByText("يرجى إدخال البريد الإلكتروني"),
    ).toBeInTheDocument();
  });

  it("OtpVerificationCard auto-submits confirm-email on 6th digit without manual button", async () => {
    const user = userEvent.setup();
    const onVerified = vi.fn();

    const fetchMock = vi.fn().mockResolvedValue(
      new Response(
        JSON.stringify({ message: "Email confirmed successfully." }),
        { status: 200, headers: { "content-type": "application/json" } },
      ),
    );
    globalThis.fetch = fetchMock as typeof fetch;

    renderWithProviders(
      <OtpVerificationCard
        email="user@example.com"
        purpose="registration"
        showRegistrationProgress
        onVerified={onVerified}
      />,
    );

    expect(
      screen.queryByRole("button", { name: /تأكيد الرمز/ }),
    ).not.toBeInTheDocument();

    await user.click(screen.getByLabelText("الرقم 1 من 6"));
    await user.keyboard("482910");

    await waitFor(() => {
      expect(fetchMock).toHaveBeenCalledTimes(1);
    });
    expect(
      await screen.findByText("تم تأكيد البريد الإلكتروني بنجاح"),
    ).toBeInTheDocument();
  });

  it("LoginForm toggles password visibility and renders ProblemDetails 401 alert", async () => {
    const user = userEvent.setup();
    globalThis.fetch = vi.fn().mockResolvedValue(
      new Response(
        JSON.stringify({
          status: 401,
          title: "Login failed",
          detail: "Invalid email or password.",
        }),
        { status: 401, headers: { "content-type": "application/problem+json" } },
      ),
    ) as typeof fetch;

    renderWithProviders(<LoginForm />);

    const passwordInput = screen.getByLabelText(/^كلمة المرور/);
    expect(passwordInput).toHaveAttribute("type", "password");
    await user.click(screen.getByRole("button", { name: "إظهار كلمة المرور" }));
    expect(passwordInput).toHaveAttribute("type", "text");

    await user.type(screen.getByLabelText(/^البريد الإلكتروني/), "user@example.com");
    await user.type(passwordInput, "WrongPass1");
    await user.click(screen.getByRole("button", { name: "تسجيل الدخول" }));

    expect(
      await screen.findByText("بيانات الدخول غير صحيحة"),
    ).toBeInTheDocument();
  });

  it("AdminLoginForm has no registration link and rejects non-Admin roles", async () => {
    const user = userEvent.setup();
    globalThis.fetch = vi.fn().mockResolvedValue(
      new Response(
        JSON.stringify({
          token: "jwt",
          expiresAt: "2026-12-15T00:00:00Z",
          userId: "u1",
          fullName: "Customer User",
          email: "cust@example.com",
          roles: ["Customer"],
        }),
        { status: 200, headers: { "content-type": "application/json" } },
      ),
    ) as typeof fetch;

    renderWithProviders(<AdminLoginForm />);

    expect(screen.queryByText(/إنشاء حساب جديد/)).not.toBeInTheDocument();

    await user.type(
      screen.getByLabelText(/^البريد الإلكتروني للإدارة/),
      "cust@example.com",
    );
    await user.type(screen.getByLabelText(/^كلمة المرور/), "AdminPass123");
    await user.click(
      screen.getByRole("button", { name: "تسجيل الدخول إلى لوحة الإدارة" }),
    );

    expect(
      await screen.findByText("هذا الحساب لا يملك صلاحية الدخول إلى لوحة الإدارة."),
    ).toBeInTheDocument();
  });

  it("ForgotPasswordFlow completes email -> verify-reset-code -> new password -> success", async () => {
    const user = userEvent.setup();
    const fetchMock = vi
      .fn()
      .mockResolvedValueOnce(
        new Response(
          JSON.stringify({ message: "Reset request received." }),
          { status: 200, headers: { "content-type": "application/json" } },
        ),
      )
      .mockResolvedValueOnce(
        new Response(
          JSON.stringify({ message: "Reset code is valid." }),
          { status: 200, headers: { "content-type": "application/json" } },
        ),
      )
      .mockResolvedValueOnce(
        new Response(
          JSON.stringify({ message: "Password has been reset successfully." }),
          { status: 200, headers: { "content-type": "application/json" } },
        ),
      );
    globalThis.fetch = fetchMock as typeof fetch;

    renderWithProviders(<ForgotPasswordFlow />);

    await user.type(
      screen.getByLabelText(/^البريد الإلكتروني المسجل/),
      "user@example.com",
    );
    await user.click(screen.getByRole("button", { name: "إرسال رمز التحقق" }));

    const firstDigit = await screen.findByLabelText("الرقم 1 من 6");
    await user.click(firstDigit);
    await user.keyboard("123456");

    await waitFor(() => {
      expect(fetchMock).toHaveBeenCalledTimes(2);
    });
    expect(String(fetchMock.mock.calls[1]?.[0])).toContain(
      "/api/auth/verify-reset-code",
    );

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

  it("ForgotPasswordFlow blocks invalid reset OTP via verify-reset-code and stays on step 2", async () => {
    const user = userEvent.setup();
    const fetchMock = vi
      .fn()
      .mockResolvedValueOnce(
        new Response(
          JSON.stringify({ message: "Reset request received." }),
          { status: 200, headers: { "content-type": "application/json" } },
        ),
      )
      .mockResolvedValueOnce(
        new Response(
          JSON.stringify({
            status: 400,
            title: "Invalid or expired reset code",
            detail: "Invalid or expired reset code.",
          }),
          { status: 400, headers: { "content-type": "application/problem+json" } },
        ),
      );
    globalThis.fetch = fetchMock as typeof fetch;

    renderWithProviders(<ForgotPasswordFlow />);

    await user.type(
      screen.getByLabelText(/^البريد الإلكتروني المسجل/),
      "user@example.com",
    );
    await user.click(screen.getByRole("button", { name: "إرسال رمز التحقق" }));

    const firstDigit = await screen.findByLabelText("الرقم 1 من 6");
    await user.click(firstDigit);
    await user.keyboard("999999");

    expect(
      await screen.findByText("رمز التحقق غير صحيح أو منتهي الصلاحية"),
    ).toBeInTheDocument();
    expect(
      screen.queryByLabelText(/^كلمة المرور الجديدة/),
    ).not.toBeInTheDocument();
    expect(screen.getByRole("group", { name: /رمز التحقق/ }).className).toContain(
      "animate-herafy-otp-shake",
    );
  });

  it("DashboardShell renders role-specific navigation and handles logout", async () => {
    const user = userEvent.setup();
    mockPathname = "/provider/dashboard";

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

  it("RegisterForm displays live PasswordStrengthMeter levels as user types", async () => {
    const user = userEvent.setup();
    renderWithProviders(<RegisterForm />);

    const passwordInput = screen.getByLabelText(/^كلمة المرور/);
    expect(screen.queryByText("8 أحرف على الأقل")).not.toBeInTheDocument();

    await user.type(passwordInput, "abc");
    expect(screen.getByText("8 أحرف على الأقل")).toBeInTheDocument();
    expect(screen.getByText("ضعيفة")).toBeInTheDocument();

    await user.clear(passwordInput);
    await user.type(passwordInput, "abcdefgh");
    expect(screen.getByText("مقبولة")).toBeInTheDocument();

    await user.type(passwordInput, "1");
    expect(screen.getByText("جيدة")).toBeInTheDocument();

    await user.type(passwordInput, "A!");
    expect(screen.getByText("قوية")).toBeInTheDocument();
  });

  it("OtpVerificationCard shakes on OTP_INVALID but does not shake on NETWORK_ERROR", async () => {
    const user = userEvent.setup();
    globalThis.fetch = vi
      .fn()
      .mockRejectedValueOnce(new TypeError("Network down"))
      .mockResolvedValueOnce(
        new Response(
          JSON.stringify({
            status: 400,
            title: "Invalid or expired code",
            detail: "Invalid or expired code.",
          }),
          { status: 400, headers: { "content-type": "application/problem+json" } },
        ),
      ) as typeof fetch;

    renderWithProviders(
      <OtpVerificationCard
        email="user@example.com"
        purpose="registration"
        onVerified={vi.fn()}
      />,
    );

    const group = screen.getByRole("group", { name: /رمز التحقق/ });
    await user.click(screen.getByLabelText("الرقم 1 من 6"));
    await user.keyboard("111111");

    expect(await screen.findByText("انقطاع الاتصال بالشبكة")).toBeInTheDocument();
    expect(group.className).not.toContain("animate-herafy-otp-shake");

    await user.click(screen.getByRole("button", { name: "إعادة المحاولة" }));
    await user.click(screen.getByLabelText("الرقم 1 من 6"));
    await user.keyboard("222222");

    expect(
      await screen.findByText("رمز التحقق غير صحيح أو منتهي الصلاحية"),
    ).toBeInTheDocument();
    expect(group.className).toContain("animate-herafy-otp-shake");
  });

  it("preserves entered RegisterForm data when navigating back and remounting", async () => {
    const user = userEvent.setup();
    const { unmount } = renderWithProviders(<RegisterForm />);

    await user.click(screen.getByRole("radio", { name: /حساب مقدم خدمة/ }));
    await user.type(
      screen.getByLabelText(/^الاسم (?:ال|بال)كامل/),
      "محمود النجار",
    );
    await user.type(
      screen.getByLabelText(/^البريد الإلكتروني/),
      "mahmoud@herafy.local",
    );
    await user.type(screen.getByLabelText(/^رقم الهاتف/), "01012345678");

    unmount();

    renderWithProviders(<RegisterForm />);
    expect(
      screen.getByRole("radio", { name: /حساب مقدم خدمة/ }),
    ).toBeChecked();
    expect(screen.getByLabelText(/^الاسم (?:ال|بال)كامل/)).toHaveValue(
      "محمود النجار",
    );
    expect(screen.getByLabelText(/^البريد الإلكتروني/)).toHaveValue(
      "mahmoud@herafy.local",
    );
    expect(screen.getByLabelText(/^رقم الهاتف/)).toHaveValue("01012345678");
  });
});
