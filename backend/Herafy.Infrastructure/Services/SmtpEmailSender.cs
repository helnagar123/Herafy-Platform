using System.Net;
using System.Net.Mail;
using Microsoft.Extensions.Logging;

namespace Herafy.Infrastructure.Services;

public class SmtpEmailSender(
    IOptions<EmailSettings> emailSettings,
    ILogger<SmtpEmailSender> logger) : IEmailSender
{
    private readonly EmailSettings _settings = emailSettings.Value;

    public async Task SendAsync(string toEmail, string subject, string body, string? plainTextBody = null)
    {
        var fromAddress = string.IsNullOrWhiteSpace(_settings.FromEmail)
            ? _settings.Username
            : _settings.FromEmail;

        using var message = new MailMessage
        {
            From = new MailAddress(fromAddress, _settings.FromName, Encoding.UTF8),
            Subject = subject,
            SubjectEncoding = Encoding.UTF8,
            Body = body,
            BodyEncoding = Encoding.UTF8,
            IsBodyHtml = true
        };
        message.To.Add(new MailAddress(toEmail));

        using var client = new SmtpClient(_settings.Host, _settings.Port)
        {
            EnableSsl = _settings.EnableSsl,
            Credentials = new NetworkCredential(_settings.Username, _settings.Password)
        };

        try
        {
            await client.SendMailAsync(message);
            logger.LogInformation("Email sent to {ToEmail} via {Host}.", toEmail, _settings.Host);
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Failed to send email to {ToEmail} via {Host}.", toEmail, _settings.Host);
            throw;
        }
    }
}

