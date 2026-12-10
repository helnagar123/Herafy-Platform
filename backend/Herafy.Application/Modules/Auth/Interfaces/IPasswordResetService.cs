using Herafy.Application.Common.Models;
using Herafy.Application.Modules.Auth.DTOs;

namespace Herafy.Application.Modules.Auth.Interfaces;

public interface IPasswordResetService
{
    Task<Result<bool>> ForgotPasswordAsync(
        ForgotPasswordDto request,
        CancellationToken cancellationToken = default);

    Task<Result<bool>> ResetPasswordAsync(
        ResetPasswordDto request,
        CancellationToken cancellationToken = default);
}