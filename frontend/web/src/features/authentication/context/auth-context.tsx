"use client";

import * as React from "react";
import { useQueryClient } from "@tanstack/react-query";
import { configureApiClientAuth } from "@/lib/api/api-client";
import type { UserRole } from "@/types/common.types";
import { authService } from "../services/auth.service";
import {
  sessionStorageAdapter,
  type StoredAuthSession,
} from "../services/session-storage";
import type { AuthStatus, AuthUser, JwtTokens } from "../types/auth.types";

interface AuthContextValue {
  status: AuthStatus;
  user: AuthUser | null;
  role: UserRole | null;
  isAuthenticated: boolean;
  setAuthenticatedSession: (params: {
    user: AuthUser;
    tokens: JwtTokens;
    rememberMe?: boolean;
  }) => void;
  clearSession: () => void;
  logout: () => Promise<void>;
}

const AuthContext = React.createContext<AuthContextValue | null>(null);

const SERVER_SNAPSHOT: StoredAuthSession | null = null;
function getServerSnapshot(): StoredAuthSession | null {
  return SERVER_SNAPSHOT;
}

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const queryClient = useQueryClient();
  const isHydrated = React.useSyncExternalStore(
    () => () => {},
    () => true,
    () => false,
  );
  const storedSession = React.useSyncExternalStore(
    sessionStorageAdapter.subscribe,
    () => sessionStorageAdapter.get(),
    getServerSnapshot,
  );

  const user = isHydrated ? (storedSession?.user ?? null) : null;
  const status: AuthStatus = !isHydrated
    ? "loading"
    : user
      ? "authenticated"
      : "unauthenticated";

  const clearSession = React.useCallback(() => {
    sessionStorageAdapter.clear();
    queryClient.clear();
  }, [queryClient]);

  const setAuthenticatedSession = React.useCallback(
    ({
      user: nextUser,
      tokens,
      rememberMe = false,
    }: {
      user: AuthUser;
      tokens: JwtTokens;
      rememberMe?: boolean;
    }) => {
      sessionStorageAdapter.set({
        user: nextUser,
        tokens,
        rememberMe,
      });
    },
    [],
  );

  React.useEffect(() => {
    configureApiClientAuth({
      getAccessToken: () => sessionStorageAdapter.get()?.tokens.accessToken ?? null,
      onUnauthorized: clearSession,
    });
  }, [clearSession]);

  // Verify stored JWT against Backend /api/auth/me once on mount
  React.useEffect(() => {
    if (!isHydrated) return;
    const existing = sessionStorageAdapter.get();
    if (!existing) return;

    let cancelled = false;
    authService
      .getCurrentUser()
      .then((verifiedUser) => {
        if (cancelled) return;
        sessionStorageAdapter.set({
          ...existing,
          user: verifiedUser,
        });
      })
      .catch(() => {
        // 401 triggers onUnauthorized -> clearSession via apiClient
      });

    return () => {
      cancelled = true;
    };
  }, [isHydrated]);

  const logout = React.useCallback(async () => {
    // Backend uses stateless JWT Bearer tokens (no /logout endpoint).
    clearSession();
  }, [clearSession]);

  const value = React.useMemo<AuthContextValue>(
    () => ({
      status,
      user,
      role: user?.role ?? null,
      isAuthenticated: status === "authenticated" && user !== null,
      setAuthenticatedSession,
      clearSession,
      logout,
    }),
    [status, user, setAuthenticatedSession, clearSession, logout],
  );

  return <AuthContext value={value}>{children}</AuthContext>;
}

export function useAuth(): AuthContextValue {
  const ctx = React.useContext(AuthContext);
  if (!ctx) {
    throw new Error("useAuth must be used within an AuthProvider");
  }
  return ctx;
}
