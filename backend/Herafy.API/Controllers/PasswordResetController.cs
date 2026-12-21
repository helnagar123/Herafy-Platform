using Herafy.Application.Modules.Auth.DTOs;
using Herafy.Application.Modules.Auth.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Herafy.API.Controllers;

[ApiController]
[Route("api/auth")]
public class PasswordResetController : ControllerBase
{
    private readonly IPasswordResetService _passwordResetService;

    public PasswordResetController(IPasswordResetService passwordResetService)
    {
        _passwordResetService = passwordResetService;
    }

    /// <summary>
    /// Initiates a password reset request for a user.
    /// </summary>
    [HttpPost("forgot-password")]
    [AllowAnonymous]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> ForgotPassword(
        [FromBody] ForgotPasswordDto request,
        CancellationToken cancellationToken)
    {
        var result = await _passwordResetService.ForgotPasswordAsync(
            request,
            cancellationToken);

        if (!result.IsSuccess)
        {
            return BadRequest(new ProblemDetails
            {
                Status = StatusCodes.Status400BadRequest,
                Title = "Password reset request failed",
                Detail = result.Error
            });
        }

        return Ok(new
        {
            Message = "If the account exists, the password reset request has been received."
        });
    }

    /// <summary>
    /// Verifies a password reset OTP code without consuming it, allowing clients
    /// to validate the code before presenting the new-password step.
    /// </summary>
    [HttpPost("verify-reset-code")]
    [AllowAnonymous]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status429TooManyRequests)]
    public async Task<IActionResult> VerifyResetCode(
        [FromBody] VerifyResetCodeDto request,
        CancellationToken cancellationToken)
    {
        var status = await _passwordResetService.VerifyResetCodeAsync(
            request,
            cancellationToken);

        return status switch
        {
            VerifyResetCodeStatus.Success => Ok(new
            {
                Message = "Reset code is valid."
            }),
            VerifyResetCodeStatus.TooManyAttempts => Problem(
                statusCode: StatusCodes.Status429TooManyRequests,
                title: "Too many failed attempts",
                detail: "Too many failed attempts. Please request a new reset code."),
            _ => Problem(
                statusCode: StatusCodes.Status400BadRequest,
                title: "Invalid or expired reset code",
                detail: "Invalid or expired reset code.")
        };
    }

    /// <summary>
    /// Resets a user's password using a valid reset token.
    /// </summary>
    [HttpPost("reset-password")]
    [AllowAnonymous]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status429TooManyRequests)]
    public async Task<IActionResult> ResetPassword(
        [FromBody] ResetPasswordDto request,
        CancellationToken cancellationToken)
    {
        var result = await _passwordResetService.ResetPasswordAsync(
            request,
            cancellationToken);

        if (!result.IsSuccess)
        {
            if (result.Error?.Contains("Too many failed attempts", StringComparison.OrdinalIgnoreCase) == true)
            {
                return Problem(
                    statusCode: StatusCodes.Status429TooManyRequests,
                    title: "Too many failed attempts",
                    detail: result.Error);
            }

            return BadRequest(new ProblemDetails
            {
                Status = StatusCodes.Status400BadRequest,
                Title = "Password reset failed",
                Detail = result.Error
            });
        }

        return Ok(new
        {
            Message = "Password has been reset successfully."
        });
    }
}