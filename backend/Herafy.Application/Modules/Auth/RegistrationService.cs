using Herafy.Domain.Enums;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace Herafy.Application.Modules.Auth;

public class RegistrationService(
    UserManager<ApplicationUser> userManager,
    IOtpService otpService,
    IEmailSender emailSender,
    IOptions<OtpOptions> otpOptions) : IRegistrationService
{
    private const string ConfirmationEmailSubject = "كود تأكيد البريد الإلكتروني - هيرافي";

    private readonly OtpOptions _otpOptions = otpOptions.Value;

    public async Task<RegistrationResult> RegisterAsync(RegisterDto dto)
    {
        var normalizedEmail = NormalizeEmail(dto.Email);

        if (!PhoneNumberHelper.TryNormalize(dto.PhoneNumber, out var normalizedPhone))
            return new RegistrationResult(RegistrationStatus.InvalidPhone);

        if (dto.Role is not (Roles.Customer or Roles.Craftsman))
            return new RegistrationResult(RegistrationStatus.InvalidRole);

        var emailUser = await userManager.FindByEmailAsync(normalizedEmail);
        if (emailUser is not null && emailUser.EmailConfirmed)
            return new RegistrationResult(RegistrationStatus.EmailAlreadyExists);

        var phoneUser = await userManager.Users
            .FirstOrDefaultAsync(u => u.PhoneNumber == normalizedPhone);
        if (phoneUser is not null && phoneUser.EmailConfirmed)
            return new RegistrationResult(RegistrationStatus.PhoneAlreadyExists);

        // Replace unconfirmed accounts conflicting on email or phone once their cooldown passes.
        var conflictingUsers = new[] { emailUser, phoneUser }
            .Where(u => u is not null)
            .DistinctBy(u => u!.Id)
            .Cast<ApplicationUser>()
            .ToList();

        foreach (var conflictingUser in conflictingUsers)
        {
            var destination = conflictingUser.Email ?? normalizedEmail;
            var remainingSeconds = await otpService.GetCooldownRemainingSecondsAsync(
                destination,
                OtpPurpose.EmailConfirmation);

            if (remainingSeconds > 0)
            {
                return new RegistrationResult(
                    RegistrationStatus.CooldownActive,
                    RetryAfterSeconds: remainingSeconds);
            }
        }

        foreach (var conflictingUser in conflictingUsers)
        {
            // Remove OTP rows first because Otp -> User uses Restrict delete behavior.
            await otpService.DeleteByUserIdAsync(conflictingUser.Id);
            var deleteResult = await userManager.DeleteAsync(conflictingUser);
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
            UserName = normalizedEmail,
            Email = normalizedEmail,
            EmailConfirmed = false,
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

        var issueResult = await otpService.IssueAsync(
            user.Id,
            normalizedEmail,
            OtpPurpose.EmailConfirmation);

        await SendConfirmationEmailAsync(user.FullName, normalizedEmail, issueResult.Code!);

        return new RegistrationResult(
            RegistrationStatus.Success,
            new RegisterResponseDto(
                "Registration successful. Please confirm your email with the verification code sent.",
                normalizedEmail));
    }

    public async Task<ConfirmEmailResult> ConfirmEmailAsync(ConfirmEmailDto dto)
    {
        var normalizedEmail = NormalizeEmail(dto.Email);
        var user = await userManager.FindByEmailAsync(normalizedEmail);

        if (user is null || user.EmailConfirmed)
            return new ConfirmEmailResult(ConfirmEmailStatus.InvalidOrExpired);

        var otpStatus = await otpService.VerifyAsync(
            normalizedEmail,
            dto.Code,
            OtpPurpose.EmailConfirmation);

        switch (otpStatus)
        {
            case OtpVerifyStatus.TooManyAttempts:
                return new ConfirmEmailResult(ConfirmEmailStatus.TooManyAttempts);

            case OtpVerifyStatus.Invalid:
            case OtpVerifyStatus.Expired:
                return new ConfirmEmailResult(ConfirmEmailStatus.InvalidOrExpired);

            case OtpVerifyStatus.Success:
                user.EmailConfirmed = true;
                var updateResult = await userManager.UpdateAsync(user);
                if (!updateResult.Succeeded)
                {
                    return new ConfirmEmailResult(
                        ConfirmEmailStatus.IdentityFailed,
                        Errors: updateResult.Errors);
                }

                return new ConfirmEmailResult(
                    ConfirmEmailStatus.Success,
                    new ConfirmEmailResponseDto("Email confirmed successfully."));

            default:
                return new ConfirmEmailResult(ConfirmEmailStatus.InvalidOrExpired);
        }
    }

    public async Task<ResendConfirmationResult> ResendConfirmationAsync(ResendConfirmationDto dto)
    {
        var normalizedEmail = NormalizeEmail(dto.Email);
        var user = await userManager.FindByEmailAsync(normalizedEmail);

        if (user is null || user.EmailConfirmed)
            return new ResendConfirmationResult(ResendConfirmationStatus.NoPendingAccount);

        var issueResult = await otpService.IssueAsync(
            user.Id,
            normalizedEmail,
            OtpPurpose.EmailConfirmation);

        if (issueResult.Status == OtpIssueStatus.TooSoon)
        {
            return new ResendConfirmationResult(
                ResendConfirmationStatus.CooldownActive,
                RetryAfterSeconds: issueResult.RetryAfterSeconds);
        }

        await SendConfirmationEmailAsync(user.FullName, normalizedEmail, issueResult.Code!);

        return new ResendConfirmationResult(
            ResendConfirmationStatus.Success,
            new ResendConfirmationResponseDto("Confirmation code sent.", normalizedEmail));
    }

    private Task SendConfirmationEmailAsync(string fullName, string toEmail, string code)
    {
        var body =
            $"أهلاً {fullName}،\n\n" +
            $"كود تأكيد البريد الإلكتروني الخاص بحسابك في هيرافي هو: {code}\n" +
            $"هذا الكود صالح لمدة {_otpOptions.ExpiryMinutes} دقائق.\n\n" +
            "إذا لم تقم بإنشاء حساب، يمكنك تجاهل هذه الرسالة.";

        return emailSender.SendAsync(toEmail, ConfirmationEmailSubject, body);
    }

    private static string NormalizeEmail(string email) => email.Trim().ToLowerInvariant();
}
