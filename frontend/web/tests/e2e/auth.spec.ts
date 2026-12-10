import { expect, test } from "@playwright/test";

test.describe("Module 01 — Authentication & Authorization E2E", () => {
  test("redirects unauthenticated requests from protected dashboards to respective login pages", async ({
    page,
  }) => {
    await page.goto("/client/dashboard");
    await expect(page).toHaveURL(/\/login\?redirect=%2Fclient%2Fdashboard/);

    await page.goto("/admin/dashboard");
    await expect(page).toHaveURL(
      /\/admin\/login\?redirect=%2Fadmin%2Fdashboard/,
    );
  });

  test("completes Registration -> OTP auto-verification -> Provider Dashboard flow", async ({
    page,
  }) => {
    await page.route("**/api/v1/auth/register", async (route) => {
      await route.fulfill({
        status: 201,
        contentType: "application/json",
        body: JSON.stringify({
          phoneNumber: "01019482731",
          requiresOtpVerification: true,
          resendCooldownSeconds: 45,
        }),
      });
    });

    await page.route("**/api/v1/auth/verify-otp", async (route) => {
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({
          verified: true,
          accessToken: "jwt-provider-token",
          user: {
            id: "prov-1",
            phoneNumber: "01019482731",
            role: "ServiceProvider",
            isPhoneVerified: true,
          },
        }),
      });
    });

    await page.goto("/register");
    await expect(page.locator("html")).toHaveAttribute("lang", "ar");
    await expect(page.locator("html")).toHaveAttribute("dir", "rtl");

    await page.getByText("حساب مقدم خدمة (حرفي أو مقاول)").click();
    await page.getByLabel(/رقم الهاتف المصري/).fill("01019482731");
    await page.getByLabel(/^كلمة المرور/).fill("Password123");
    await page.getByLabel(/^تأكيد كلمة المرور/).fill("Password123");
    await page
      .getByRole("button", { name: "متابعة وتأكيد رقم الهاتف" })
      .click();

    await expect(page).toHaveURL(/\/verify-otp\?phone=01019482731/);
    await expect(
      page.getByRole("button", { name: /تأكيد الرمز/ }),
    ).toHaveCount(0);

    await page.getByLabel("الرقم 1 من 6").click();
    await page.keyboard.type("482910");

    await expect(page).toHaveURL(/\/provider\/dashboard/, { timeout: 10_000 });
    await expect(
      page.getByRole("heading", { name: "لوحة تحكم مقدم الخدمة" }),
    ).toBeVisible();
  });

  test("authenticates Client, blocks cross-role dashboard via /unauthorized, and logs out", async ({
    page,
  }) => {
    await page.route("**/api/v1/auth/login", async (route) => {
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({
          accessToken: "jwt-client-token",
          user: {
            id: "client-1",
            phoneNumber: "01019482731",
            role: "Client",
            isPhoneVerified: true,
          },
        }),
      });
    });

    await page.route("**/api/v1/auth/logout", async (route) => {
      await route.fulfill({ status: 204 });
    });

    await page.goto("/login");
    await page.getByLabel(/رقم الهاتف/).fill("01019482731");
    await page.getByLabel(/^كلمة المرور/).fill("Password123");
    await page.getByRole("button", { name: "تسجيل الدخول" }).click();

    await expect(page).toHaveURL(/\/client\/dashboard/);
    await expect(
      page.getByRole("heading", { name: "لوحة تحكم العميل" }),
    ).toBeVisible();

    // Cross-role attempt
    await page.goto("/provider/dashboard");
    await expect(page).toHaveURL(/\/unauthorized/);
    await expect(
      page.getByRole("heading", { name: "غير مصرح لك بالوصول إلى هذه الصفحة" }),
    ).toBeVisible();

    await page.getByRole("link", { name: "العودة إلى لوحتي" }).click();
    await expect(page).toHaveURL(/\/client\/dashboard/);

    await page.getByRole("button", { name: "تسجيل الخروج" }).click();
    await expect(page).toHaveURL(/\/login/);
  });

  test("authenticates Administrator on isolated /admin/login portal", async ({
    page,
  }) => {
    await page.route("**/api/v1/auth/admin/login", async (route) => {
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({
          accessToken: "jwt-admin-token",
          user: {
            id: "admin-1",
            phoneNumber: "01000000000",
            role: "Administrator",
            isPhoneVerified: true,
          },
        }),
      });
    });

    await page.goto("/admin/login");
    await expect(page.getByText("إنشاء حساب جديد")).toHaveCount(0);

    await page.getByLabel(/معرّف حساب الإدارة/).fill("admin@herafy.com");
    await page.getByLabel(/^كلمة المرور/).fill("AdminPass123");
    await page
      .getByRole("button", { name: "تسجيل الدخول إلى لوحة الإدارة" })
      .click();

    await expect(page).toHaveURL(/\/admin\/dashboard/);
    await expect(
      page.getByRole("heading", { name: "لوحة تحكم الإدارة" }),
    ).toBeVisible();
  });

  test("verifies zero horizontal overflow across mobile, tablet, and desktop viewports", async ({
    page,
  }) => {
    const viewports = [
      { width: 375, height: 812 },
      { width: 768, height: 1024 },
      { width: 1440, height: 900 },
    ];

    for (const vp of viewports) {
      await page.setViewportSize(vp);
      for (const path of [
        "/register",
        "/login",
        "/verify-otp?phone=01019482731&flow=register",
      ]) {
        await page.goto(path);
        const overflow = await page.evaluate(
          () =>
            document.documentElement.scrollWidth >
            document.documentElement.clientWidth,
        );
        expect(overflow, `Overflow on ${path} at ${vp.width}px`).toBe(false);
      }
    }
  });
});
