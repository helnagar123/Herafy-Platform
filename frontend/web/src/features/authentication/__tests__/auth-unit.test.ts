import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { apiClient, configureApiClientAuth } from "@/lib/api/api-client";
import { ApiClientError } from "@/types/api.types";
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
  fromBackendRoles,
  getDashboardRouteForRole,
  getLoginRouteForPathname,
  getRequiredRoleForPathname,
  getRoleLabelAr,
  toBackendRole,
} from "../services/route-helpers";

describe("auth.schemas", () => {
  it("validates Egyptian mobile numbers matching Backend PhoneNumberHelper", () => {
    expect(egyptianPhoneSchema.safeParse("01019482731").success).toBe(true);
    expect(egyptianPhoneSchema.safeParse("+201019482731").success).toBe(true);
    expect(egyptianPhoneSchema.safeParse("00201112345678").success).toBe(true);
    expect(egyptianPhoneSchema.safeParse("01512345678").success).toBe(true);
    expect(egyptianPhoneSchema.safeParse("01912345678").success).toBe(false);
    expect(egyptianPhoneSchema.safeParse("010123").success).toBe(false);
  });

  it("enforces fullName, email, phone, password policy, and mutually exclusive roles", () => {
    const valid = registerSchema.safeParse({
      role: "Client",
      fullName: "أحمد محمد",
      email: "ahmed@example.com",
      phoneNumber: "01019482731",
      password: "Password123",
      confirmPassword: "Password123",
    });
    expect(valid.success).toBe(true);

    const mismatch = registerSchema.safeParse({
      role: "ServiceProvider",
      fullName: "أحمد محمد",
      email: "ahmed@example.com",
      phoneNumber: "01019482731",
      password: "Password123",
      confirmPassword: "Password999",
    });
    expect(mismatch.success).toBe(false);

    const invalidRole = registerSchema.safeParse({
      role: "Administrator",
      fullName: "Admin",
      email: "admin@example.com",
      phoneNumber: "01019482731",
      password: "Password123",
      confirmPassword: "Password123",
    });
    expect(invalidRole.success).toBe(false);

    const missingUppercase = registerSchema.safeParse({
      role: "Client",
      fullName: "أحمد محمد",
      email: "ahmed@example.com",
      phoneNumber: "01019482731",
      password: "password123",
      confirmPassword: "password123",
    });
    expect(missingUppercase.success).toBe(false);
  });

  it("translates English backend validation errors to Arabic without exposing English", () => {
    const mapped = mapAuthErrorToAlert(
      new ApiClientError({
        message: "Passwords must have at least one uppercase ('A'-'Z').",
        status: 400,
        code: "VALIDATION_ERROR",
      }),
    );
    expect(mapped.description).toContain("حرف إنجليزي كبير");
    expect(mapped.description).not.toMatch(/[A-Za-z]{4,}/);

    const unknownEnglish = mapAuthErrorToAlert(
      new ApiClientError({
        message: "Unexpected internal server error occurred.",
        status: 500,
        code: "UNKNOWN_ERROR",
      }),
    );
    expect(unknownEnglish.description).toBe(
      "حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.",
    );
  });

  it("validates login, admin login, otp, and reset password schemas", () => {
    expect(
      loginSchema.safeParse({
        email: "user@example.com",
        password: "Password123",
        rememberMe: true,
      }).success,
    ).toBe(true);

    expect(
      adminLoginSchema.safeParse({
        email: "admin@herafy.com",
        password: "Password123",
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
  it("maps authentication error codes to Arabic alerts", () => {
    expect(
      mapAuthErrorToAlert(
        new ApiClientError({
          message: "Invalid email or password.",
          status: 401,
          code: "INVALID_CREDENTIALS",
        }),
      ).title,
    ).toBe("بيانات الدخول غير صحيحة");

    expect(
      mapAuthErrorToAlert(
        new ApiClientError({
          message: "Email is not confirmed.",
          status: 401,
          code: "PHONE_NOT_VERIFIED",
        }),
      ).actionType,
    ).toBe("verify_email");

    expect(
      mapAuthErrorToAlert(
        new ApiClientError({
          message: "",
          status: 429,
          code: "RATE_LIMITED",
          retryAfterSeconds: 45,
        }),
      ).description,
    ).toContain("45");

    expect(
      mapAuthErrorToAlert(
        new ApiClientError({
          message: "",
          status: 0,
          code: "NETWORK_ERROR",
        }),
      ).icon,
    ).toBe("wifi-off");
  });
});

describe("route-helpers", () => {
  it("maps Backend roles (Customer, Craftsman, Admin) to Web roles and routes", () => {
    expect(toBackendRole("Client")).toBe("Customer");
    expect(toBackendRole("ServiceProvider")).toBe("Craftsman");
    expect(fromBackendRoles(["Customer"])).toBe("Client");
    expect(fromBackendRoles(["Craftsman"])).toBe("ServiceProvider");
    expect(fromBackendRoles(["Admin"])).toBe("Administrator");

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
      getAccessToken: () => "jwt-token",
    });
  });

  afterEach(() => {
    globalThis.fetch = originalFetch;
    vi.restoreAllMocks();
  });

  it("parses ASP.NET Core application/problem+json responses and Retry-After header", async () => {
    globalThis.fetch = vi.fn().mockResolvedValue(
      new Response(
        JSON.stringify({
          title: "Too many requests",
          detail: "Please wait 60 seconds before trying again.",
          status: 429,
        }),
        {
          status: 429,
          headers: {
            "content-type": "application/problem+json; charset=utf-8",
            "Retry-After": "60",
          },
        },
      ),
    ) as typeof fetch;

    await expect(
      apiClient.post("/api/auth/resend-confirmation", { email: "a@b.com" }),
    ).rejects.toMatchObject({
      code: "RATE_LIMITED",
      status: 429,
      retryAfterSeconds: 60,
    });
  });

  it("normalizes network failures into NETWORK_ERROR", async () => {
    globalThis.fetch = vi
      .fn()
      .mockRejectedValue(new TypeError("Failed to fetch")) as typeof fetch;

    await expect(apiClient.get("/api/auth/me")).rejects.toMatchObject({
      code: "NETWORK_ERROR",
      status: 0,
    });
  });
});
