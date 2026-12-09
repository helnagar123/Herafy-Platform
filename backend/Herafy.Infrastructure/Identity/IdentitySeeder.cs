using Herafy.Application.Modules.Auth;
using Herafy.Domain.Constants;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace Herafy.Infrastructure.Identity;

public static class IdentitySeeder
{
    public static async Task SeedAsync(IServiceProvider serviceProvider)
    {
        using var scope = serviceProvider.CreateScope();
        var roleManager = scope.ServiceProvider.GetRequiredService<RoleManager<IdentityRole>>();
        var userManager = scope.ServiceProvider.GetRequiredService<UserManager<ApplicationUser>>();
        var configuration = scope.ServiceProvider.GetRequiredService<IConfiguration>();

        string[] roles = [AppRoles.Client, AppRoles.Provider, AppRoles.Admin];
        foreach (var role in roles)
        {
            if (!await roleManager.RoleExistsAsync(role))
            {
                await roleManager.CreateAsync(new IdentityRole(role));
            }
        }

        var seedAdminSection = configuration.GetSection("SeedAdmin");
        if (!seedAdminSection.Exists())
            return;

        var rawPhone = seedAdminSection["PhoneNumber"];
        var password = seedAdminSection["Password"];
        var fullName = seedAdminSection["FullName"];

        if (string.IsNullOrWhiteSpace(rawPhone)
            || string.IsNullOrWhiteSpace(password)
            || string.IsNullOrWhiteSpace(fullName)
            || !PhoneNumberHelper.TryNormalize(rawPhone, out var normalizedPhone))
        {
            return;
        }

        var existingAdmin = await userManager.Users
            .FirstOrDefaultAsync(u => u.PhoneNumber == normalizedPhone);

        if (existingAdmin is not null)
            return;

        var admin = new ApplicationUser
        {
            FullName = fullName.Trim(),
            UserName = normalizedPhone,
            PhoneNumber = normalizedPhone,
            PhoneNumberConfirmed = true,
            CreatedAt = DateTime.UtcNow
        };

        var createResult = await userManager.CreateAsync(admin, password);
        if (createResult.Succeeded)
        {
            await userManager.AddToRoleAsync(admin, AppRoles.Admin);
        }
    }
}

