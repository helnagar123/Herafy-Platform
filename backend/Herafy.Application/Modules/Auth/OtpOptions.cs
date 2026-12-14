namespace Herafy.Application.Modules.Auth;

public class OtpOptions
{
    public const string SectionName = "Otp";

    public int CodeLength { get; set; } = 6;
    public int ExpiryMinutes { get; set; } = 5;
    public int MaxFailedAttempts { get; set; } = 5;
    public int ResendCooldownSeconds { get; set; } = 60;
}

