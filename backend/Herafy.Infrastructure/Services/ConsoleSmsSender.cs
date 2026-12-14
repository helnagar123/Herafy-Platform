using Herafy.Application.Common.Interfaces;
using Microsoft.Extensions.Logging;

namespace Herafy.Infrastructure.Services;

public class ConsoleSmsSender(ILogger<ConsoleSmsSender> logger) : ISmsSender
{
    private const string LogTemplate = "To {PhoneNumber}: {Message}";

    public Task SendAsync(string phoneNumber, string message)
    {
        logger.LogInformation(LogTemplate, phoneNumber, message);
        return Task.CompletedTask;
    }
}

