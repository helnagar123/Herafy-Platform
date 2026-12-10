using Microsoft.Extensions.Logging;

namespace Herafy.Infrastructure.Services;

public class ConsoleEmailSender(ILogger<ConsoleEmailSender> logger) : IEmailSender
{
    public Task SendAsync(string toEmail, string subject, string body, string? plainTextBody = null)
    {
        var content = !string.IsNullOrWhiteSpace(plainTextBody)
            ? plainTextBody
            : LooksLikeHtml(body)
                ? "[HTML email body omitted]"
                : body;

        logger.LogInformation(
            "Email to {ToEmail} | Subject: {Subject} | {Content}",
            toEmail,
            subject,
            content);

        return Task.CompletedTask;
    }

    private static bool LooksLikeHtml(string value)
        => value.Contains("<!DOCTYPE html", StringComparison.OrdinalIgnoreCase)
           || value.Contains("<html", StringComparison.OrdinalIgnoreCase);
}

