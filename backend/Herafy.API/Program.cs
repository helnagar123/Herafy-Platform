using Herafy.API.Swagger;
using Herafy.Application.Common.Interfaces;
using Herafy.Infrastructure;
using Herafy.Infrastructure.Identity;

namespace Herafy.API
{
    public class Program
    {
        public static async Task Main(string[] args)
        {
            var builder = WebApplication.CreateBuilder(args);

            // Add services to the container.

            builder.Services.AddInfrastructure(builder.Configuration);
            builder.Services.AddRegistrationServices(builder.Configuration, builder.Environment);

            builder.Services.AddCors(options =>
            {
                options.AddPolicy("WebFrontend", policy =>
                {
                    policy
                        .WithOrigins("http://localhost:3000", "http://127.0.0.1:3000")
                        .AllowAnyHeader()
                        .AllowAnyMethod()
                        .WithExposedHeaders("Retry-After");
                });
            });

            builder.Services.AddControllers();
            // Learn more about configuring OpenAPI at https://aka.ms/aspnet/openapi
            builder.Services.AddOpenApi(options =>
                options.AddDocumentTransformer<BearerSecuritySchemeTransformer>());

            var app = builder.Build();

            await IdentitySeeder.SeedAsync(app.Services);

            using (var scope = app.Services.CreateScope())
            {
                var emailSender = scope.ServiceProvider.GetRequiredService<IEmailSender>();
                app.Logger.LogInformation(
                    "Email sender active: {EmailSender} (Environment: {Environment})",
                    emailSender.GetType().Name,
                    app.Environment.EnvironmentName);
            }

            // Configure the HTTP request pipeline.
            if (app.Environment.IsDevelopment())
            {
                app.MapOpenApi();
                app.UseSwaggerUI(options =>
                {
                    options.SwaggerEndpoint("/openapi/v1.json", "Herafy API v1");
                });
            }

            app.UseHttpsRedirection();

            app.UseCors("WebFrontend");

            app.UseAuthentication();

            app.UseAuthorization();

            app.MapControllers();

            app.Run();
        }
    }
}