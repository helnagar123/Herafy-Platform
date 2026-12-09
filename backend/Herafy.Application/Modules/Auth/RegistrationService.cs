using Herafy.Application.Modules.Auth.Dtos;
using Herafy.Domain.Constants;
using Herafy.Domain.Entities.Auth;
using Herafy.Domain.Enums;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

namespace Herafy.Application.Modules.Auth;

public class RegistrationService(
    UserManager<ApplicationUser> userManager,
    IOtpService otpService) : IRegistrationService
{
    public async Task<RegistrationResult> RegisterAsync(RegisterDto dto)
    {
        if (!PhoneNumberHelper.TryNormalize(dto.PhoneNumber, out var normalizedPhone))
            return new RegistrationResult(RegistrationStatus.InvalidPhone);

        if (dto.Role is not (AppRoles.Client or AppRoles.Provider))
            return new RegistrationResult(RegistrationStatus.InvalidRole);

        var existingUser = await userManager.Users
            .FirstOrDefaultAsync(u => u.PhoneNumber == normalizedPhone);

        if (existingUser is not null)
        {
            if (existingUser.PhoneNumberConfirmed)
                return new RegistrationResult(RegistrationStatus.AlreadyConfirmed);

            var remainingSeconds = await otpService.GetCooldownRemainingSecondsAsync(
                normalizedPhone,
                OtpPurpose.Registration);

            if (remainingSeconds > 0)
            {
                return new RegistrationResult(
                    RegistrationStatus.CooldownActive,
                    RetryAfterSeconds: remainingSeconds);
            }

            // Remove unconfirmed user's OTP rows first because Otp -> User uses Restrict delete behavior.
            await otpService.DeleteByUserIdAsync(existingUser.Id);
            var deleteResult = await userManager.DeleteAsync(existingUser);
            if (!deleteResult.Succeeded)
            {
                return new RegistrationResult(
                    RegistrationStatus.IdentityFailed,
                    Errors: deleteResult.Errors);
            }
        }

        var user = new ApplicationUser
        {
            FullName = dto.FullName.Trim(),
            UserName = normalizedPhone,
            PhoneNumber = normalizedPhone,
            PhoneNumberConfirmed = false,
            CreatedAt = DateTime.UtcNow
        };

        var createResult = await userManager.CreateAsync(user, dto.Password);
        if (!createResult.Succeeded)
        {
            return new RegistrationResult(
                RegistrationStatus.IdentityFailed,
                Errors: createResult.Errors);
        }

        var roleResult = await userManager.AddToRoleAsync(user, dto.Role);
        if (!roleResult.Succeeded)
        {
            await userManager.DeleteAsync(user);
            return new RegistrationResult(
                RegistrationStatus.IdentityFailed,
                Errors: roleResult.Errors);
        }

        await otpService.SendAsync(user.Id, normalizedPhone, OtpPurpose.Registration);

        return new RegistrationResult(
            RegistrationStatus.Success,
            new RegisterResponseDto(
                "Registration successful. Please verify your phone number with the OTP sent.",
                normalizedPhone));
    }

    public async Task<VerifyRegistrationResult> VerifyAsync(VerifyOtpDto dto)
    {
        if (!PhoneNumberHelper.TryNormalize(dto.PhoneNumber, out var normalizedPhone))
            return new VerifyRegistrationResult(VerifyRegistrationStatus.InvalidPhone);

        var user = await userManager.Users
            .FirstOrDefaultAsync(u => u.PhoneNumber == normalizedPhone);

        if (user is null || user.PhoneNumberConfirmed)
            return new VerifyRegistrationResult(VerifyRegistrationStatus.InvalidOrExpired);

        var otpStatus = await otpService.VerifyAsync(
            normalizedPhone,
            dto.Code,
            OtpPurpose.Registration);

        switch (otpStatus)
        {
            case OtpVerifyStatus.TooManyAttempts:
                return new VerifyRegistrationResult(VerifyRegistrationStatus.TooManyAttempts);

            case OtpVerifyStatus.Invalid:
            case OtpVerifyStatus.Expired:
                return new VerifyRegistrationResult(VerifyRegistrationStatus.InvalidOrExpired);

            case OtpVerifyStatus.Success:
                user.PhoneNumberConfirmed = true;
                var updateResult = await userManager.UpdateAsync(user);
                if (!updateResult.Succeeded)
                {
                    return new VerifyRegistrationResult(
                        VerifyRegistrationStatus.IdentityFailed,
                        Errors: updateResult.Errors);
                }

                return new VerifyRegistrationResult(
                    VerifyRegistrationStatus.Success,
                    new VerifyOtpResponseDto("Phone number verified successfully."));

            default:
                return new VerifyRegistrationResult(VerifyRegistrationStatus.InvalidOrExpired);
        }
    }

    public async Task<ResendRegistrationResult> ResendAsync(ResendOtpDto dto)
    {
        if (!PhoneNumberHelper.TryNormalize(dto.PhoneNumber, out var normalizedPhone))
            return new ResendRegistrationResult(ResendRegistrationStatus.InvalidPhone);

        var user = await userManager.Users
            .FirstOrDefaultAsync(u => u.PhoneNumber == normalizedPhone);

        if (user is null || user.PhoneNumberConfirmed)
            return new ResendRegistrationResult(ResendRegistrationStatus.NoPendingAccount);

        var sendResult = await otpService.SendAsync(
            user.Id,
            normalizedPhone,
            OtpPurpose.Registration);

        if (sendResult.Status == OtpSendStatus.TooSoon)
        {
            return new ResendRegistrationResult(
                ResendRegistrationStatus.CooldownActive,
                RetryAfterSeconds: sendResult.RetryAfterSeconds);
        }

        return new ResendRegistrationResult(
            ResendRegistrationStatus.Success,
            new ResendOtpResponseDto("Verification code sent.", normalizedPhone));
    }
}

