import type { FormAlertProps } from "@/components/shared/form-alert";
import { ApiClientError } from "@/types/api.types";

export interface MappedAuthError {
  variant: FormAlertProps["variant"];
  icon?: FormAlertProps["icon"];
  title: string;
  description: string;
  actionType?: "retry" | "verify_email" | "resend_otp" | "login";
  actionLabel?: string;
}

const ENGLISH_ERROR_TRANSLATIONS: Array<[RegExp, string]> = [
  [/already taken|already registered|already exists|duplicate/i, "هذا البريد الإلكتروني أو رقم الهاتف مسجل بالفعل."],
  [/invalid or expired/i, "رمز التحقق غير صحيح أو منتهي الصلاحية."],
  [/not confirmed|unconfirmed/i, "لم يتم تأكيد البريد الإلكتروني بعد."],
  [/invalid email or password|login failed|invalid credentials/i, "البريد الإلكتروني أو كلمة المرور غير صحيحة."],
  [/uppercase/i, "يجب أن تحتوي كلمة المرور على حرف إنجليزي كبير واحد على الأقل (A-Z)."],
  [/lowercase/i, "يجب أن تحتوي كلمة المرور على حرف إنجليزي صغير واحد على الأقل (a-z)."],
  [/digit|number/i, "يجب أن تحتوي كلمة المرور على رقم واحد على الأقل (0-9)."],
  [/at least 8|minimum length|too short/i, "يجب أن تتكون كلمة المرور من 8 أحرف على الأقل."],
  [/do not match|must match/i, "كلمة المرور وتأكيد كلمة المرور غير متطابقتين."],
  [/valid e-?mail/i, "يرجى إدخال بريد إلكتروني صحيح."],
  [/6 digits/i, "يجب أن يتكون رمز التحقق من 6 أرقام."],
  [/required/i, "هذا الحقل مطلوب."],
  [/too many|rate limit|wait before/i, "يرجى الانتظار قليلاً قبل إعادة المحاولة."],
  [/locked|suspended|banned/i, "تم إيقاف الحساب مؤقتاً. يرجى التواصل مع الدعم الفني."],
  [/could not generate/i, "تعذر إنشاء رمز التحقق حالياً. يرجى المحاولة مرة أخرى."],
];

function containsArabic(text: string): boolean {
  return /[\u0600-\u06FF]/.test(text);
}

export function translateBackendMessageToArabic(
  raw: string | undefined,
  fallback: string,
): string {
  const detail = raw?.trim();
  if (!detail) {
    return fallback;
  }
  for (const [pattern, arabic] of ENGLISH_ERROR_TRANSLATIONS) {
    if (pattern.test(detail)) {
      return arabic;
    }
  }
  // Never expose raw English backend strings in the Arabic UI
  if (!containsArabic(detail)) {
    return fallback;
  }
  return detail;
}

function getBackendDetailOrFallback(
  error: ApiClientError,
  title: string,
  fallback: string,
): string {
  const translated = translateBackendMessageToArabic(error.message, fallback);
  if (translated === title) {
    return fallback;
  }
  return translated;
}

/**
 * Maps Backend ProblemDetails / ValidationProblemDetails and ApiClientError codes
 * to user-friendly Arabic alerts matching the approved error states.
 */
export function mapAuthErrorToAlert(error: unknown): MappedAuthError {
  if (error instanceof ApiClientError) {
    switch (error.code) {
      case "INVALID_CREDENTIALS": {
        const title = "بيانات الدخول غير صحيحة";
        return {
          variant: "error",
          title,
          description:
            "البريد الإلكتروني أو كلمة المرور غير متطابقة. تأكد من البيانات المدخلة ثم أعد المحاولة.",
          actionType: "retry",
          actionLabel: "إعادة المحاولة",
        };
      }
      case "PHONE_NOT_VERIFIED":
        return {
          variant: "warning",
          title: "البريد الإلكتروني غير مؤكد بعد",
          description:
            "لم يتم إكمال تأكيد البريد الإلكتروني لهذا الحساب. يجب تأكيد البريد قبل تسجيل الدخول.",
          actionType: "verify_email",
          actionLabel: "إرسال رمز التحقق",
        };
      case "OTP_EXPIRED":
        return {
          variant: "error",
          title: "انتهت صلاحية رمز التحقق (OTP)",
          description:
            "انتهت صلاحية الرمز المدخل. اطلب رمزاً جديداً للمتابعة.",
          actionType: "resend_otp",
          actionLabel: "إعادة إرسال الرمز",
        };
      case "OTP_INVALID":
        return {
          variant: "error",
          title: "رمز التحقق غير صحيح أو منتهي الصلاحية",
          description:
            "تأكد من الرمز المكون من 6 أرقام المرسل إلى بريدك الإلكتروني أو اطلب رمزاً جديداً.",
          actionType: "retry",
          actionLabel: "إعادة المحاولة",
        };
      case "RATE_LIMITED":
        return {
          variant: "error",
          title: "تجاوزت الحد المسموح للمحاولات",
          description: error.retryAfterSeconds
            ? `يرجى الانتظار ${error.retryAfterSeconds} ثانية قبل إعادة المحاولة.`
            : "تم إيقاف المحاولات مؤقتاً لحماية حسابك. يمكنك المحاولة لاحقاً.",
        };
      case "ACCOUNT_SUSPENDED":
        return {
          variant: "error",
          title: "تم حظر الحساب من الإدارة",
          description:
            "هذا الحساب موقوف حالياً لمخالفة شروط الاستخدام. تواصل مع الدعم الفني للاستفسار.",
        };
      case "NETWORK_ERROR":
        return {
          variant: "warning",
          icon: "wifi-off",
          title: "انقطاع الاتصال بالشبكة",
          description:
            "تعذر الوصول إلى خادم التحقق. تأكد من اتصالك بالإنترنت ثم أعد المحاولة.",
          actionType: "retry",
          actionLabel: "إعادة المحاولة",
        };
      case "SESSION_EXPIRED":
      case "UNAUTHORIZED":
        return {
          variant: "info",
          title: "انتهت جلسة العمل",
          description:
            "لأسباب أمنية تم تسجيل خروجك. يرجى تسجيل الدخول مرة أخرى.",
          actionType: "login",
          actionLabel: "تسجيل الدخول",
        };
      case "FORBIDDEN": {
        const title = "غير مصرح لك بهذا الإجراء";
        return {
          variant: "error",
          title,
          description: getBackendDetailOrFallback(
            error,
            title,
            "لا يملك هذا الحساب الصلاحية المطلوبة.",
          ),
        };
      }
      case "VALIDATION_ERROR": {
        const title = "تعذر إتمام الطلب";
        return {
          variant: "error",
          title,
          description: getBackendDetailOrFallback(
            error,
            title,
            "يرجى مراجعة البيانات المدخلة والمحاولة مرة أخرى.",
          ),
        };
      }
      default: {
        const title = "تعذر إتمام العملية";
        return {
          variant: "error",
          title,
          description: getBackendDetailOrFallback(
            error,
            title,
            "حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.",
          ),
          actionType: "retry",
          actionLabel: "إعادة المحاولة",
        };
      }
    }
  }

  return {
    variant: "error",
    title: "تعذر إتمام العملية",
    description: "حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.",
    actionType: "retry",
    actionLabel: "إعادة المحاولة",
  };
}
