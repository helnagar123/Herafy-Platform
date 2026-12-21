
using System.Globalization;
using System.Net;

namespace Herafy.Application.Common.Templates;

public static class EmailTemplates
{
    public const string EmailConfirmationSubject = "رمز التحقق لتأكيد حسابك | HERAFY Verification Code";

    // New: Password Reset Email Subject
    public const string PasswordResetSubject = "رمز إعادة تعيين كلمة المرور | HERAFY Password Reset";

    public static string BuildEmailConfirmationOtpHtml(string? recipientName, string code, int expiryMinutes)
    {
        var safeCode = WebUtility.HtmlEncode(code?.Trim() ?? string.Empty);
        var arabicDuration = WebUtility.HtmlEncode(FormatArabicMinutes(expiryMinutes));
        var englishDuration = WebUtility.HtmlEncode(FormatEnglishMinutes(expiryMinutes));

        var firstName = ExtractFirstName(recipientName);
        var arabicGreeting = string.IsNullOrEmpty(firstName)
            ? "أهلاً بك،"
            : $"أهلاً <bdi dir=\"auto\">{WebUtility.HtmlEncode(firstName)}</bdi>،";

        var preheader = $"رمز التحقق الخاص بك في حِرفي هو {safeCode} • Your HERAFY verification code is {safeCode}";

        return $"""
            <!DOCTYPE html>
            <html lang="ar" xmlns="http://www.w3.org/1999/xhtml">
            <head>
              <meta charset="UTF-8" />
              <meta name="viewport" content="width=device-width, initial-scale=1.0" />
              <meta name="x-apple-disable-message-reformatting" />
              <meta name="color-scheme" content="light" />
              <meta name="supported-color-schemes" content="light" />
              <meta http-equiv="X-UA-Compatible" content="IE=edge" />
              <title>{WebUtility.HtmlEncode(EmailConfirmationSubject)}</title>
            </head>
            <body style="margin:0; padding:0; background-color:#E5E0D8; font-family:'Segoe UI', Tahoma, Arial, sans-serif; color:#23272D; -webkit-text-size-adjust:100%; -ms-text-size-adjust:100%;">
              <!-- Hidden Inbox Preheader -->
              <div style="display:none; font-size:1px; color:#E5E0D8; line-height:1px; max-height:0px; max-width:0px; opacity:0; overflow:hidden; mso-hide:all;">
                {preheader}&#847;&zwnj;&nbsp;&#847;&zwnj;&nbsp;&#847;&zwnj;&nbsp;&#847;&zwnj;&nbsp;&#847;&zwnj;&nbsp;&#847;&zwnj;&nbsp;&#847;&zwnj;&nbsp;&#847;&zwnj;&nbsp;&#847;&zwnj;&nbsp;&#847;&zwnj;&nbsp;&#847;&zwnj;&nbsp;&#847;&zwnj;&nbsp;
              </div>

              <!-- Outer Canvas -->
              <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="width:100%; background-color:#E5E0D8; border-collapse:collapse;">
                <tr>
                  <td align="center" style="padding:28px 14px;">
                    <!-- Main Card Container (600px) -->
                    <table role="presentation" width="600" cellpadding="0" cellspacing="0" border="0" style="width:100%; max-width:600px; background-color:#FAF8F5; border:1px solid #D5CEC2; border-radius:16px; border-collapse:separate; overflow:hidden;">

                      <!-- Full-Width Muted Petrol Brand Header -->
                      <tr>
                        <td style="background-color:#253E47; padding:20px 28px;">
                          <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" dir="rtl" style="width:100%; border-collapse:collapse;">
                            <tr>
                              <!-- Brand Mark & Name (Right) -->
                              <td align="right" valign="middle" style="text-align:right;">
                                <table role="presentation" cellpadding="0" cellspacing="0" border="0" dir="rtl" style="border-collapse:collapse;">
                                  <tr>
                                    <td width="38" height="38" align="center" valign="middle" style="width:38px; height:38px; background-color:#C47A4E; border-radius:10px; font-family:'Segoe UI', Tahoma, Arial, sans-serif; font-size:20px; font-weight:800; color:#FAF8F5; text-align:center; line-height:38px;">
                                      ح
                                    </td>
                                    <td style="width:12px; font-size:0; line-height:0;">&nbsp;</td>
                                    <td valign="middle" style="text-align:right;">
                                      <div style="font-size:19px; font-weight:700; color:#FAF8F5; line-height:1.2;">
                                        حِرفي <span style="color:#8EA3AC; font-weight:400;">|</span> <span dir="ltr" style="font-size:12px; font-weight:700; letter-spacing:2px; color:#E3A882;">HERAFY</span>
                                      </div>
                                      <div style="font-size:11px; color:#B6C5CC; margin-top:2px;">
                                        منصة الصيانة والتشطيبات المنزلية
                                      </div>
                                    </td>
                                  </tr>
                                </table>
                              </td>

                              <!-- Status Pill (Left) -->
                              <td align="left" valign="middle" style="text-align:left; padding-right:12px;">
                                <span dir="ltr" style="display:inline-block; white-space:nowrap; background-color:#1D3139; border:1px solid #3A5763; border-radius:20px; padding:6px 12px; font-size:10px; font-weight:700; letter-spacing:1.2px; color:#D8E2E6; text-transform:uppercase;">
                                  EMAIL VERIFICATION
                                </span>
                              </td>
                            </tr>
                          </table>
                        </td>
                      </tr>

                      <!-- Warm Copper Accent Line -->
                      <tr>
                        <td style="height:3px; line-height:3px; font-size:0; background-color:#C47A4E;">&nbsp;</td>
                      </tr>

                      <!-- Main Content Body -->
                      <tr>
                        <td style="padding:32px 32px 28px 32px;">

                          <!-- Bilingual Title & Intro -->
                          <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="width:100%; border-collapse:collapse;">
                            <tr>
                              <td align="center" dir="rtl" style="text-align:center; font-size:22px; font-weight:700; color:#23272D; line-height:1.35; padding-bottom:4px;">
                                تأكيد البريد الإلكتروني
                              </td>
                            </tr>
                            <tr>
                              <td align="center" dir="ltr" style="text-align:center; font-size:13px; font-weight:600; color:#8A624A; letter-spacing:0.4px; line-height:1.4; padding-bottom:18px;">
                                Confirm Your Email Address
                              </td>
                            </tr>
                            <tr>
                              <td align="center" dir="rtl" style="text-align:center; font-size:14px; color:#4A5058; line-height:1.7; padding:0 8px 6px 8px;">
                                {arabicGreeting} استخدم رمز التحقق المكون من 6 أرقام لتفعيل حسابك في منصة <strong style="color:#253E47;">حِرفي</strong>.
                              </td>
                            </tr>
                            <tr>
                              <td align="center" dir="ltr" style="text-align:center; font-size:13px; color:#68707A; line-height:1.6; padding:0 8px;">
                                Enter the 6-digit verification code below to activate your HERAFY account.
                              </td>
                            </tr>
                          </table>

                          <!-- Warm Sand OTP Container -->
                          <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" dir="ltr" style="width:100%; margin:24px 0 22px 0; background-color:#F1ECE3; border:1px solid #DDD4C5; border-radius:14px; border-collapse:separate;">
                            <tr>
                              <td align="center" style="padding:24px 20px; text-align:center;">
                                <div style="font-size:11px; font-weight:700; color:#6D665C; letter-spacing:1.4px; margin-bottom:14px; line-height:1.4;">
                                  <span dir="ltr">VERIFICATION CODE</span> &nbsp;&middot;&nbsp; <span dir="rtl" style="letter-spacing:0;">رمز التحقق</span>
                                </div>

                                <!-- Selectable Code Pill -->
                                <table role="presentation" cellpadding="0" cellspacing="0" border="0" align="center" dir="ltr" style="margin:0 auto; border-collapse:separate;">
                                  <tr>
                                    <td align="center" style="background-color:#FAF8F5; border:1px solid #D3C9B9; border-bottom:3px solid #C47A4E; border-radius:12px; padding:16px 36px;">
                                      <span style="font-family:'SFMono-Regular', Consolas, 'Liberation Mono', Menlo, monospace; font-size:34px; font-weight:800; letter-spacing:12px; color:#23272D; font-variant-numeric:tabular-nums; line-height:1.2; padding-left:12px; user-select:all; -webkit-user-select:all; -moz-user-select:all;">{safeCode}</span>
                                    </td>
                                  </tr>
                                </table>
                              </td>
                            </tr>
                          </table>

                          <!-- Simple Clean Metadata Lines -->
                          <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="width:100%; border-collapse:collapse;">
                            <tr>
                              <td align="center" dir="rtl" style="text-align:center; font-size:13px; color:#4A5058; line-height:1.7; padding-bottom:4px;">
                                هذا الرمز صالح لمدة <strong style="color:#253E47;">{arabicDuration}</strong> ويُستخدم لمرة واحدة فقط — لا تشاركه مع أي شخص.
                              </td>
                            </tr>
                            <tr>
                              <td align="center" dir="ltr" style="text-align:center; font-size:12px; color:#68707A; line-height:1.6;">
                                This code expires in <strong style="color:#253E47;">{englishDuration}</strong> and is single-use only — never share it with anyone.
                              </td>
                            </tr>
                          </table>

                        </td>
                      </tr>

                      <!-- Soft Warm Bottom Notice Bar -->
                      <tr>
                        <td style="background-color:#F3EFE8; border-top:1px solid #E2DBD0; padding:16px 28px; text-align:center;">
                          <div dir="rtl" style="font-size:12px; color:#5E5A54; line-height:1.6;">
                            إذا لم تطلب إنشاء حساب في حِرفي، يمكنك تجاهل هذه الرسالة بأمان.
                          </div>
                          <div dir="ltr" style="font-size:11px; color:#7A746C; line-height:1.6; margin-top:2px;">
                            If you didn't request this code, you can safely ignore this email.
                          </div>
                        </td>
                      </tr>
                    </table>

                    <!-- Outer Footer -->
                    <table role="presentation" width="600" cellpadding="0" cellspacing="0" border="0" style="width:100%; max-width:600px; border-collapse:collapse;">
                      <tr>
                        <td align="center" style="padding:14px 16px 4px 16px; text-align:center; font-size:11px; color:#6E6961; line-height:1.5;">
                          حِرفي • HERAFY — Home Maintenance &amp; Renovation Platform
                        </td>
                      </tr>
                    </table>
                  </td>
                </tr>
              </table>
            </body>
            </html>
            """;
    }

    public static string BuildEmailConfirmationOtpPlainText(string code, int expiryMinutes)
        => $"OTP Code: {code} (valid for {FormatEnglishMinutes(expiryMinutes)})";

    // New: Password Reset HTML Email
    public static string BuildPasswordResetOtpHtml(
        string? recipientName,
        string code,
        int expiryMinutes)
    {
        var safeCode = WebUtility.HtmlEncode(code?.Trim() ?? string.Empty);
        var safeName = WebUtility.HtmlEncode(ExtractFirstName(recipientName));
        var greeting = string.IsNullOrEmpty(safeName)
            ? "أهلاً بك،"
            : $"أهلاً {safeName}،";

        var arabicDuration = WebUtility.HtmlEncode(FormatArabicMinutes(expiryMinutes));
        var englishDuration = WebUtility.HtmlEncode(FormatEnglishMinutes(expiryMinutes));

        return $"""
            <!DOCTYPE html>
            <html lang="ar" xmlns="http://www.w3.org/1999/xhtml">
            <head>
              <meta charset="UTF-8" />
              <meta name="viewport" content="width=device-width, initial-scale=1.0" />
              <meta name="color-scheme" content="light" />
              <title>{WebUtility.HtmlEncode(PasswordResetSubject)}</title>
            </head>
            <body style="margin:0; padding:0; background-color:#E5E0D8; font-family:'Segoe UI', Tahoma, Arial, sans-serif; color:#23272D;">
              <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="width:100%; background-color:#E5E0D8; border-collapse:collapse;">
                <tr>
                  <td align="center" style="padding:28px 14px;">
                    <table role="presentation" width="600" cellpadding="0" cellspacing="0" border="0" style="width:100%; max-width:600px; background-color:#FAF8F5; border:1px solid #D5CEC2; border-radius:16px; border-collapse:separate; overflow:hidden;">
                      <tr>
                        <td style="background-color:#253E47; padding:24px; text-align:center; color:#FAF8F5;">
                          <div style="font-size:22px; font-weight:700;">
                            حِرفي | HERAFY
                          </div>
                          <div style="font-size:11px; color:#B6C5CC; margin-top:5px;">
                            منصة الصيانة والتشطيبات المنزلية
                          </div>
                        </td>
                      </tr>

                      <tr>
                        <td style="height:3px; line-height:3px; font-size:0; background-color:#C47A4E;">&nbsp;</td>
                      </tr>

                      <tr>
                        <td style="padding:32px; text-align:center;">
                          <h2 style="font-size:22px; color:#23272D;">
                            إعادة تعيين كلمة المرور
                          </h2>

                          <p dir="rtl" style="font-size:14px; color:#4A5058; line-height:1.8;">
                            {greeting} تلقينا طلبًا لإعادة تعيين كلمة المرور لحسابك في منصة حِرفي.
                          </p>

                          <p dir="ltr" style="font-size:13px; color:#68707A;">
                            Use the 6-digit code below to reset your password.
                          </p>

                          <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" dir="ltr" style="width:100%; margin:24px 0; background-color:#F1ECE3; border:1px solid #DDD4C5; border-radius:14px; border-collapse:separate;">
                            <tr>
                              <td align="center" style="padding:24px 20px;">
                                <div style="font-size:11px; font-weight:700; color:#6D665C; letter-spacing:1.4px; margin-bottom:14px;">
                                  PASSWORD RESET CODE
                                </div>

                                <div style="background-color:#FAF8F5; border:1px solid #D3C9B9; border-bottom:3px solid #C47A4E; border-radius:12px; padding:16px 20px;">
                                  <span style="font-family:Consolas, monospace; font-size:34px; font-weight:800; letter-spacing:12px; color:#23272D;">
                                    {safeCode}
                                  </span>
                                </div>
                              </td>
                            </tr>
                          </table>

                          <p dir="rtl" style="font-size:13px; color:#4A5058; line-height:1.7;">
                            هذا الرمز صالح لمدة <strong>{arabicDuration}</strong> ويُستخدم لمرة واحدة فقط.
                          </p>

                          <p dir="ltr" style="font-size:12px; color:#68707A; line-height:1.6;">
                            This code expires in <strong>{englishDuration}</strong> and can only be used once.
                          </p>

                          <p dir="rtl" style="font-size:12px; color:#5E5A54; line-height:1.7; margin-top:24px;">
                            إذا لم تطلب إعادة تعيين كلمة المرور، يمكنك تجاهل هذه الرسالة بأمان.
                          </p>

                          <p dir="ltr" style="font-size:11px; color:#7A746C;">
                            If you didn't request a password reset, you can safely ignore this email.
                          </p>
                        </td>
                      </tr>
                    </table>

                    <p style="font-size:11px; color:#6E6961; margin-top:14px;">
                      حِرفي • HERAFY — Home Maintenance &amp; Renovation Platform
                    </p>
                  </td>
                </tr>
              </table>
            </body>
            </html>
            """;
    }

    // New: Password Reset Plain Text Email
    public static string BuildPasswordResetOtpPlainText(string code, int expiryMinutes)
        => $"Password reset code: {code} (valid for {FormatEnglishMinutes(expiryMinutes)})";

    private static string ExtractFirstName(string? fullName)
    {
        if (string.IsNullOrWhiteSpace(fullName))
            return string.Empty;

        var trimmed = fullName.Trim();
        var separatorIndex = trimmed.IndexOf(' ');
        return separatorIndex > 0 ? trimmed[..separatorIndex] : trimmed;
    }

    private static string FormatArabicMinutes(int minutes) => minutes switch
    {
        1 => "دقيقة واحدة",
        2 => "دقيقتين",
        >= 3 and <= 10 => $"{minutes.ToString(CultureInfo.InvariantCulture)} دقائق",
        _ => $"{minutes.ToString(CultureInfo.InvariantCulture)} دقيقة"
    };

    private static string FormatEnglishMinutes(int minutes) => minutes == 1
        ? "1 minute"
        : $"{minutes.ToString(CultureInfo.InvariantCulture)} minutes";
}
