import { z } from "zod";

// Matches Backend PhoneNumberHelper.TryNormalize (01X, +201X, 00201X, 201X)
const EGYPTIAN_PHONE_REGEX = /^(?:\+?20|0020|0)?1[0125][0-9]{8}$/;

// Matches Backend ASP.NET Identity options: min 8, lowercase + uppercase + digit
const PASSWORD_POLICY_REGEX = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$/;

export const fullNameSchema = z
  .string()
  .trim()
  .min(1, "يرجى إدخال الاسم الكامل")
  .max(150, "يجب ألا يتجاوز الاسم الكامل 150 حرفاً");

export const emailSchema = z
  .string()
  .trim()
  .min(1, "يرجى إدخال البريد الإلكتروني")
  .max(256, "البريد الإلكتروني طويل جداً")
  .email("يرجى إدخال بريد إلكتروني صحيح");

export const egyptianPhoneSchema = z
  .string()
  .trim()
  .min(1, "يرجى إدخال رقم الهاتف المصري")
  .transform((val) => val.replace(/[\s-]/g, ""))
  .refine(
    (val) => EGYPTIAN_PHONE_REGEX.test(val),
    "يرجى إدخال رقم هاتف مصري صحيح (يبدأ بـ 010 أو 011 أو 012 أو 015)",
  );

export const passwordPolicySchema = z
  .string()
  .min(8, "يجب أن تتكون كلمة المرور من 8 أحرف على الأقل")
  .regex(
    PASSWORD_POLICY_REGEX,
    "يجب أن تتضمن كلمة المرور 8 أحرف على الأقل مع حرف إنجليزي صغير وحرف كبير ورقم",
  );

export const registerSchema = z
  .object({
    role: z.enum(["Client", "ServiceProvider"], {
      error: "يرجى اختيار نوع الحساب",
    }),
    fullName: fullNameSchema,
    email: emailSchema,
    phoneNumber: egyptianPhoneSchema,
    password: passwordPolicySchema,
    confirmPassword: z.string().min(1, "يرجى تأكيد كلمة المرور"),
  })
  .refine((data) => data.password === data.confirmPassword, {
    message: "كلمة المرور وتأكيد كلمة المرور غير متطابقتين",
    path: ["confirmPassword"],
  });

export type RegisterFormValues = z.infer<typeof registerSchema>;

export const loginSchema = z.object({
  email: emailSchema,
  password: z.string().min(1, "يرجى إدخال كلمة المرور"),
  rememberMe: z.boolean(),
});

export type LoginFormValues = z.infer<typeof loginSchema>;

export const adminLoginSchema = z.object({
  email: emailSchema,
  password: z.string().min(1, "يرجى إدخال كلمة المرور"),
});

export type AdminLoginFormValues = z.infer<typeof adminLoginSchema>;

export const otpSchema = z.object({
  code: z
    .string()
    .trim()
    .regex(/^\d{6}$/, "يرجى إدخال رمز التحقق المكون من 6 أرقام"),
});

export type OtpFormValues = z.infer<typeof otpSchema>;

export const forgotPasswordEmailSchema = z.object({
  email: emailSchema,
});

export type ForgotPasswordEmailValues = z.infer<
  typeof forgotPasswordEmailSchema
>;

export const resetPasswordSchema = z
  .object({
    newPassword: passwordPolicySchema,
    confirmNewPassword: z
      .string()
      .min(1, "يرجى تأكيد كلمة المرور الجديدة"),
  })
  .refine((data) => data.newPassword === data.confirmNewPassword, {
    message: "كلمة المرور وتأكيد كلمة المرور غير متطابقتين",
    path: ["confirmNewPassword"],
  });

export type ResetPasswordValues = z.infer<typeof resetPasswordSchema>;
