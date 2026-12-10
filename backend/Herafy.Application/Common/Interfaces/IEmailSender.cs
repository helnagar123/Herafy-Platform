namespace Herafy.Application.Common.Interfaces;

public interface IEmailSender
{
    Task SendAsync(string toEmail, string subject, string body, string? plainTextBody = null);
}

