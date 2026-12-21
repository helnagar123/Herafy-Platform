import { APP_CONFIG } from "@/config/app.config";
import {
  ApiClientError,
  type ApiFieldErrors,
  type ApiRequestOptions,
  type AuthErrorCode,
} from "@/types/api.types";

interface ApiClientAuthHooks {
  getAccessToken: () => string | null;
  onUnauthorized?: () => void;
}

let authHooks: ApiClientAuthHooks = {
  getAccessToken: () => null,
};

export function configureApiClientAuth(hooks: ApiClientAuthHooks): void {
  authHooks = hooks;
}

function buildUrl(path: string): string {
  if (/^https?:\/\//i.test(path)) {
    return path;
  }
  const base = APP_CONFIG.apiBaseUrl.replace(/\/+$/, "");
  const normalizedPath = path.startsWith("/") ? path : `/${path}`;
  return base ? `${base}${normalizedPath}` : normalizedPath;
}

function mapProblemToErrorCode(
  status: number,
  title?: string,
  detail?: string,
  rawCode?: string,
): AuthErrorCode {
  const normalized = rawCode?.toUpperCase();
  if (normalized) {
    switch (normalized) {
      case "INVALID_CREDENTIALS":
      case "PHONE_NOT_VERIFIED":
      case "OTP_EXPIRED":
      case "OTP_INVALID":
      case "RATE_LIMITED":
      case "ACCOUNT_SUSPENDED":
      case "SESSION_EXPIRED":
      case "VALIDATION_ERROR":
        return normalized;
    }
  }

  const combined = `${title ?? ""} ${detail ?? ""}`.toLowerCase();

  if (status === 401) {
    if (combined.includes("not confirmed")) {
      return "PHONE_NOT_VERIFIED";
    }
    if (combined.includes("invalid email or password") || combined.includes("login failed")) {
      return "INVALID_CREDENTIALS";
    }
    return "UNAUTHORIZED";
  }
  if (status === 403) return "FORBIDDEN";
  if (status === 429) return "RATE_LIMITED";
  if (status === 400 || status === 409 || status === 422) {
    if (combined.includes("invalid or expired")) {
      return "OTP_INVALID";
    }
    return "VALIDATION_ERROR";
  }

  return "UNKNOWN_ERROR";
}

async function parseErrorResponse(response: Response): Promise<ApiClientError> {
  let payload: Record<string, unknown> | null = null;
  try {
    const contentType = response.headers.get("content-type") ?? "";
    if (contentType.includes("json")) {
      payload = (await response.json()) as Record<string, unknown>;
    }
  } catch {
    payload = null;
  }

  const title = typeof payload?.title === "string" ? payload.title : undefined;
  const detail = typeof payload?.detail === "string" ? payload.detail : undefined;
  const rawMessage =
    detail ??
    (typeof payload?.message === "string" ? payload.message : undefined) ??
    title ??
    "حدث خطأ غير متوقع أثناء الاتصال بالخادم.";

  const rawCode = typeof payload?.code === "string" ? payload.code : undefined;
  const fieldErrors =
    payload?.errors && typeof payload.errors === "object"
      ? (payload.errors as ApiFieldErrors)
      : undefined;

  const retryHeader = response.headers.get("Retry-After");
  const parsedRetry = retryHeader ? Number(retryHeader) : NaN;
  const retryAfterSeconds = Number.isFinite(parsedRetry)
    ? parsedRetry
    : typeof payload?.retryAfterSeconds === "number"
      ? payload.retryAfterSeconds
      : undefined;

  return new ApiClientError({
    message: rawMessage,
    status: response.status,
    code: mapProblemToErrorCode(response.status, title, detail, rawCode),
    fieldErrors,
    retryAfterSeconds,
  });
}

async function executeRequest<T>(
  path: string,
  options: ApiRequestOptions = {},
): Promise<T> {
  const {
    body,
    headers,
    skipAuth = false,
    timeoutMs = APP_CONFIG.requestTimeoutMs,
    ...rest
  } = options;

  const controller = new AbortController();
  const timeoutId = setTimeout(() => controller.abort(), timeoutMs);

  const requestHeaders = new Headers(headers);
  if (body !== undefined && !requestHeaders.has("Content-Type")) {
    requestHeaders.set("Content-Type", "application/json");
  }
  if (!requestHeaders.has("Accept")) {
    requestHeaders.set("Accept", "application/json");
  }

  if (!skipAuth) {
    const token = authHooks.getAccessToken();
    if (token && !requestHeaders.has("Authorization")) {
      requestHeaders.set("Authorization", `Bearer ${token}`);
    }
  }

  let response: Response;
  try {
    response = await fetch(buildUrl(path), {
      ...rest,
      headers: requestHeaders,
      body: body !== undefined ? JSON.stringify(body) : undefined,
      signal: rest.signal ?? controller.signal,
    });
  } catch (error) {
    clearTimeout(timeoutId);
    const isAbort = error instanceof DOMException && error.name === "AbortError";
    throw new ApiClientError({
      message: isAbort
        ? "انتهت مهلة الاتصال بالخادم. يرجى المحاولة مرة أخرى."
        : "تعذر الوصول إلى خادم التحقق. تأكد من اتصالك بالإنترنت ثم أعد المحاولة.",
      status: 0,
      code: "NETWORK_ERROR",
    });
  } finally {
    clearTimeout(timeoutId);
  }

  if (!response.ok) {
    const apiError = await parseErrorResponse(response);
    if (response.status === 401 && !skipAuth) {
      authHooks.onUnauthorized?.();
    }
    throw apiError;
  }

  if (response.status === 204) {
    return undefined as T;
  }

  const contentType = response.headers.get("content-type") ?? "";
  if (!contentType.includes("json")) {
    return undefined as T;
  }

  return (await response.json()) as T;
}

export const apiClient = {
  get: <T>(path: string, options?: ApiRequestOptions) =>
    executeRequest<T>(path, { ...options, method: "GET" }),
  post: <T>(path: string, body?: unknown, options?: ApiRequestOptions) =>
    executeRequest<T>(path, { ...options, method: "POST", body }),
  put: <T>(path: string, body?: unknown, options?: ApiRequestOptions) =>
    executeRequest<T>(path, { ...options, method: "PUT", body }),
  patch: <T>(path: string, body?: unknown, options?: ApiRequestOptions) =>
    executeRequest<T>(path, { ...options, method: "PATCH", body }),
  delete: <T>(path: string, options?: ApiRequestOptions) =>
    executeRequest<T>(path, { ...options, method: "DELETE" }),
};
