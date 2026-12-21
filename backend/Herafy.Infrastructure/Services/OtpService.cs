using System.Security.Cryptography;
using Herafy.Application.Modules.Auth;
using Herafy.Infrastructure.Persistence;

namespace Herafy.Infrastructure.Services;

public class OtpService(
    ApplicationDbContext dbContext,
    IPasswordHasher<ApplicationUser> passwordHasher,
    IOptions<OtpOptions> otpOptions) : IOtpService
{
    private readonly OtpOptions _options = otpOptions.Value;

    public async Task<OtpIssueResult> IssueAsync(string userId, string destination, OtpPurpose purpose)
    {
        var now = DateTime.UtcNow;
        var remainingSeconds = await GetCooldownRemainingAsync(destination, purpose, now);
        if (remainingSeconds > 0)
            return new OtpIssueResult(OtpIssueStatus.TooSoon, RetryAfterSeconds: remainingSeconds);

        var activeOtps = await dbContext.Otps
            .Where(o => o.Destination == destination && o.Purpose == purpose && o.UsedAt == null)
            .ToListAsync();

        foreach (var activeOtp in activeOtps)
        {
            activeOtp.UsedAt = now;
        }

        var code = RandomNumberGenerator.GetInt32(0, 1_000_000).ToString("D6");
        var codeHash = passwordHasher.HashPassword(new ApplicationUser { Id = userId }, code);

        var otp = new Otp
        {
            UserId = userId,
            Destination = destination,
            CodeHash = codeHash,
            Purpose = purpose,
            ExpiresAt = now.AddMinutes(_options.ExpiryMinutes),
            FailedAttempts = 0,
            CreatedAt = now
        };

        dbContext.Otps.Add(otp);
        await dbContext.SaveChangesAsync();

        return new OtpIssueResult(OtpIssueStatus.Issued, Code: code);
    }

    public Task<OtpVerifyStatus> CheckAsync(string destination, string code, OtpPurpose purpose)
        => EvaluateAsync(destination, code, purpose, consumeOnSuccess: false);

    public Task<OtpVerifyStatus> VerifyAsync(string destination, string code, OtpPurpose purpose)
        => EvaluateAsync(destination, code, purpose, consumeOnSuccess: true);

    private async Task<OtpVerifyStatus> EvaluateAsync(
        string destination,
        string code,
        OtpPurpose purpose,
        bool consumeOnSuccess)
    {
        var otp = await dbContext.Otps
            .Where(o => o.Destination == destination && o.Purpose == purpose && o.UsedAt == null)
            .OrderByDescending(o => o.CreatedAt)
            .ThenByDescending(o => o.Id)
            .FirstOrDefaultAsync();

        if (otp is null)
            return OtpVerifyStatus.Invalid;

        if (otp.FailedAttempts >= _options.MaxFailedAttempts)
            return OtpVerifyStatus.TooManyAttempts;

        var now = DateTime.UtcNow;
        if (otp.ExpiresAt <= now)
            return OtpVerifyStatus.Expired;

        var result = passwordHasher.VerifyHashedPassword(
            new ApplicationUser { Id = otp.UserId },
            otp.CodeHash,
            code);

        if (result == PasswordVerificationResult.Failed)
        {
            otp.FailedAttempts++;
            await dbContext.SaveChangesAsync();
            return OtpVerifyStatus.Invalid;
        }

        if (consumeOnSuccess)
        {
            otp.UsedAt = now;
            await dbContext.SaveChangesAsync();
        }

        return OtpVerifyStatus.Success;
    }

    public Task<int> GetCooldownRemainingSecondsAsync(string destination, OtpPurpose purpose)
        => GetCooldownRemainingAsync(destination, purpose, DateTime.UtcNow);

    public async Task DeleteByUserIdAsync(string userId)
    {
        var otps = await dbContext.Otps
            .Where(o => o.UserId == userId)
            .ToListAsync();

        if (otps.Count == 0)
            return;

        dbContext.Otps.RemoveRange(otps);
        await dbContext.SaveChangesAsync();
    }

    private async Task<int> GetCooldownRemainingAsync(string destination, OtpPurpose purpose, DateTime now)
    {
        var latestCreatedAt = await dbContext.Otps
            .Where(o => o.Destination == destination && o.Purpose == purpose)
            .OrderByDescending(o => o.CreatedAt)
            .ThenByDescending(o => o.Id)
            .Select(o => (DateTime?)o.CreatedAt)
            .FirstOrDefaultAsync();

        if (latestCreatedAt is null)
            return 0;

        var elapsedSeconds = (now - latestCreatedAt.Value).TotalSeconds;
        if (elapsedSeconds >= _options.ResendCooldownSeconds)
            return 0;

        return Math.Max(1, (int)Math.Ceiling(_options.ResendCooldownSeconds - elapsedSeconds));
    }
}
