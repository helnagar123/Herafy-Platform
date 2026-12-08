using Herafy.Application.Common.Interfaces;
using Herafy.Application.Modules.Auth;
using Herafy.Infrastructure.Persistence;
using Herafy.Infrastructure.Services;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace Herafy.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        var connectionString = configuration.GetConnectionString("DefaultConnection")
            ?? throw new InvalidOperationException("Connection string 'DefaultConnection' was not found.");

        services.AddDbContext<ApplicationDbContext>(options =>
            options.UseSqlServer(connectionString));

        // Roles live in AspNetRoles / AspNetUserRoles (no Role column on ApplicationUser)
        services.AddIdentityCore<ApplicationUser>(options =>
            {
                // Pending team confirmation
                options.Password.RequiredLength = 8;
                options.Password.RequireDigit = true;
                options.Password.RequireLowercase = true;
                options.Password.RequireUppercase = false;
                options.Password.RequireNonAlphanumeric = false;
            })
            .AddRoles<IdentityRole>()
            .AddEntityFrameworkStores<ApplicationDbContext>();

        return services;
    }

    public static IServiceCollection AddRegistrationServices(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        services.Configure<OtpOptions>(configuration.GetSection(OtpOptions.SectionName));
        services.AddScoped<ISmsSender, ConsoleSmsSender>();
        services.AddScoped<IOtpService, OtpService>();
        services.AddScoped<IRegistrationService, RegistrationService>();

        return services;
    }
}
