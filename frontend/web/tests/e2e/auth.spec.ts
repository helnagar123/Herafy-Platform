import fs from "node:fs";
import { expect, test } from "@playwright/test";

const BACKEND_LOG_PATH =
  process.env.BACKEND_LOG_PATH ??
  "C:\\Users\\ASUS\\.gemini\\antigravity\\brain\\195db841-a1ce-4eb5-bf45-b4b1b0ff0102\\.system_generated\\tasks\\task-424.log";

function extractLatestOtp(
  email: string,
  kind: "OTP Code:" | "Password reset code:",
): string | null {
  if (!fs.existsSync(BACKEND_LOG_PATH)) return null;
  const raw = fs.readFileSync(BACKEND_LOG_PATH, "utf8");
  const escapedEmail = email.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  const regex = new RegExp(
    `Email to ${escapedEmail}[\\s\\S]*?${kind}\\s*(\\d{6})`,
    "g",
  );
  const matches = [...raw.matchAll(regex)];
  return matches.length > 0 ? matches[matches.length - 1][1] : null;
}

test.describe("Module 01 — Real Backend-Frontend Integration E2E", () => {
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

  test("executes real Register -> Confirm Email OTP -> Login -> Provider Dashboard -> /unauthorized -> Logout -> Forgot/Reset Password -> Login", async ({
    page,
  }) => {
    const consoleErrors: string[] = [];
    page.on("console", (msg) => {
      if (msg.type() === "error") consoleErrors.push(msg.text());
    });

    const ts = Date.now();
    const email = `e2e_${ts}@herafy.local`;
    const phone = `010${String(ts).slice(-8)}`;
    const pass = "TestPass123";
    const newPass = "NewPass456";

    // 1. Register as ServiceProvider (Craftsman)
    await page.goto("/register", { waitUntil: "networkidle" });
    await expect(page.locator("html")).toHaveAttribute("lang", "ar");
    await expect(page.locator("html")).toHaveAttribute("dir", "rtl");

    await page.getByText("حساب مقدم خدمة").click();
    await page.getByLabel(/^الاسم (?:ال|بال)كامل/).fill("أحمد الحرفي");
    await page.getByLabel(/^البريد الإلكتروني/).fill(email);
    await page.getByLabel(/^رقم الهاتف/).fill(phone);
    await page.getByLabel(/^كلمة المرور/).fill(pass);
    await page.getByLabel(/^تأكيد كلمة المرور/).fill(pass);
    await page
      .getByRole("button", { name: "متابعة وتأكيد البريد الإلكتروني" })
      .click();

    await expect(page).toHaveURL(/\/verify-otp\?email=/, { timeout: 15_000 });
    await expect(
      page.getByRole("button", { name: /تأكيد الرمز/ }),
    ).toHaveCount(0);

    // 2. Read real OTP from Backend ConsoleEmailSender log & auto-verify
    let confirmOtp = "";
    await expect
      .poll(
        () => {
          const found = extractLatestOtp(email, "OTP Code:");
          if (found) confirmOtp = found;
          return Boolean(found);
        },
        { timeout: 10_000 },
      )
      .toBe(true);
    await page.getByLabel("الرقم 1 من 6").click();
    await page.keyboard.type(confirmOtp);

    await expect(page).toHaveURL(/\/login\?confirmed=1/, { timeout: 15_000 });
    await expect(
      page.getByText("تم تأكيد البريد الإلكتروني بنجاح"),
    ).toBeVisible();

    // 3. Login with confirmed Craftsman account
    await page.getByLabel(/^البريد الإلكتروني/).fill(email);
    await page.getByLabel(/^كلمة المرور/).fill(pass);
    await page.getByRole("button", { name: "تسجيل الدخول" }).click();

    await expect(page).toHaveURL(/\/provider\/dashboard/, { timeout: 15_000 });
    await expect(
      page.getByRole("heading", { name: "لوحة تحكم مقدم الخدمة" }),
    ).toBeVisible();
    await expect(page.getByText("أحمد الحرفي")).toBeVisible();

    // 4. Cross-role access -> /unauthorized -> back to own dashboard
    await page.goto("/client/dashboard");
    await expect(page).toHaveURL(/\/unauthorized/);
    await page.getByRole("link", { name: "العودة إلى لوحتي" }).click();
    await expect(page).toHaveURL(/\/provider\/dashboard/);

    // 5. Logout
    await page.getByRole("button", { name: "تسجيل الخروج" }).click();
    await expect(page).toHaveURL(/\/login/);

    // 6. Real Forgot Password -> OTP -> Reset Password -> Login with new password
    await page.getByRole("link", { name: "نسيت كلمة المرور؟" }).click();
    await expect(page).toHaveURL(/\/forgot-password/);

    await page.getByLabel(/^البريد الإلكتروني المسجل/).fill(email);
    await page.getByRole("button", { name: "إرسال رمز التحقق" }).click();
    await expect(page.getByLabel("الرقم 1 من 6")).toBeVisible({
      timeout: 15_000,
    });

    let resetOtp = "";
    await expect
      .poll(
        () => {
          const found = extractLatestOtp(email, "Password reset code:");
          if (found) resetOtp = found;
          return Boolean(found);
        },
        { timeout: 10_000 },
      )
      .toBe(true);
    await page.getByLabel("الرقم 1 من 6").click();
    await page.keyboard.type(resetOtp);

    await expect(page.getByLabel(/^كلمة المرور الجديدة/)).toBeVisible({
      timeout: 10_000,
    });
    await page.getByLabel(/^كلمة المرور الجديدة/).fill(newPass);
    await page.getByLabel(/^تأكيد كلمة المرور الجديدة/).fill(newPass);
    await page
      .getByRole("button", { name: "حفظ كلمة المرور الجديدة" })
      .click();

    await expect(
      page.getByText("تم تغيير كلمة المرور بنجاح"),
    ).toBeVisible({ timeout: 15_000 });

    await page.getByRole("button", { name: "الانتقال إلى تسجيل الدخول" }).click();
    await expect(page).toHaveURL(/\/login/);

    await page.getByLabel(/^البريد الإلكتروني/).fill(email);
    await page.getByLabel(/^كلمة المرور/).fill(newPass);
    await page.getByRole("button", { name: "تسجيل الدخول" }).click();

    await expect(page).toHaveURL(/\/provider\/dashboard/, { timeout: 15_000 });
    expect(consoleErrors).toEqual([]);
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
        "/verify-otp?email=test@example.com&flow=register",
        "/forgot-password",
        "/admin/login",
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

  test("supports reduced-motion preference and interactive auth animations without console errors", async ({
    page,
  }) => {
    const consoleErrors: string[] = [];
    page.on("console", (msg) => {
      if (msg.type() === "error") consoleErrors.push(msg.text());
    });

    await page.emulateMedia({ reducedMotion: "reduce" });
    await page.goto("/login", { waitUntil: "networkidle" });

    // Password reveal toggle (#2)
    const passwordInput = page.getByLabel(/^كلمة المرور/);
    await passwordInput.fill("Secret123");
    await page.getByRole("button", { name: "إظهار كلمة المرور" }).click();
    await expect(passwordInput).toHaveAttribute("type", "text");
    await page.getByRole("button", { name: "إخفاء كلمة المرور" }).click();
    await expect(passwordInput).toHaveAttribute("type", "password");

    // Top header toggle stays above cards & flips between /login and /register (#1)
    const headerToggle = page.getByRole("tablist", {
      name: "التبديل بين تسجيل الدخول وإنشاء حساب",
    });
    await expect(headerToggle).toBeVisible();
    await headerToggle.getByRole("tab", { name: "إنشاء حساب جديد" }).click();
    await expect(page).toHaveURL(/\/register/);

    // Password requirements hidden until typing (#3) + Role selection (#12)
    await expect(page.getByText("8 أحرف على الأقل")).toHaveCount(0);
    await page.getByText("حساب مقدم خدمة").click();
    await page.getByLabel(/^الاسم (?:ال|بال)كامل/).fill("عمرو التجريبي");
    await page.getByLabel(/^كلمة المرور/).fill("StrongPass123");
    await expect(page.getByText("قوية")).toBeVisible();
    await expect(page.getByText("8 أحرف على الأقل")).toBeVisible();

    // Form draft survives switching to Login and returning to Register
    await headerToggle.getByRole("tab", { name: "تسجيل الدخول" }).click();
    await expect(page).toHaveURL(/\/login/);
    await headerToggle.getByRole("tab", { name: "إنشاء حساب جديد" }).click();
    await expect(page).toHaveURL(/\/register/);
    await expect(page.getByLabel(/^الاسم (?:ال|بال)كامل/)).toHaveValue(
      "عمرو التجريبي",
    );

    expect(consoleErrors).toEqual([]);
  });

  test("renders full-viewport scenic layout consistently across the entire Auth module", async ({
    page,
  }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto("/login", { waitUntil: "networkidle" });

    // Full-viewport background covers entire window
    const bgLayer = page.locator("div.fixed.inset-0").first();
    const bgBox = await bgLayer.boundingBox();
    expect(bgBox?.width).toBe(1280);
    expect(bgBox?.height).toBe(800);

    // Static SVG logo (transparent background) & centered single-column layout
    const header = page.locator("header");
    const headerLoginBox = await header.boundingBox();
    const logoSvg = header.locator('svg[aria-label="حرفي"]');
    await expect(logoSvg).toBeVisible();

    const logoBg = await logoSvg.evaluate((el) =>
      window.getComputedStyle(el.parentElement as HTMLElement).backgroundColor,
    );
    expect(logoBg).toBe("rgba(0, 0, 0, 0)");

    await expect(page.locator("aside")).toHaveCount(0);
    await expect(page.locator("main h1")).toHaveText("تسجيل الدخول");
    const scenicForm = page.locator("main .auth-scenic");
    await expect(scenicForm).toBeVisible();
    const loginFormBox = await scenicForm.boundingBox();
    expect(loginFormBox).not.toBeNull();
    if (loginFormBox) {
      const centerDelta = Math.abs(loginFormBox.x + loginFormBox.width / 2 - 640);
      expect(centerDelta).toBeLessThan(20);
    }

    const headerToggle = page.getByRole("tablist", {
      name: "التبديل بين تسجيل الدخول وإنشاء حساب",
    });
    await headerToggle.getByRole("tab", { name: "إنشاء حساب جديد" }).click();
    await expect(page).toHaveURL(/\/register/);
    await page.waitForTimeout(350);

    await expect(page.locator("main h1")).toHaveText("إنشاء حساب جديد");

    const headerRegisterBox = await header.boundingBox();
    expect(Math.abs((headerLoginBox?.y ?? 0) - (headerRegisterBox?.y ?? 0))).toBeLessThanOrEqual(2);

    for (const [route, expectedHeading] of [
      ["/verify-otp?email=test@example.com&flow=register", /تأكيد/],
      ["/forgot-password", /استعادة/],
      ["/admin/login", /دخول الإدارة/],
    ] as const) {
      await page.goto(route, { waitUntil: "networkidle" });
      await expect(page.locator("main")).toContainText(expectedHeading);
      await expect(page.locator("main .auth-scenic")).toBeVisible();
      const formBox = await page.locator("main .auth-scenic").boundingBox();
      expect(formBox).not.toBeNull();
      if (formBox) {
        const delta = Math.abs(formBox.x + formBox.width / 2 - 640);
        expect(delta).toBeLessThan(20);
      }
      const routeBg = await page.locator("div.fixed.inset-0").first().boundingBox();
      expect(routeBg?.width).toBe(1280);
      expect(routeBg?.height).toBe(800);
    }
  });
});
