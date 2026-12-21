using Herafy.Domain.Enums;

namespace Herafy.Application.Modules.Auth;

public enum OtpIssueStatus
{
    Issued,
    TooSoon
}

public record OtpIssueResult(
    OtpIssueStatus Status,
    string? Code = null,
    int RetryAfterSeconds = 0);

public enum OtpVerifyStatus
{
    Success,
    Invalid,
    Expired,
    TooManyAttempts
}

public interface IOtpService
{
    Task<OtpIssueResult> IssueAsync(string userId, string destination, OtpPurpose purpose);
    Task<OtpVerifyStatus> CheckAsync(string destination, string code, OtpPurpose purpose);
    Task<OtpVerifyStatus> VerifyAsync(string destination, string code, OtpPurpose purpose);
    Task<int> GetCooldownRemainingSecondsAsync(string destination, OtpPurpose purpose);
    Task DeleteByUserIdAsync(string userId);
}
