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

  const refreshSession = React.useCallback(async (): Promise<string | null> => {
    const existing = sessionStorageAdapter.get();
    if (!existing) {
      return null;
    }

    const refreshed = await authService.refresh(existing.tokens.refreshToken);
    if (!refreshed?.accessToken) {
      return null;
    }

    sessionStorageAdapter.updateTokens(refreshed);
    return refreshed.accessToken;
  }, []);

  React.useEffect(() => {
    configureApiClientAuth({
      getAccessToken: () => sessionStorageAdapter.get()?.tokens.accessToken ?? null,
      refreshSession,
      onUnauthorized: clearSession,
    });
  }, [refreshSession, clearSession]);

  const logout = React.useCallback(async () => {
    try {
      if (sessionStorageAdapter.get()) {
        await authService.logout();
      }
    } catch {
      // Clear local session regardless of network outcome so user is never trapped.
    } finally {
      clearSession();
    }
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
