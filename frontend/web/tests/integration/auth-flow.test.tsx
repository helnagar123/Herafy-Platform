import * as React from "react";
import { render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi, beforeEach } from "vitest";
import { AppProviders } from "@/providers/app-providers";
import { AuthGuard } from "@/features/authentication/components/auth-guard";
import { LoginForm } from "@/features/authentication/components/login-form";
import { RegisterForm } from "@/features/authentication/components/register-form";
import { sessionStorageAdapter } from "@/features/authentication/services/session-storage";

const mockPush = vi.fn();
const mockReplace = vi.fn();
let mockPathname = "/login";
let mockSearchParams = new URLSearchParams();

vi.mock("next/navigation", () => ({
  useRouter: () => ({
    push: mockPush,
    replace: mockReplace,
  }),
  usePathname: () => mockPathname,
  useSearchParams: () => mockSearchParams,
}));

describe("Authentication Integration Flows (Mocked HTTP Boundary)", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    sessionStorageAdapter.clear();
    mockPathname = "/login";
    mockSearchParams = new URLSearchParams();
  });

  it("registers a ServiceProvider and navigates to /verify-otp with flow=register", async () => {
    const user = userEvent.setup();
    globalThis.fetch = vi.fn().mockResolvedValue(
      new Response(
        JSON.stringify({
          phoneNumber: "01019482731",
          requiresOtpVerification: true,
          resendCooldownSeconds: 45,
        }),
        { status: 201, headers: { "content-type": "application/json" } },
      ),
    ) as typeof fetch;

    render(
      <AppProviders>
        <RegisterForm />
      </AppProviders>,
    );

    await user.click(screen.getByRole("radio", { name: /حساب مقدم خدمة/ }));
    await user.type(screen.getByLabelText(/رقم الهاتف المصري/), "01019482731");
    await user.type(screen.getByLabelText(/^كلمة المرور/), "Password123");
    await user.type(screen.getByLabelText(/تأكيد كلمة المرور/), "Password123");
    await user.click(
      screen.getByRole("button", { name: "متابعة وتأكيد رقم الهاتف" }),
    );

    await waitFor(() => {
      expect(mockPush).toHaveBeenCalledWith(
        "/verify-otp?phone=01019482731&flow=register&cooldown=45",
      );
    });
  });

  it("authenticates Client via LoginForm, persists JWT session, and redirects to /client/dashboard", async () => {
    const user = userEvent.setup();
    globalThis.fetch = vi.fn().mockResolvedValue(
      new Response(
        JSON.stringify({
          accessToken: "jwt-access-123",
          refreshToken: "jwt-refresh-123",
          user: {
            id: "c1",
            phoneNumber: "01019482731",
            role: "Client",
            isPhoneVerified: true,
          },
        }),
        { status: 200, headers: { "content-type": "application/json" } },
      ),
    ) as typeof fetch;

    render(
      <AppProviders>
        <LoginForm />
      </AppProviders>,
    );

    await user.type(screen.getByLabelText(/رقم الهاتف/), "01019482731");
    await user.type(screen.getByLabelText(/^كلمة المرور/), "Password123");
    await user.click(screen.getByRole("button", { name: "تسجيل الدخول" }));

    await waitFor(() => {
      expect(mockReplace).toHaveBeenCalledWith("/client/dashboard");
    });
    expect(sessionStorageAdapter.get()?.tokens.accessToken).toBe(
      "jwt-access-123",
    );
  });

  it("redirects authenticated Client accessing /provider/dashboard to /unauthorized", async () => {
    mockPathname = "/provider/dashboard";
    sessionStorageAdapter.set({
      user: {
        id: "c1",
        phoneNumber: "01019482731",
        role: "Client",
        isPhoneVerified: true,
      },
      tokens: { accessToken: "jwt-access-123" },
      rememberMe: false,
    });

    render(
      <AppProviders>
        <AuthGuard allowedRole="ServiceProvider">
          <div>Protected Provider Page</div>
        </AuthGuard>
      </AppProviders>,
    );

    await waitFor(() => {
      expect(mockReplace).toHaveBeenCalledWith("/unauthorized");
    });
    expect(
      screen.queryByText("Protected Provider Page"),
    ).not.toBeInTheDocument();
  });
});
