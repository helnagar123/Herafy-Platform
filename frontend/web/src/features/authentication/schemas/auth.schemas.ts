import { z } from "zod";

const EGYPTIAN_PHONE_REGEX = /^01[0125][0-9]{8}$/;
const PASSWORD_HAS_LETTER_AND_DIGIT = /^(?=.*[A-Za-z\u0621-\u064A])(?=.*\d).{8,}$/;

export const egyptianPhoneSchema = z
  .string()
  .trim()
  .min(1, "يرجى إدخال رقم الهاتف المصري")
  .regex(
    EGYPTIAN_PHONE_REGEX,
    "يرجى إدخال رقم هاتف مصري صحيح مكون من 11 رقماً (يبدأ بـ 010 أو 011 أو 012 أو 015)",
  );

export const passwordPolicySchema = z
  .string()
  .min(8, "يجب أن تتكون كلمة المرور من 8 أحرف على الأقل")
  .regex(
    PASSWORD_HAS_LETTER_AND_DIGIT,
    "يجب أن تتضمن كلمة المرور 8 أحرف على الأقل مع أرقام وحروف",
  );

export const registerSchema = z
  .object({
    role: z.enum(["Client", "ServiceProvider"], {
      error: "يرجى اختيار نوع الحساب",
    }),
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
  phoneNumber: egyptianPhoneSchema,
  password: z.string().min(1, "يرجى إدخال كلمة المرور"),
  rememberMe: z.boolean(),
});

export type LoginFormValues = z.infer<typeof loginSchema>;

/**
 * Administrator login uses a generic identifier (phone/username/email) until
 * the Backend Admin authentication contract finalizes the exact field type.
 */
export const adminLoginSchema = z.object({
  identifier: z.string().trim().min(1, "يرجى إدخال معرّف حساب الإدارة"),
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

export const forgotPasswordPhoneSchema = z.object({
  phoneNumber: egyptianPhoneSchema,
});

export type ForgotPasswordPhoneValues = z.infer<
  typeof forgotPasswordPhoneSchema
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
