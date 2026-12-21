namespace Herafy.Application.Modules.Auth.DTOs;

public record RegisterResponseDto(string Message, string Email);

public record ConfirmEmailResponseDto(string Message);

public record ResendConfirmationResponseDto(string Message, string Email);
