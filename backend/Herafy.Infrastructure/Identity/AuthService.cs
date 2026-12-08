namespace Herafy.Infrastructure.Identity;

public sealed class AuthService : IAuthService
{
    private const string InvalidCredentialsMessage = "Invalid email or password.";

    private readonly UserManager<ApplicationUser> _userManager;
    private readonly IJwtTokenGenerator _jwtTokenGenerator;

    public AuthService(
        UserManager<ApplicationUser> userManager,
        IJwtTokenGenerator jwtTokenGenerator)
    {
        _userManager = userManager;
        _jwtTokenGenerator = jwtTokenGenerator;
    }

    public async Task<Result<AuthResponse>> LoginAsync(
        LoginRequest request,
        CancellationToken cancellationToken = default)
    {
        var user = await _userManager.FindByEmailAsync(request.Email);

        // Same message for unknown email and wrong password to avoid account enumeration.
        if (user is null || !await _userManager.CheckPasswordAsync(user, request.Password))
        {
            return Result<AuthResponse>.Failure(InvalidCredentialsMessage);
        }

        var roles = (await _userManager.GetRolesAsync(user)).ToList();
        var (token, expiresAt) = _jwtTokenGenerator.GenerateToken(user, roles);

        var response = new AuthResponse(
            token,
            expiresAt,
            user.Id,
            user.FullName,
            user.Email ?? request.Email,
            roles);

        return Result<AuthResponse>.Success(response);
    }
}