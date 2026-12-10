import type { FormAlertProps } from "@/components/shared/form-alert";
import { ApiClientError } from "@/types/api.types";

export interface MappedAuthError {
  variant: FormAlertProps["variant"];
  icon?: FormAlertProps["icon"];
  title: string;
  description: string;
  actionType?: "retry" | "verify_phone" | "resend_otp" | "login";
  actionLabel?: string;
}

/**
 * Maps API errors to the 7 approved Arabic Authentication Error States (Image 7),
 * preserving truthful Backend messages when specific details are provided.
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
            error.message && error.message !== title
              ? error.message
              : "رقم الهاتف أو كلمة المرور غير متطابقة. تأكد من إدخال رقم الهاتف المصري المسجل (11 رقماً).",
          actionType: "retry",
          actionLabel: "إعادة المحاولة",
        };
      }
      case "PHONE_NOT_VERIFIED":
        return {
          variant: "warning",
          title: "رقم الهاتف غير موثق بعد",
          description:
            error.message ||
            "لم يتم إكمال تأكيد رمز التحقق SMS لهذا الرقم. يجب تأكيد الهاتف قبل الدخول.",
          actionType: "verify_phone",
          actionLabel: "إرسال رمز التحقق",
        };
      case "OTP_EXPIRED":
        return {
          variant: "error",
          title: "انتهت صلاحية رمز التحقق (OTP)",
          description:
            error.message ||
            "انتهت صلاحية الرمز المدخل. اطلب رمزاً جديداً للمتابعة.",
          actionType: "resend_otp",
          actionLabel: "إعادة إرسال الرمز",
        };
      case "OTP_INVALID":
        return {
          variant: "error",
          title: "رمز التحقق غير صحيح",
          description:
            error.message ||
            "الرمز الذي أدخلته غير مطابق. تأكد من آخر رسالة نصية وحاول مرة أخرى.",
          actionType: "retry",
          actionLabel: "إعادة المحاولة",
        };
      case "RATE_LIMITED":
        return {
          variant: "error",
          title: "تجاوزت الحد المسموح للمحاولات",
          description:
            error.message ||
            "تم إيقاف المحاولات مؤقتاً لحماية حسابك. يمكنك المحاولة لاحقاً أو استعادة كلمة المرور.",
        };
      case "ACCOUNT_SUSPENDED":
        return {
          variant: "error",
          title: "تم حظر الحساب من الإدارة",
          description:
            error.message ||
            "هذا الحساب موقوف حالياً لمخالفة شروط الاستخدام. تواصل مع الدعم الفني للاستفسار.",
        };
      case "NETWORK_ERROR":
        return {
          variant: "warning",
          icon: "wifi-off",
          title: "انقطاع الاتصال بالشبكة",
          description:
            error.message ||
            "تعذر الوصول إلى خادم التحقق. تأكد من اتصالك بالإنترنت ثم أعد المحاولة.",
          actionType: "retry",
          actionLabel: "إعادة المحاولة",
        };
      case "SESSION_EXPIRED":
      case "UNAUTHORIZED":
        return {
          variant: "info",
          title: "انتهت جلسة العمل (Session Expired)",
          description:
            error.message ||
            "لأسباب أمنية تم تسجيل خروجك بعد فترة عدم نشاط. يرجى تسجيل الدخول مرة أخرى.",
          actionType: "login",
          actionLabel: "تسجيل الدخول",
        };
      default:
        return {
          variant: "error",
          title: "تعذر إتمام العملية",
          description:
            error.message || "حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.",
          actionType: "retry",
          actionLabel: "إعادة المحاولة",
        };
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
