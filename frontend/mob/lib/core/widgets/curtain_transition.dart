import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/theme/app_text_styles.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';

/// Clips a curtain sheet with an architectural curved bottom hem.
class ArchCurtainClipper extends CustomClipper<Path> {
  /// Creates an [ArchCurtainClipper].
  const ArchCurtainClipper({this.archDepth = 36.0});

  /// Vertical curvature of the bottom arch in logical pixels.
  final double archDepth;

  @override
  Path getClip(Size size) {
    final depth = archDepth.clamp(0.0, size.height * 0.25);
    return Path()
      ..lineTo(0, size.height - depth)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height + depth * 0.65,
        size.width,
        size.height - depth,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant ArchCurtainClipper oldClipper) =>
      oldClipper.archDepth != archDepth;
}

/// Paints subtle vertical woven fabric ribs on the terracotta curtain surface.
class _CurtainFabricPainter extends CustomPainter {
  const _CurtainFabricPainter({required this.stripeColor});

  final Color stripeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = stripeColor
      ..strokeWidth = 1.5;
    for (var x = 0.0; x < size.width; x += 18.0) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CurtainFabricPainter oldDelegate) =>
      oldDelegate.stripeColor != stripeColor;
}

/// Visual Silk Arch Curtain panel rendered during route and state transitions.
class _SilkCurtainPanel extends StatelessWidget {
  const _SilkCurtainPanel({
    required this.backgroundColor,
    required this.accentBorderColor,
    required this.seal,
    this.label,
    this.subtitle,
  });

  final Color backgroundColor;
  final Color accentBorderColor;
  final String seal;
  final String? label;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: const ArchCurtainClipper(),
      child: Container(
        color: backgroundColor,
        child: CustomPaint(
          painter: _CurtainFabricPainter(
            stripeColor: Colors.white.withValues(alpha: 0.045),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: accentBorderColor, width: 1.5),
                    ),
                    child: Text(
                      seal,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                        fontFamilyFallback: AppTextStyles.headingFontFallback,
                      ),
                    ),
                  ),
                  if (label != null && label!.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      label!,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.heading3.copyWith(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ],
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white.withValues(alpha: 0.82),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom `GoRouter` page transition that drops an architectural Silk Arch
/// Curtain down from the top and lifts it smoothly to unveil the next screen.
///
/// Honors `MediaQuery.disableAnimationsOf(context)` by falling back to a subtle fade.
class CurtainTransitionPage<T> extends CustomTransitionPage<T> {
  /// Creates a [CurtainTransitionPage].
  CurtainTransitionPage({
    required super.child,
    super.key,
    super.name,
    String? curtainLabel,
    String? curtainSubtitle,
    String curtainSeal = 'ح',
    Color? curtainColor,
    Duration duration = AppConstants.curtainDuration,
  }) : super(
         transitionDuration: duration,
         reverseTransitionDuration: Duration(
           milliseconds: (duration.inMilliseconds * 0.85).round(),
         ),
         transitionsBuilder:
             (
               BuildContext context,
               Animation<double> animation,
               Animation<double> secondaryAnimation,
               Widget child,
             ) {
               if (MediaQuery.disableAnimationsOf(context)) {
                 return FadeTransition(opacity: animation, child: child);
               }

               final colors = context.herafyColors;
               final isDark = context.isDarkMode;
               final effectiveColor =
                   curtainColor ??
                   (isDark ? colors.archHeaderBg : colors.primary);
               final effectiveBorder = isDark
                   ? colors.primaryAccent.withValues(alpha: 0.55)
                   : Colors.white.withValues(alpha: 0.35);

               return AnimatedBuilder(
                 animation: animation,
                 child: child,
                 builder: (BuildContext context, Widget? pageChild) {
                   final t = animation.value;
                   // 0.00 -> 0.44: curtain drops from top (-1.15 -> 0.0)
                   // 0.44 -> 0.56: brief peak coverage while screen swaps
                   // 0.56 -> 1.00: curtain lifts smoothly back up (0.0 -> -1.15)
                   final double curtainOffsetY;
                   if (t < 0.44) {
                     final p = Curves.easeOutCubic.transform(t / 0.44);
                     curtainOffsetY = -1.15 * (1.0 - p);
                   } else if (t <= 0.56) {
                     curtainOffsetY = 0.0;
                   } else {
                     final p = Curves.easeInOutCubic.transform(
                       (t - 0.56) / 0.44,
                     );
                     curtainOffsetY = -1.15 * p;
                   }

                   final double pageOpacity = t < 0.46
                       ? 0.0
                       : Curves.easeOut.transform(
                           ((t - 0.46) / 0.34).clamp(0.0, 1.0),
                         );
                   final double pageSlideY = t < 0.46
                       ? -0.04
                       : -0.04 *
                             (1.0 -
                                 Curves.easeOutCubic.transform(
                                   ((t - 0.46) / 0.54).clamp(0.0, 1.0),
                                 ));

                   return Stack(
                     fit: StackFit.expand,
                     children: [
                       Opacity(
                         opacity: pageOpacity,
                         child: FractionalTranslation(
                           translation: Offset(0, pageSlideY),
                           child: pageChild,
                         ),
                       ),
                       if (t > 0.0 && t < 1.0)
                         IgnorePointer(
                           child: FractionalTranslation(
                             translation: Offset(0, curtainOffsetY),
                             child: _SilkCurtainPanel(
                               backgroundColor: effectiveColor,
                               accentBorderColor: effectiveBorder,
                               seal: curtainSeal,
                               label: curtainLabel,
                               subtitle: curtainSubtitle,
                             ),
                           ),
                         ),
                     ],
                   );
                 },
               );
             },
       );
}

/// Request payload for an in-screen [StateCurtainOverlay] sweep.
class StateCurtainRequest {
  /// Creates a [StateCurtainRequest].
  const StateCurtainRequest({
    required this.id,
    required this.label,
    this.subtitle,
    this.seal = 'ح',
    this.color,
    this.onMidpoint,
  });

  final int id;
  final String label;
  final String? subtitle;
  final String seal;
  final Color? color;
  final VoidCallback? onMidpoint;
}

/// Controller triggering a Silk Arch Curtain sweep when application state or
/// theme mode changes (e.g. Light <-> Dark toggle or Auth status change).
class StateCurtainController extends ChangeNotifier {
  int _counter = 0;
  StateCurtainRequest? _activeRequest;
  bool _disposed = false;

  /// Latest curtain sweep request, if any.
  StateCurtainRequest? get activeRequest => _activeRequest;

  /// Triggers a curtain sweep, running [onMidpoint] once the curtain covers the screen.
  void trigger({
    required String label,
    String? subtitle,
    String seal = 'ح',
    Color? color,
    VoidCallback? onMidpoint,
  }) {
    if (_disposed) return;
    _counter += 1;
    _activeRequest = StateCurtainRequest(
      id: _counter,
      label: label,
      subtitle: subtitle,
      seal: seal,
      color: color,
      onMidpoint: onMidpoint,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Global overlay wrapping the app shell to render Silk Arch Curtain sweeps
/// whenever [controller] triggers a state or theme transition.
class StateCurtainOverlay extends StatefulWidget {
  /// Creates a [StateCurtainOverlay].
  const StateCurtainOverlay({
    super.key,
    required this.controller,
    required this.child,
  });

  /// Controller firing state-change curtain sweeps.
  final StateCurtainController controller;

  /// Underlying app tree.
  final Widget child;

  @override
  State<StateCurtainOverlay> createState() => _StateCurtainOverlayState();
}

class _StateCurtainOverlayState extends State<StateCurtainOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  StateCurtainRequest? _current;
  bool _midpointExecuted = false;
  int _lastHandledId = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: AppConstants.curtainDuration,
    )..addListener(_onTick);
    widget.controller.addListener(_onRequest);
  }

  @override
  void didUpdateWidget(covariant StateCurtainOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onRequest);
      widget.controller.addListener(_onRequest);
    }
  }

  void _onRequest() {
    final request = widget.controller.activeRequest;
    if (request == null || request.id == _lastHandledId) return;
    _lastHandledId = request.id;

    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      request.onMidpoint?.call();
      return;
    }

    setState(() {
      _current = request;
      _midpointExecuted = false;
    });
    _animationController.forward(from: 0.0).whenCompleteOrCancel(() {
      if (!mounted) return;
      if (!_midpointExecuted) {
        _midpointExecuted = true;
        _current?.onMidpoint?.call();
      }
      setState(() {
        _current = null;
      });
    });
  }

  void _onTick() {
    if (!_midpointExecuted && _animationController.value >= 0.48) {
      _midpointExecuted = true;
      _current?.onMidpoint?.call();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onRequest);
    _animationController.removeListener(_onTick);
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = _current;
    final colors = context.herafyColors;
    final isDark = context.isDarkMode;

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (active != null)
          AnimatedBuilder(
            animation: _animationController,
            builder: (BuildContext context, _) {
              final t = _animationController.value;
              final double offsetY;
              if (t < 0.44) {
                final p = Curves.easeOutCubic.transform(t / 0.44);
                offsetY = -1.15 * (1.0 - p);
              } else if (t <= 0.56) {
                offsetY = 0.0;
              } else {
                final p = Curves.easeInOutCubic.transform((t - 0.56) / 0.44);
                offsetY = -1.15 * p;
              }

              final effectiveColor =
                  active.color ??
                  (isDark ? colors.archHeaderBg : colors.primary);
              final effectiveBorder = isDark
                  ? colors.primaryAccent.withValues(alpha: 0.55)
                  : Colors.white.withValues(alpha: 0.35);

              return IgnorePointer(
                child: FractionalTranslation(
                  translation: Offset(0, offsetY),
                  child: _SilkCurtainPanel(
                    backgroundColor: effectiveColor,
                    accentBorderColor: effectiveBorder,
                    seal: active.seal,
                    label: active.label,
                    subtitle: active.subtitle,
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Staggered downward cascade entrance powered by `flutter_animate`.
///
/// Honors `MediaQuery.disableAnimationsOf(context)` and remains strictly finite
/// so widget tests settle cleanly without hanging.
class CurtainReveal extends StatelessWidget {
  /// Creates a [CurtainReveal].
  const CurtainReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 340),
    this.slideBeginY = -0.06,
  });

  /// Widget to reveal with a gentle downward cascade.
  final Widget child;

  /// Stagger delay before entrance begins.
  final Duration delay;

  /// Total reveal duration.
  final Duration duration;

  /// Starting vertical fraction (negative slides gently from top, echoing the curtain).
  final double slideBeginY;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }

    return child
        .animate(delay: delay)
        .fadeIn(duration: duration, curve: Curves.easeOutCubic)
        .slideY(
          begin: slideBeginY,
          end: 0,
          duration: duration,
          curve: Curves.easeOutCubic,
        );
  }
}
