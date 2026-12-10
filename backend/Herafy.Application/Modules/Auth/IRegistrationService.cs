using Microsoft.AspNetCore.Identity;

namespace Herafy.Application.Modules.Auth;

public enum RegistrationStatus
{
    Success,
    InvalidPhone,
    InvalidRole,
    EmailAlreadyExists,
    PhoneAlreadyExists,
    CooldownActive,
    IdentityFailed
}

public record RegistrationResult(
    RegistrationStatus Status,
    RegisterResponseDto? Response = null,
    int RetryAfterSeconds = 0,
    IEnumerable<IdentityError>? Errors = null);

public enum ConfirmEmailStatus
{
    Success,
    InvalidOrExpired,
    TooManyAttempts,
    IdentityFailed
}

public record ConfirmEmailResult(
    ConfirmEmailStatus Status,
    ConfirmEmailResponseDto? Response = null,
    IEnumerable<IdentityError>? Errors = null);

public enum ResendConfirmationStatus
{
    Success,
    NoPendingAccount,
    CooldownActive
}

public record ResendConfirmationResult(
    ResendConfirmationStatus Status,
    ResendConfirmationResponseDto? Response = null,
    int RetryAfterSeconds = 0);

public interface IRegistrationService
{
    Task<RegistrationResult> RegisterAsync(RegisterDto dto);
    Task<ConfirmEmailResult> ConfirmEmailAsync(ConfirmEmailDto dto);
    Task<ResendConfirmationResult> ResendConfirmationAsync(ResendConfirmationDto dto);
}
