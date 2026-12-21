import * as React from "react";
import { render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { AuthGuard } from "@/features/authentication/components/auth-guard";
import { LoginForm } from "@/features/authentication/components/login-form";
import { RegisterForm } from "@/features/authentication/components/register-form";
import { authDraftStorage } from "@/features/authentication/services/auth-draft-storage";
import { sessionStorageAdapter } from "@/features/authentication/services/session-storage";
import { AppProviders } from "@/providers/app-providers";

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

describe("Authentication Integration Flows (Aligned Backend Contracts)", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    sessionStorageAdapter.clear();
    authDraftStorage.clearAll();
    mockPathname = "/login";
    mockSearchParams = new URLSearchParams();
  });

  it("registers a Craftsman (ServiceProvider) and navigates to /verify-otp?email=...", async () => {
    const user = userEvent.setup();
    const fetchMock = vi.fn().mockResolvedValue(
      new Response(
        JSON.stringify({
          message: "Registration successful.",
          email: "craft@example.com",
        }),
        { status: 200, headers: { "content-type": "application/json" } },
      ),
    );
    globalThis.fetch = fetchMock as typeof fetch;

    render(
      <AppProviders>
        <RegisterForm />
      </AppProviders>,
    );

    await user.click(screen.getByRole("radio", { name: /حساب مقدم خدمة/ }));
    await user.type(screen.getByLabelText(/^الاسم (?:ال|بال)كامل/), "أحمد الحرفي");
    await user.type(
      screen.getByLabelText(/^البريد الإلكتروني/),
      "craft@example.com",
    );
    await user.type(screen.getByLabelText(/^رقم الهاتف/), "01019482731");
    await user.type(screen.getByLabelText(/^كلمة المرور/), "Password123");
    await user.type(screen.getByLabelText(/^تأكيد كلمة المرور/), "Password123");
    await user.click(
      screen.getByRole("button", { name: "متابعة وتأكيد البريد الإلكتروني" }),
    );

    await waitFor(() => {
      expect(mockPush).toHaveBeenCalledWith(
        "/verify-otp?email=craft%40example.com&flow=register",
      );
    });

    const sentBody = JSON.parse(fetchMock.mock.calls[0][1].body as string);
    expect(sentBody.role).toBe("Craftsman");
  }, 15_000);

  it("authenticates Customer via LoginForm, stores JWT, and redirects to /client/dashboard", async () => {
    const user = userEvent.setup();
    globalThis.fetch = vi.fn().mockResolvedValue(
      new Response(
        JSON.stringify({
          token: "jwt-access-123",
          expiresAt: "2026-12-15T00:00:00Z",
          userId: "c1",
          fullName: "عميل حرفي",
          email: "client@example.com",
          roles: ["Customer"],
        }),
        { status: 200, headers: { "content-type": "application/json" } },
      ),
    ) as typeof fetch;

    render(
      <AppProviders>
        <LoginForm />
      </AppProviders>,
    );

    await user.type(
      screen.getByLabelText(/^البريد الإلكتروني/),
      "client@example.com",
    );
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
    globalThis.fetch = vi.fn().mockResolvedValue(
      new Response(
        JSON.stringify({
          userId: "c1",
          fullName: "عميل حرفي",
          email: "client@example.com",
          roles: ["Customer"],
        }),
        { status: 200, headers: { "content-type": "application/json" } },
      ),
    ) as typeof fetch;

    sessionStorageAdapter.set({
      user: {
        id: "c1",
        fullName: "عميل حرفي",
        email: "client@example.com",
        role: "Client",
        isEmailConfirmed: true,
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
