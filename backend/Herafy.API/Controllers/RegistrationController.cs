using Herafy.Application.Modules.Auth;
using Herafy.Application.Modules.Auth.Dtos;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;

namespace Herafy.API.Controllers;

[ApiController]
[Route("api/auth")]
public class RegistrationController(IRegistrationService registrationService) : ControllerBase
{
    [HttpPost("register")]
    public async Task<IActionResult> Register([FromBody] RegisterDto dto)
    {
        var result = await registrationService.RegisterAsync(dto);

        return result.Status switch
        {
            RegistrationStatus.Success => Ok(result.Response),
            RegistrationStatus.InvalidPhone => Problem(
                statusCode: StatusCodes.Status400BadRequest,
                title: "Invalid phone number",
                detail: "Please provide a valid Egyptian mobile number."),
            RegistrationStatus.InvalidRole => Problem(
                statusCode: StatusCodes.Status400BadRequest,
                title: "Invalid role",
                detail: "Role must be Client or Provider."),
            RegistrationStatus.AlreadyConfirmed => Problem(
                statusCode: StatusCodes.Status409Conflict,
                title: "Account already exists",
                detail: "An account with this phone number already exists."),
            RegistrationStatus.CooldownActive => CooldownProblem(
                result.RetryAfterSeconds,
                $"Please wait {result.RetryAfterSeconds} seconds before trying again."),
            RegistrationStatus.IdentityFailed => IdentityValidationProblem(result.Errors),
            _ => Problem(statusCode: StatusCodes.Status500InternalServerError)
        };
    }

    [HttpPost("verify-otp")]
    public async Task<IActionResult> VerifyOtp([FromBody] VerifyOtpDto dto)
    {
        var result = await registrationService.VerifyAsync(dto);

        return result.Status switch
        {
            VerifyRegistrationStatus.Success => Ok(result.Response),
            VerifyRegistrationStatus.InvalidPhone => Problem(
                statusCode: StatusCodes.Status400BadRequest,
                title: "Invalid phone number",
                detail: "Please provide a valid Egyptian mobile number."),
            VerifyRegistrationStatus.InvalidOrExpired => Problem(
                statusCode: StatusCodes.Status400BadRequest,
                title: "Invalid or expired code",
                detail: "Invalid or expired code."),
            VerifyRegistrationStatus.TooManyAttempts => Problem(
                statusCode: StatusCodes.Status429TooManyRequests,
                title: "Too many failed attempts",
                detail: "Too many failed verification attempts. Please request a new code."),
            VerifyRegistrationStatus.IdentityFailed => IdentityValidationProblem(result.Errors),
            _ => Problem(statusCode: StatusCodes.Status500InternalServerError)
        };
    }

    [HttpPost("resend-otp")]
    public async Task<IActionResult> ResendOtp([FromBody] ResendOtpDto dto)
    {
        var result = await registrationService.ResendAsync(dto);

        return result.Status switch
        {
            ResendRegistrationStatus.Success => Ok(result.Response),
            ResendRegistrationStatus.InvalidPhone => Problem(
                statusCode: StatusCodes.Status400BadRequest,
                title: "Invalid phone number",
                detail: "Please provide a valid Egyptian mobile number."),
            ResendRegistrationStatus.NoPendingAccount => Problem(
                statusCode: StatusCodes.Status400BadRequest,
                title: "No pending account",
                detail: "No pending unconfirmed account was found for this phone number."),
            ResendRegistrationStatus.CooldownActive => CooldownProblem(
                result.RetryAfterSeconds,
                $"Please wait {result.RetryAfterSeconds} seconds before requesting a new code."),
            _ => Problem(statusCode: StatusCodes.Status500InternalServerError)
        };
    }

    private ObjectResult CooldownProblem(int retryAfterSeconds, string detail)
    {
        Response.Headers.RetryAfter = retryAfterSeconds.ToString();
        return Problem(
            statusCode: StatusCodes.Status429TooManyRequests,
            title: "Too many requests",
            detail: detail);
    }

    private ActionResult IdentityValidationProblem(IEnumerable<IdentityError>? errors)
    {
        if (errors is not null)
        {
            foreach (var error in errors)
            {
                ModelState.AddModelError(error.Code, error.Description);
            }
        }

        return ValidationProblem(ModelState);
    }
}

