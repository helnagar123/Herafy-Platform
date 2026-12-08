namespace Herafy.Application.Modules.Auth.DTOs;

public record AuthResponse(
    string Token,
    DateTime ExpiresAt,
    string UserId,
    string FullName,
    string Email,
    IReadOnlyList<string> Roles);