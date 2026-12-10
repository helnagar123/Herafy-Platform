import { describe, expect, it, vi, beforeEach, afterEach } from "vitest";
import {
  adminLoginSchema,
  egyptianPhoneSchema,
  loginSchema,
  otpSchema,
  registerSchema,
  resetPasswordSchema,
} from "../schemas/auth.schemas";
import { mapAuthErrorToAlert } from "../services/auth.error-mapper";
import {
  getDashboardRouteForRole,
  getLoginRouteForPathname,
  getRequiredRoleForPathname,
  getRoleLabelAr,
} from "../services/route-helpers";
import { apiClient, configureApiClientAuth } from "@/lib/api/api-client";
import { ApiClientError } from "@/types/api.types";

describe("auth.schemas", () => {
  it("validates Egyptian mobile numbers", () => {
    expect(egyptianPhoneSchema.safeParse("01019482731").success).toBe(true);
    expect(egyptianPhoneSchema.safeParse("01112345678").success).toBe(true);
    expect(egyptianPhoneSchema.safeParse("01212345678").success).toBe(true);
    expect(egyptianPhoneSchema.safeParse("01512345678").success).toBe(true);
    expect(egyptianPhoneSchema.safeParse("01912345678").success).toBe(false);
    expect(egyptianPhoneSchema.safeParse("010123").success).toBe(false);
  });

  it("enforces mutually exclusive register role and matching passwords", () => {
    const valid = registerSchema.safeParse({
      role: "Client",
      phoneNumber: "01019482731",
      password: "Password123",
      confirmPassword: "Password123",
    });
    expect(valid.success).toBe(true);

    const mismatch = registerSchema.safeParse({
      role: "ServiceProvider",
      phoneNumber: "01019482731",
      password: "Password123",
      confirmPassword: "Password999",
    });
    expect(mismatch.success).toBe(false);

    const invalidRole = registerSchema.safeParse({
      role: "Administrator",
      phoneNumber: "01019482731",
      password: "Password123",
      confirmPassword: "Password123",
    });
    expect(invalidRole.success).toBe(false);
  });

  it("validates login, admin login, otp, and reset password schemas", () => {
    expect(
      loginSchema.safeParse({
        phoneNumber: "01019482731",
        password: "secret",
        rememberMe: true,
      }).success,
    ).toBe(true);

    expect(
      adminLoginSchema.safeParse({
        identifier: "admin@herafy.com",
        password: "secret",
      }).success,
    ).toBe(true);

    expect(otpSchema.safeParse({ code: "019284" }).success).toBe(true);
    expect(otpSchema.safeParse({ code: "123" }).success).toBe(false);

    expect(
      resetPasswordSchema.safeParse({
        newPassword: "NewPass123",
        confirmNewPassword: "NewPass123",
      }).success,
    ).toBe(true);
  });
});

describe("auth.error-mapper", () => {
  it("maps all 7 approved authentication error codes to Arabic alerts", () => {
    expect(
      mapAuthErrorToAlert(
        new ApiClientError({
          message: "",
          status: 401,
          code: "INVALID_CREDENTIALS",
        }),
      ).title,
    ).toBe("بيانات الدخول غير صحيحة");

    expect(
      mapAuthErrorToAlert(
        new ApiClientError({
          message: "",
          status: 403,
          code: "PHONE_NOT_VERIFIED",
        }),
      ).actionType,
    ).toBe("verify_phone");

    expect(
      mapAuthErrorToAlert(
        new ApiClientError({
          message: "",
          status: 400,
          code: "OTP_EXPIRED",
        }),
      ).actionType,
    ).toBe("resend_otp");

    expect(
      mapAuthErrorToAlert(
        new ApiClientError({
          message: "",
          status: 429,
          code: "RATE_LIMITED",
        }),
      ).title,
    ).toBe("تجاوزت الحد المسموح للمحاولات");

    expect(
      mapAuthErrorToAlert(
        new ApiClientError({
          message: "",
          status: 403,
          code: "ACCOUNT_SUSPENDED",
        }),
      ).title,
    ).toBe("تم حظر الحساب من الإدارة");

    expect(
      mapAuthErrorToAlert(
        new ApiClientError({
          message: "",
          status: 0,
          code: "NETWORK_ERROR",
        }),
      ).icon,
    ).toBe("wifi-off");

    expect(
      mapAuthErrorToAlert(
        new ApiClientError({
          message: "",
          status: 401,
          code: "SESSION_EXPIRED",
        }),
      ).title,
    ).toBe("انتهت جلسة العمل (Session Expired)");
  });
});

describe("route-helpers", () => {
  it("maps roles to dedicated dashboards and login routes", () => {
    expect(getDashboardRouteForRole("Client")).toBe("/client/dashboard");
    expect(getDashboardRouteForRole("ServiceProvider")).toBe(
      "/provider/dashboard",
    );
    expect(getDashboardRouteForRole("Administrator")).toBe("/admin/dashboard");

    expect(getRequiredRoleForPathname("/client/dashboard")).toBe("Client");
    expect(getRequiredRoleForPathname("/provider/dashboard")).toBe(
      "ServiceProvider",
    );
    expect(getRequiredRoleForPathname("/admin/dashboard")).toBe(
      "Administrator",
    );
    expect(getRequiredRoleForPathname("/admin/login")).toBeNull();
    expect(getLoginRouteForPathname("/admin/dashboard")).toBe("/admin/login");
    expect(getLoginRouteForPathname("/client/dashboard")).toBe("/login");
    expect(getRoleLabelAr("ServiceProvider")).toBe("مقدم خدمة");
  });
});

describe("apiClient", () => {
  const originalFetch = globalThis.fetch;

  beforeEach(() => {
    configureApiClientAuth({
      getAccessToken: () => "initial-token",
    });
  });

  afterEach(() => {
    globalThis.fetch = originalFetch;
    vi.restoreAllMocks();
  });

  it("attaches Bearer token and retries once after 401 refresh", async () => {
    const refreshSession = vi.fn().mockResolvedValue("refreshed-token");
    configureApiClientAuth({
      getAccessToken: () => "initial-token",
      refreshSession,
    });

    const fetchMock = vi
      .fn()
      .mockResolvedValueOnce(
        new Response(JSON.stringify({ message: "expired" }), {
          status: 401,
          headers: { "content-type": "application/json" },
        }),
      )
      .mockResolvedValueOnce(
        new Response(JSON.stringify({ ok: true }), {
          status: 200,
          headers: { "content-type": "application/json" },
        }),
      );

    globalThis.fetch = fetchMock as typeof fetch;

    const result = await apiClient.get<{ ok: boolean }>("/api/v1/auth/me");
    expect(result.ok).toBe(true);
    expect(refreshSession).toHaveBeenCalledTimes(1);
    expect(fetchMock).toHaveBeenCalledTimes(2);
  });

  it("normalizes network failures into NETWORK_ERROR", async () => {
    globalThis.fetch = vi
      .fn()
      .mockRejectedValue(new TypeError("Failed to fetch")) as typeof fetch;

    await expect(apiClient.get("/api/v1/auth/me")).rejects.toMatchObject({
      code: "NETWORK_ERROR",
      status: 0,
    });
  });
});
