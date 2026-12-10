/**
 * Shared API envelope and error normalization types.
 * Exact Backend error schema details remain coordinated with the Backend team.
 */

export type AuthErrorCode =
  | "INVALID_CREDENTIALS"
  | "PHONE_NOT_VERIFIED"
  | "OTP_EXPIRED"
  | "OTP_INVALID"
  | "RATE_LIMITED"
  | "ACCOUNT_SUSPENDED"
  | "SESSION_EXPIRED"
  | "NETWORK_ERROR"
  | "VALIDATION_ERROR"
  | "UNAUTHORIZED"
  | "FORBIDDEN"
  | "UNKNOWN_ERROR";

export interface ApiFieldErrors {
  [field: string]: string[] | string;
}

export class ApiClientError extends Error {
  readonly status: number;
  readonly code: AuthErrorCode;
  readonly fieldErrors?: ApiFieldErrors;
  readonly retryAfterSeconds?: number;

  constructor(params: {
    message: string;
    status: number;
    code?: AuthErrorCode;
    fieldErrors?: ApiFieldErrors;
    retryAfterSeconds?: number;
  }) {
    super(params.message);
    this.name = "ApiClientError";
    this.status = params.status;
    this.code = params.code ?? "UNKNOWN_ERROR";
    this.fieldErrors = params.fieldErrors;
    this.retryAfterSeconds = params.retryAfterSeconds;
  }
}

export interface ApiRequestOptions extends Omit<RequestInit, "body"> {
  body?: unknown;
  skipAuth?: boolean;
  timeoutMs?: number;
}
