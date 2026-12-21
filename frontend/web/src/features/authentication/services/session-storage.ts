import { APP_CONFIG } from "@/config/app.config";
import type { UserRole } from "@/types/common.types";
import type { AuthUser, JwtTokens } from "../types/auth.types";

const SESSION_STORAGE_KEY = "herafy.auth.session";

export interface StoredAuthSession {
  tokens: JwtTokens;
  user: AuthUser;
  rememberMe: boolean;
}

let inMemorySession: StoredAuthSession | null = null;
const listeners = new Set<() => void>();

function notifyListeners(): void {
  listeners.forEach((listener) => listener());
}

function isBrowser(): boolean {
  return typeof window !== "undefined";
}

function setRoleCookie(role: UserRole | null, rememberMe = false): void {
  if (typeof document === "undefined") return;

  if (!role) {
    document.cookie = `${APP_CONFIG.sessionCookieName}=; Path=/; Max-Age=0; SameSite=Lax`;
    return;
  }

  const maxAgeAttr = rememberMe ? "; Max-Age=2592000" : "";
  document.cookie = `${APP_CONFIG.sessionCookieName}=${encodeURIComponent(role)}; Path=/${maxAgeAttr}; SameSite=Lax`;
}

export const sessionStorageAdapter = {
  get(): StoredAuthSession | null {
    if (inMemorySession) {
      return inMemorySession;
    }
    if (!isBrowser()) {
      return null;
    }

    const raw =
      window.localStorage.getItem(SESSION_STORAGE_KEY) ??
      window.sessionStorage.getItem(SESSION_STORAGE_KEY);
    if (!raw) {
      return null;
    }

    try {
      const parsed = JSON.parse(raw) as StoredAuthSession;
      if (!parsed?.tokens?.accessToken || !parsed?.user?.role) {
        return null;
      }
      inMemorySession = parsed;
      return parsed;
    } catch {
      return null;
    }
  },

  set(session: StoredAuthSession): void {
    inMemorySession = session;
    setRoleCookie(session.user.role, session.rememberMe);

    if (isBrowser()) {
      const serialized = JSON.stringify(session);
      if (session.rememberMe) {
        window.localStorage.setItem(SESSION_STORAGE_KEY, serialized);
        window.sessionStorage.removeItem(SESSION_STORAGE_KEY);
      } else {
        window.sessionStorage.setItem(SESSION_STORAGE_KEY, serialized);
        window.localStorage.removeItem(SESSION_STORAGE_KEY);
      }
    }

    notifyListeners();
  },

  updateTokens(tokens: JwtTokens): void {
    const current = this.get();
    if (!current) return;
    this.set({
      ...current,
      tokens: {
        ...current.tokens,
        ...tokens,
      },
    });
  },

  clear(): void {
    inMemorySession = null;
    setRoleCookie(null);

    if (isBrowser()) {
      window.localStorage.removeItem(SESSION_STORAGE_KEY);
      window.sessionStorage.removeItem(SESSION_STORAGE_KEY);
    }

    notifyListeners();
  },

  subscribe(listener: () => void): () => void {
    listeners.add(listener);
    return () => {
      listeners.delete(listener);
    };
  },
};
