using Herafy.Application.Modules.Auth;

namespace Herafy.Infrastructure.Identity;

public static class IdentitySeeder
{
    public static async Task SeedAsync(IServiceProvider serviceProvider)
    {
        using var scope = serviceProvider.CreateScope();
        var roleManager = scope.ServiceProvider.GetRequiredService<RoleManager<IdentityRole>>();
        var userManager = scope.ServiceProvider.GetRequiredService<UserManager<ApplicationUser>>();
        var configuration = scope.ServiceProvider.GetRequiredService<IConfiguration>();

        string[] roles = [Roles.Admin, Roles.Customer, Roles.Craftsman];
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

        var rawEmail = seedAdminSection["Email"];
        var password = seedAdminSection["Password"];
        var fullName = seedAdminSection["FullName"];
        var rawPhone = seedAdminSection["PhoneNumber"];

        if (string.IsNullOrWhiteSpace(rawEmail)
            || string.IsNullOrWhiteSpace(password)
            || string.IsNullOrWhiteSpace(fullName))
        {
            return;
        }

        var normalizedEmail = rawEmail.Trim().ToLowerInvariant();
        var existingAdmin = await userManager.FindByEmailAsync(normalizedEmail);
        if (existingAdmin is not null)
            return;

        string? normalizedPhone = null;
        if (!string.IsNullOrWhiteSpace(rawPhone)
            && PhoneNumberHelper.TryNormalize(rawPhone, out var phone))
        {
            normalizedPhone = phone;
        }

        var admin = new ApplicationUser
        {
            FullName = fullName.Trim(),
            UserName = normalizedEmail,
            Email = normalizedEmail,
            EmailConfirmed = true,
            PhoneNumber = normalizedPhone,
            PhoneNumberConfirmed = false,
            CreatedAt = DateTime.UtcNow
        };

        var createResult = await userManager.CreateAsync(admin, password);
        if (createResult.Succeeded)
        {
            await userManager.AddToRoleAsync(admin, Roles.Admin);
        }
    }
}
