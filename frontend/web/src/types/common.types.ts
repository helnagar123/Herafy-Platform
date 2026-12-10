/**
 * Shared domain enums and cross-feature types.
 * Aligned with HERAFY_WEB_ARCHITECTURE_DESIGN.md and Backend Enums.cs.
 */

/**
 * Top-level mutually exclusive account roles.
 * A user cannot hold Client and ServiceProvider simultaneously.
 */
export type UserRole = "Client" | "ServiceProvider" | "Administrator";

/**
 * Service provider subtypes from Backend Herafy.Domain.Enums.ProviderType.
 * These are subtypes, never top-level account roles.
 */
export type ProviderType = "Craftsman" | "Company";

export interface SelectOption<T extends string = string> {
  label: string;
  value: T;
  description?: string;
}
