using Herafy.Application.Modules.Auth;
using Microsoft.AspNetCore.Identity;

namespace Herafy.API.Controllers;

[ApiController]
[Route("api/auth")]
[AllowAnonymous]
public class RegistrationController(IRegistrationService registrationService) : ControllerBase
{
    /// <summary>
    /// Registers a new Customer or Craftsman account and sends an email confirmation code.
    /// </summary>
    [HttpPost("register")]
    [ProducesResponseType(typeof(RegisterResponseDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status409Conflict)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status429TooManyRequests)]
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
                detail: "Role must be Customer or Craftsman."),
            RegistrationStatus.EmailAlreadyExists => Problem(
                statusCode: StatusCodes.Status409Conflict,
                title: "Email already exists",
                detail: "An account with this email address already exists."),
            RegistrationStatus.PhoneAlreadyExists => Problem(
                statusCode: StatusCodes.Status409Conflict,
                title: "Phone number already exists",
                detail: "An account with this phone number already exists."),
            RegistrationStatus.CooldownActive => CooldownProblem(
                result.RetryAfterSeconds,
                $"Please wait {result.RetryAfterSeconds} seconds before trying again."),
            RegistrationStatus.IdentityFailed => IdentityValidationProblem(result.Errors),
            _ => Problem(statusCode: StatusCodes.Status500InternalServerError)
        };
    }

    /// <summary>
    /// Confirms a registered account's email address using the 6-digit verification code.
    /// </summary>
    [HttpPost("confirm-email")]
    [ProducesResponseType(typeof(ConfirmEmailResponseDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status429TooManyRequests)]
    public async Task<IActionResult> ConfirmEmail([FromBody] ConfirmEmailDto dto)
    {
        var result = await registrationService.ConfirmEmailAsync(dto);

        return result.Status switch
        {
            ConfirmEmailStatus.Success => Ok(result.Response),
            ConfirmEmailStatus.InvalidOrExpired => Problem(
                statusCode: StatusCodes.Status400BadRequest,
                title: "Invalid or expired code",
                detail: "Invalid or expired code."),
            ConfirmEmailStatus.TooManyAttempts => Problem(
                statusCode: StatusCodes.Status429TooManyRequests,
                title: "Too many failed attempts",
                detail: "Too many failed confirmation attempts. Please request a new code."),
            ConfirmEmailStatus.IdentityFailed => IdentityValidationProblem(result.Errors),
            _ => Problem(statusCode: StatusCodes.Status500InternalServerError)
        };
    }

    /// <summary>
    /// Resends the email confirmation code for an unconfirmed account.
    /// </summary>
    [HttpPost("resend-confirmation")]
    [ProducesResponseType(typeof(ResendConfirmationResponseDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status429TooManyRequests)]
    public async Task<IActionResult> ResendConfirmation([FromBody] ResendConfirmationDto dto)
    {
        var result = await registrationService.ResendConfirmationAsync(dto);

        return result.Status switch
        {
            ResendConfirmationStatus.Success => Ok(result.Response),
            ResendConfirmationStatus.NoPendingAccount => Problem(
                statusCode: StatusCodes.Status400BadRequest,
                title: "No pending account",
                detail: "No pending unconfirmed account was found for this email address."),
            ResendConfirmationStatus.CooldownActive => CooldownProblem(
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
