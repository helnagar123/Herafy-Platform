using Herafy.Domain.Enums;

namespace Herafy.Application.Modules.Auth;

public enum OtpSendStatus
{
    Sent,
    TooSoon
}

public record OtpSendResult(OtpSendStatus Status, int RetryAfterSeconds = 0);

public enum OtpVerifyStatus
{
    Success,
    Invalid,
    Expired,
    TooManyAttempts
}

public interface IOtpService
{
    Task<OtpSendResult> SendAsync(string userId, string phoneNumber, OtpPurpose purpose);
    Task<OtpVerifyStatus> VerifyAsync(string phoneNumber, string code, OtpPurpose purpose);
    Task<int> GetCooldownRemainingSecondsAsync(string phoneNumber, OtpPurpose purpose);
    Task DeleteByUserIdAsync(string userId);
}

