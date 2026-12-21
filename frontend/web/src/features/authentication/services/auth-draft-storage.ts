"use client";

import type { UserRole } from "@/types/common.types";

const DRAFT_STORAGE_KEY = "herafy_auth_draft_v1";

export interface RegisterDraft {
  role: Extract<UserRole, "Client" | "ServiceProvider">;
  fullName: string;
  email: string;
  phoneNumber: string;
}

export interface LoginDraft {
  email: string;
  rememberMe: boolean;
}

interface StoredAuthDraft {
  register?: Partial<RegisterDraft>;
  login?: Partial<LoginDraft>;
  forgotEmail?: string;
}

// In-memory password buffer only (never written to sessionStorage/localStorage).
// Allows preserving password fields when stepping back within the same SPA session.
const inMemoryPasswords = {
  registerPassword: "",
  registerConfirmPassword: "",
  loginPassword: "",
  resetNewPassword: "",
  resetConfirmPassword: "",
};

function readStoredDraft(): StoredAuthDraft {
  if (typeof window === "undefined") return {};
  try {
    const raw = window.sessionStorage.getItem(DRAFT_STORAGE_KEY);
    if (!raw) return {};
    const parsed = JSON.parse(raw) as StoredAuthDraft;
    return parsed && typeof parsed === "object" ? parsed : {};
  } catch {
    return {};
  }
}

function writeStoredDraft(next: StoredAuthDraft): void {
  if (typeof window === "undefined") return;
  try {
    window.sessionStorage.setItem(DRAFT_STORAGE_KEY, JSON.stringify(next));
  } catch {
    // Ignore storage quota errors
  }
}

export const authDraftStorage = {
  getRegisterDraft(): RegisterDraft & { password: string; confirmPassword: string } {
    const stored = readStoredDraft().register ?? {};
    return {
      role: stored.role === "ServiceProvider" ? "ServiceProvider" : "Client",
      fullName: stored.fullName ?? "",
      email: stored.email ?? "",
      phoneNumber: stored.phoneNumber ?? "",
      password: inMemoryPasswords.registerPassword,
      confirmPassword: inMemoryPasswords.registerConfirmPassword,
    };
  },

  saveRegisterDraft(
    values: Partial<RegisterDraft> & {
      password?: string;
      confirmPassword?: string;
    },
  ): void {
    const current = readStoredDraft();
    writeStoredDraft({
      ...current,
      register: {
        ...current.register,
        ...(values.role !== undefined ? { role: values.role } : {}),
        ...(values.fullName !== undefined ? { fullName: values.fullName } : {}),
        ...(values.email !== undefined ? { email: values.email } : {}),
        ...(values.phoneNumber !== undefined
          ? { phoneNumber: values.phoneNumber }
          : {}),
      },
    });
    if (values.password !== undefined) {
      inMemoryPasswords.registerPassword = values.password;
    }
    if (values.confirmPassword !== undefined) {
      inMemoryPasswords.registerConfirmPassword = values.confirmPassword;
    }
  },

  clearRegisterDraft(): void {
    const current = readStoredDraft();
    const { register: _removed, ...rest } = current;
    void _removed;
    writeStoredDraft(rest);
    inMemoryPasswords.registerPassword = "";
    inMemoryPasswords.registerConfirmPassword = "";
  },

  getLoginDraft(): LoginDraft & { password: string } {
    const stored = readStoredDraft().login ?? {};
    return {
      email: stored.email ?? "",
      rememberMe: stored.rememberMe ?? true,
      password: inMemoryPasswords.loginPassword,
    };
  },

  saveLoginDraft(values: Partial<LoginDraft> & { password?: string }): void {
    const current = readStoredDraft();
    writeStoredDraft({
      ...current,
      login: {
        ...current.login,
        ...(values.email !== undefined ? { email: values.email } : {}),
        ...(values.rememberMe !== undefined
          ? { rememberMe: values.rememberMe }
          : {}),
      },
    });
    if (values.password !== undefined) {
      inMemoryPasswords.loginPassword = values.password;
    }
  },

  clearLoginDraft(): void {
    const current = readStoredDraft();
    const { login: _removed, ...rest } = current;
    void _removed;
    writeStoredDraft(rest);
    inMemoryPasswords.loginPassword = "";
  },

  getForgotDraft(): {
    email: string;
    newPassword: string;
    confirmNewPassword: string;
  } {
    const stored = readStoredDraft();
    return {
      email: stored.forgotEmail ?? "",
      newPassword: inMemoryPasswords.resetNewPassword,
      confirmNewPassword: inMemoryPasswords.resetConfirmPassword,
    };
  },

  saveForgotDraft(values: {
    email?: string;
    newPassword?: string;
    confirmNewPassword?: string;
  }): void {
    const current = readStoredDraft();
    if (values.email !== undefined) {
      writeStoredDraft({
        ...current,
        forgotEmail: values.email,
      });
    }
    if (values.newPassword !== undefined) {
      inMemoryPasswords.resetNewPassword = values.newPassword;
    }
    if (values.confirmNewPassword !== undefined) {
      inMemoryPasswords.resetConfirmPassword = values.confirmNewPassword;
    }
  },

  clearForgotDraft(): void {
    const current = readStoredDraft();
    const { forgotEmail: _removed, ...rest } = current;
    void _removed;
    writeStoredDraft(rest);
    inMemoryPasswords.resetNewPassword = "";
    inMemoryPasswords.resetConfirmPassword = "";
  },

  clearAll(): void {
    writeStoredDraft({});
    inMemoryPasswords.registerPassword = "";
    inMemoryPasswords.registerConfirmPassword = "";
    inMemoryPasswords.loginPassword = "";
    inMemoryPasswords.resetNewPassword = "";
    inMemoryPasswords.resetConfirmPassword = "";
  },
};
