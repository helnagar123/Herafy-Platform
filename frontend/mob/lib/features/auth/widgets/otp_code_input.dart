// pinput ^5.0.2 checks ancestors from legacy `package:flutter/material.dart`
// on Flutter 3.47+ where this app uses `package:material_ui/material_ui.dart`.
// ignore: deprecated_member_use
import 'package:flutter/material.dart'
    as legacy_material
    show Material, MaterialType;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as legacy_l10n
    show
        // ignore: deprecated_member_use
        GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:pinput/pinput.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/theme/app_text_styles.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';
import 'package:flutter_application_1/core/utils/validators.dart';

/// Extracts a clean ASCII numeric OTP string from typed or pasted text.
///
/// Handles Arabic-Indic (`٠-٩`) and Eastern Arabic (`۰-۹`) numerals as well as
/// pasted email snippets containing a [length]-digit verification code.
String extractOtpDigits(String raw, {int length = AppConstants.otpLength}) {
  final normalized = Validators.normalizeDigits(raw);
  final exactCodeMatch = RegExp('(?<!\\d)(\\d{$length})(?!\\d)')
      .firstMatch(normalized);
  if (exactCodeMatch != null) {
    return exactCodeMatch.group(1)!;
  }
  final digitsOnly = normalized.replaceAll(RegExp(r'[^0-9]'), '');
  if (digitsOnly.length > length) {
    return digitsOnly.substring(0, length);
  }
  return digitsOnly;
}

/// Normalizes Arabic-Indic (`٠-٩`) and Eastern Arabic (`۰-۹`) numerals to ASCII
/// digits while stripping any non-numeric characters during OTP input or paste.
class _ArabicDigitsInputFormatter extends TextInputFormatter {
  const _ArabicDigitsInputFormatter({required this.length});

  final int length;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final extracted = extractOtpDigits(newValue.text, length: length);

    return TextEditingValue(
      text: extracted,
      selection: TextSelection.collapsed(offset: extracted.length),
    );
  }
}

/// 6-digit LTR OTP input built with `pinput`, featuring:
/// - Zero-jitter waving-box motion inside a fixed `58px` vertical slot
/// - `material_ui`-native `AdaptiveTextSelectionToolbar` & `selectionControls`
///   so long-press Paste works cleanly on Android without legacy Overlay errors
/// - Explicit user-triggered clipboard paste (long-press Paste, keyboard paste,
///   or 1-tap "لصق الرمز من الحافظة" button — never auto-grabs stale clipboard)
/// - Auto-completion callback (`onCompleted`) on typing or pasting the 6th digit
class OtpCodeInput extends StatefulWidget {
  /// Creates an [OtpCodeInput].
  const OtpCodeInput({
    super.key,
    this.length = AppConstants.otpLength,
    this.enabled = true,
    this.hasError = false,
    this.errorText,
    this.showPasteAction = true,
    this.onChanged,
    this.onCompleted,
  });

  final int length;
  final bool enabled;
  final bool hasError;
  final String? errorText;
  final bool showPasteAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<OtpCodeInput> createState() => OtpCodeInputState();
}

/// Public state allowing parent screens to clear, paste, or refocus the OTP field.
class OtpCodeInputState extends State<OtpCodeInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String? _pasteFeedback;

  /// Current normalized OTP code.
  String get currentCode => _controller.text;

  /// Clears the OTP input and returns focus to the field.
  void clear({bool requestFocus = true}) {
    _controller.clear();
    if (_pasteFeedback != null) {
      setState(() {
        _pasteFeedback = null;
      });
    }
    widget.onChanged?.call('');
    if (requestFocus) {
      _focusNode.requestFocus();
    }
  }

  /// Applies a raw typed or pasted OTP string cleanly into `Pinput`.
  bool applyPastedText(String raw) {
    if (!widget.enabled) return false;
    final extracted = extractOtpDigits(raw, length: widget.length);
    if (extracted.isEmpty) return false;

    if (_pasteFeedback != null) {
      setState(() {
        _pasteFeedback = null;
      });
    }

    _controller.value = TextEditingValue(
      text: extracted,
      selection: TextSelection.collapsed(offset: extracted.length),
    );
    return true;
  }

  /// Reads the system clipboard and pastes any numeric OTP digits into `Pinput`.
  Future<void> pasteFromClipboard() async {
    if (!widget.enabled) return;
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;

    final raw = data?.text ?? '';
    final applied = applyPastedText(raw);
    if (!applied) {
      setState(() {
        _pasteFeedback = 'لا يوجد رمز رقمي في الحافظة حالياً';
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;
    final isDark = context.isDarkMode;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final showError =
        widget.hasError ||
        (widget.errorText != null && widget.errorText!.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            const gap = 6.0;
            final available = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 320.0;
            final boxWidth =
                ((available - (widget.length - 1) * gap) / widget.length).clamp(
                  38.0,
                  52.0,
                );

            final baseTextStyle = AppTextStyles.heading3.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            );

            // Constant 58px vertical footprint across all states (52px box + 6px vertical margin)
            // so boxes glide smoothly up/down like a wave with zero layout jitter.
            final defaultPinTheme = PinTheme(
              width: boxWidth,
              height: 52,
              margin: const EdgeInsets.only(top: 6, bottom: 0),
              textStyle: baseTextStyle,
              decoration: BoxDecoration(
                color: isDark ? colors.background : colors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.border, width: 1),
              ),
            );

            // Active box glides smoothly 6px upward, rounds corners, and lights up.
            final focusedPinTheme = defaultPinTheme.copyWith(
              margin: reduceMotion
                  ? const EdgeInsets.only(top: 6, bottom: 0)
                  : const EdgeInsets.only(top: 0, bottom: 6),
              decoration: BoxDecoration(
                color: colors.primaryTint,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.primaryAccent, width: 1.8),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: colors.primaryAccent.withValues(
                      alpha: isDark ? 0.24 : 0.16,
                    ),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            );

            // Filled box settles smoothly to a calm mid-elevated resting height.
            final submittedPinTheme = defaultPinTheme.copyWith(
              margin: reduceMotion
                  ? const EdgeInsets.only(top: 6, bottom: 0)
                  : const EdgeInsets.only(top: 3, bottom: 3),
              decoration: BoxDecoration(
                color: colors.primaryTint,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.primaryAccent, width: 1.4),
              ),
            );

            final errorPinTheme = defaultPinTheme.copyWith(
              margin: const EdgeInsets.only(top: 6, bottom: 0),
              textStyle: baseTextStyle.copyWith(color: colors.error),
              decoration: BoxDecoration(
                color: colors.errorBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.error, width: 1.5),
              ),
            );

            final disabledPinTheme = defaultPinTheme.copyWith(
              margin: const EdgeInsets.only(top: 6, bottom: 0),
              textStyle: baseTextStyle.copyWith(color: colors.textMuted),
              decoration: BoxDecoration(
                color: colors.surfaceMuted,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.border, width: 1),
              ),
            );

            final pinField = Localizations.override(
              context: context,
              delegates: const <LocalizationsDelegate<dynamic>>[
                // ignore: deprecated_member_use
                legacy_l10n.GlobalMaterialLocalizations.delegate,
              ],
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Semantics(
                  label: 'حقل رمز التحقق المكون من ${widget.length} أرقام',
                  child: legacy_material.Material(
                    type: legacy_material.MaterialType.transparency,
                    child: Pinput(
                      key: const Key('otp_pinput'),
                      controller: _controller,
                      focusNode: _focusNode,
                      length: widget.length,
                      enabled: widget.enabled,
                      forceErrorState: showError,
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        _ArabicDigitsInputFormatter(length: widget.length),
                      ],
                      separatorBuilder: (_) => const SizedBox(width: gap),
                      defaultPinTheme: defaultPinTheme,
                      focusedPinTheme: focusedPinTheme,
                      submittedPinTheme: submittedPinTheme,
                      errorPinTheme: errorPinTheme,
                      disabledPinTheme: disabledPinTheme,
                      hapticFeedbackType: HapticFeedbackType.lightImpact,
                      selectionControls: materialTextSelectionHandleControls,
                      contextMenuBuilder:
                          (
                            BuildContext menuContext,
                            EditableTextState editableTextState,
                          ) {
                            return AdaptiveTextSelectionToolbar.buttonItems(
                              anchors: editableTextState.contextMenuAnchors,
                              buttonItems: <ContextMenuButtonItem>[
                                ContextMenuButtonItem(
                                  label: 'لصق الرمز',
                                  type: ContextMenuButtonType.paste,
                                  onPressed: () {
                                    editableTextState.hideToolbar();
                                    pasteFromClipboard();
                                  },
                                ),
                                if (_controller.text.isNotEmpty)
                                  ContextMenuButtonItem(
                                    label: 'مسح',
                                    type: ContextMenuButtonType.cut,
                                    onPressed: () {
                                      editableTextState.hideToolbar();
                                      clear();
                                    },
                                  ),
                              ],
                            );
                          },
                      showCursor: true,
                      cursor: Container(
                        width: 2,
                        height: 20,
                        decoration: BoxDecoration(
                          color: colors.primaryAccent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      pinAnimationType: reduceMotion
                          ? PinAnimationType.none
                          : PinAnimationType.fade,
                      animationDuration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 260),
                      animationCurve: Curves.easeOutCubic,
                      onChanged: (String value) {
                        if (_pasteFeedback != null) {
                          setState(() {
                            _pasteFeedback = null;
                          });
                        }
                        widget.onChanged?.call(value);
                      },
                      onCompleted: widget.onCompleted,
                    ),
                  ),
                ),
              ),
            );

            return Center(child: pinField);
          },
        ),
        if (widget.showPasteAction) ...[
          const SizedBox(height: 10),
          Center(
            child: TextButton.icon(
              key: const Key('otp_paste_btn'),
              onPressed: widget.enabled ? pasteFromClipboard : null,
              style: TextButton.styleFrom(
                foregroundColor: colors.primaryAccent,
                backgroundColor: colors.primaryTint,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                minimumSize: const Size(44, 40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.buttonRadius,
                  ),
                  side: BorderSide(color: colors.border),
                ),
              ),
              icon: const Icon(Icons.content_paste_rounded, size: 17),
              label: const Text('لصق الرمز من الحافظة'),
            ),
          ),
        ],
        if (_pasteFeedback != null) ...[
          const SizedBox(height: 6),
          Text(
            _pasteFeedback!,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: colors.textSecondary),
          ),
        ],
        if (widget.errorText != null && widget.errorText!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            widget.errorText!,
            style: AppTextStyles.caption.copyWith(color: colors.error),
          ),
        ],
      ],
    );
  }
}
