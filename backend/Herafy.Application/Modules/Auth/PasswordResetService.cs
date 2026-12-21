
using Herafy.Application.Common.Templates;
using Herafy.Domain.Enums;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.Options;

namespace Herafy.Application.Modules.Auth;

public class PasswordResetService : IPasswordResetService
{
    private readonly UserManager<ApplicationUser> _userManager;
    private readonly IOtpService _otpService;
    private readonly IEmailSender _emailSender;
    private readonly OtpOptions _otpOptions;

    public PasswordResetService(
        UserManager<ApplicationUser> userManager,
        IOtpService otpService,
        IEmailSender emailSender,
        IOptions<OtpOptions> otpOptions)
    {
        _userManager = userManager;
        _otpService = otpService;
        _emailSender = emailSender;
        _otpOptions = otpOptions.Value;
    }

    public async Task<Result<bool>> ForgotPasswordAsync(
        ForgotPasswordDto request,
        CancellationToken cancellationToken = default)
    {
        var email = request.Email.Trim().ToLowerInvariant();

        var user = await _userManager.FindByEmailAsync(email);

        // Return the same response if the account does not exist
        // or the email is not confirmed.
        if (user == null || !user.EmailConfirmed)
            return Result<bool>.Success(true);

        var otpResult = await _otpService.IssueAsync(
            user.Id,
            email,
            OtpPurpose.PasswordReset);

        // Do not reveal whether the user is still in cooldown.
        if (otpResult.Status == OtpIssueStatus.TooSoon)
            return Result<bool>.Success(true);

        if (string.IsNullOrWhiteSpace(otpResult.Code))
            return Result<bool>.Failure("Could not generate password reset code.");

        var expiryMinutes = _otpOptions.ExpiryMinutes;

        var htmlBody = EmailTemplates.BuildPasswordResetOtpHtml(
            user.FullName,
            otpResult.Code,
            expiryMinutes);

        var plainTextBody = EmailTemplates.BuildPasswordResetOtpPlainText(
            otpResult.Code,
            expiryMinutes);

        await _emailSender.SendAsync(
            email,
            EmailTemplates.PasswordResetSubject,
            htmlBody,
            plainTextBody);

        return Result<bool>.Success(true);
    }

    public async Task<VerifyResetCodeStatus> VerifyResetCodeAsync(
        VerifyResetCodeDto request,
        CancellationToken cancellationToken = default)
    {
        var email = request.Email.Trim().ToLowerInvariant();

        var user = await _userManager.FindByEmailAsync(email);

        if (user == null || !user.EmailConfirmed)
            return VerifyResetCodeStatus.InvalidOrExpired;

        var status = await _otpService.CheckAsync(
            email,
            request.Code,
            OtpPurpose.PasswordReset);

        return status switch
        {
            OtpVerifyStatus.Success => VerifyResetCodeStatus.Success,
            OtpVerifyStatus.TooManyAttempts => VerifyResetCodeStatus.TooManyAttempts,
            _ => VerifyResetCodeStatus.InvalidOrExpired
        };
    }

    public async Task<Result<bool>> ResetPasswordAsync(
        ResetPasswordDto request,
        CancellationToken cancellationToken = default)
    {
        var email = request.Email.Trim().ToLowerInvariant();

        var user = await _userManager.FindByEmailAsync(email);

        if (user == null || !user.EmailConfirmed)
            return Result<bool>.Failure("Invalid email or reset code.");

        var checkStatus = await _otpService.CheckAsync(
            email,
            request.Code,
            OtpPurpose.PasswordReset);

        if (checkStatus == OtpVerifyStatus.TooManyAttempts)
            return Result<bool>.Failure("Too many failed attempts. Please request a new reset code.");

        if (checkStatus != OtpVerifyStatus.Success)
            return Result<bool>.Failure("Invalid or expired reset code.");

        var resetToken = await _userManager.GeneratePasswordResetTokenAsync(user);

        var resetResult = await _userManager.ResetPasswordAsync(
            user,
            resetToken,
            request.NewPassword);

        if (!resetResult.Succeeded)
        {
            var errors = string.Join(
                "; ",
                resetResult.Errors.Select(error => error.Description));

            return Result<bool>.Failure(errors);
        }

        // Consume the single-use OTP only after Identity successfully updates the password.
        await _otpService.VerifyAsync(
            email,
            request.Code,
            OtpPurpose.PasswordReset);

        return Result<bool>.Success(true);
    }
}
