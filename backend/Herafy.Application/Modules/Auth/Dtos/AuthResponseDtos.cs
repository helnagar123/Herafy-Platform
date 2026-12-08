namespace Herafy.Application.Modules.Auth.Dtos;

public record RegisterResponseDto(string Message, string PhoneNumber);

public record VerifyOtpResponseDto(string Message);

public record ResendOtpResponseDto(string Message, string PhoneNumber);

