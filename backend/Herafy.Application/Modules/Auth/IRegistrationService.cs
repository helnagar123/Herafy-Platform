using Herafy.Application.Modules.Auth.Dtos;
using Microsoft.AspNetCore.Identity;

namespace Herafy.Application.Modules.Auth;

public enum RegistrationStatus
{
    Success,
    InvalidPhone,
    InvalidRole,
    AlreadyConfirmed,
    CooldownActive,
    IdentityFailed
}

public record RegistrationResult(
    RegistrationStatus Status,
    RegisterResponseDto? Response = null,
    int RetryAfterSeconds = 0,
    IEnumerable<IdentityError>? Errors = null);

public enum VerifyRegistrationStatus
{
    Success,
    InvalidPhone,
    InvalidOrExpired,
    TooManyAttempts,
    IdentityFailed
}

public record VerifyRegistrationResult(
    VerifyRegistrationStatus Status,
    VerifyOtpResponseDto? Response = null,
    IEnumerable<IdentityError>? Errors = null);

public enum ResendRegistrationStatus
{
    Success,
    InvalidPhone,
    NoPendingAccount,
    CooldownActive
}

public record ResendRegistrationResult(
    ResendRegistrationStatus Status,
    ResendOtpResponseDto? Response = null,
    int RetryAfterSeconds = 0);

public interface IRegistrationService
{
    Task<RegistrationResult> RegisterAsync(RegisterDto dto);
    Task<VerifyRegistrationResult> VerifyAsync(VerifyOtpDto dto);
    Task<ResendRegistrationResult> ResendAsync(ResendOtpDto dto);
}

