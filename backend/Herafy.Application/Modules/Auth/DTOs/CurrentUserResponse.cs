namespace Herafy.Application.Modules.Auth.DTOs;

public record CurrentUserResponse(
    string UserId,
    string FullName,
    string Email,
    IReadOnlyList<string> Roles);