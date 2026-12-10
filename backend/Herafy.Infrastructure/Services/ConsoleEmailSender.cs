using Microsoft.Extensions.Logging;

namespace Herafy.Infrastructure.Services;

public class ConsoleEmailSender(ILogger<ConsoleEmailSender> logger) : IEmailSender
{
    public Task SendAsync(string toEmail, string subject, string body)
    {
        logger.LogInformation(
            "Email to {ToEmail} | Subject: {Subject}\n{Body}",
            toEmail,
            subject,
            body);

        return Task.CompletedTask;
    }
}

