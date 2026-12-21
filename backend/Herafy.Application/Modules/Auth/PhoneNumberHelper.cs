namespace Herafy.Application.Modules.Auth;

public static class PhoneNumberHelper
{
    /// <summary>
    /// Normalizes Egyptian mobile numbers (01XXXXXXXXX, +201XXXXXXXXX, 00201XXXXXXXXX, 201XXXXXXXXX)
    /// into +201XXXXXXXXX format. Valid prefixes: 010, 011, 012, 015.
    /// </summary>
    public static bool TryNormalize(string? input, out string normalized)
    {
        normalized = string.Empty;

        if (string.IsNullOrWhiteSpace(input))
            return false;

        var cleaned = input.Trim().Replace(" ", string.Empty).Replace("-", string.Empty);

        string tail;
        if (cleaned.StartsWith("+20", StringComparison.Ordinal))
            tail = cleaned[3..];
        else if (cleaned.StartsWith("0020", StringComparison.Ordinal))
            tail = cleaned[4..];
        else if (cleaned.StartsWith("20", StringComparison.Ordinal))
            tail = cleaned[2..];
        else if (cleaned.StartsWith('0'))
            tail = cleaned[1..];
        else
            return false;

        // Tail must be 10 digits starting with 10, 11, 12, or 15
        if (tail.Length != 10 || tail[0] != '1')
            return false;

        if (tail[1] is not ('0' or '1' or '2' or '5'))
            return false;

        foreach (var ch in tail)
        {
            if (!char.IsAsciiDigit(ch))
                return false;
        }

        normalized = $"+20{tail}";
        return true;
    }
}

