using System.Security.Cryptography;
using Herafy.Application.Common.Interfaces;
using Herafy.Application.Modules.Auth;
using Herafy.Infrastructure.Persistence;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.Options;

namespace Herafy.Infrastructure.Services;

public class OtpService(
    ApplicationDbContext dbContext,
    IPasswordHasher<ApplicationUser> passwordHasher,
    ISmsSender smsSender,
    IOptions<OtpOptions> otpOptions) : IOtpService
{
    private const string OtpMessageTemplate = "Herafy verification code: {0} (valid for {1} minutes)";

    private readonly OtpOptions _options = otpOptions.Value;

    public async Task<OtpSendResult> SendAsync(string userId, string phoneNumber, OtpPurpose purpose)
    {
        var now = DateTime.UtcNow;
        var remainingSeconds = await GetCooldownRemainingAsync(phoneNumber, purpose, now);
        if (remainingSeconds > 0)
            return new OtpSendResult(OtpSendStatus.TooSoon, remainingSeconds);

        var activeOtps = await dbContext.Otps
            .Where(o => o.PhoneNumber == phoneNumber && o.Purpose == purpose && o.UsedAt == null)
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
            PhoneNumber = phoneNumber,
            CodeHash = codeHash,
            Purpose = purpose,
            ExpiresAt = now.AddMinutes(_options.ExpiryMinutes),
            FailedAttempts = 0,
            CreatedAt = now
        };

        dbContext.Otps.Add(otp);
        await dbContext.SaveChangesAsync();

        var message = string.Format(OtpMessageTemplate, code, _options.ExpiryMinutes);
        await smsSender.SendAsync(phoneNumber, message);

        return new OtpSendResult(OtpSendStatus.Sent);
    }

    public async Task<OtpVerifyStatus> VerifyAsync(string phoneNumber, string code, OtpPurpose purpose)
    {
        var otp = await dbContext.Otps
            .Where(o => o.PhoneNumber == phoneNumber && o.Purpose == purpose && o.UsedAt == null)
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

        otp.UsedAt = now;
        await dbContext.SaveChangesAsync();
        return OtpVerifyStatus.Success;
    }

    public Task<int> GetCooldownRemainingSecondsAsync(string phoneNumber, OtpPurpose purpose)
        => GetCooldownRemainingAsync(phoneNumber, purpose, DateTime.UtcNow);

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

    private async Task<int> GetCooldownRemainingAsync(string phoneNumber, OtpPurpose purpose, DateTime now)
    {
        var latestCreatedAt = await dbContext.Otps
            .Where(o => o.PhoneNumber == phoneNumber && o.Purpose == purpose)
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

