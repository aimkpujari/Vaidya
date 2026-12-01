import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Destination descriptor for [LiquidFloatingNavBar].
class LiquidNavDestination {
  const LiquidNavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Floating pill bottom navigation bar with a silky Cobalt-to-Cyan glossy
/// bubble indicator that glides and bounces smoothly across tabs.
class LiquidFloatingNavBar extends StatefulWidget {
  const LiquidFloatingNavBar({
    super.key,
    required this.selectedIndex,
    required this.destinations,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final List<LiquidNavDestination> destinations;
  final ValueChanged<int> onDestinationSelected;

  @override
  State<LiquidFloatingNavBar> createState() => _LiquidFloatingNavBarState();
}

class _LiquidFloatingNavBarState extends State<LiquidFloatingNavBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _positionAnim;
  late Animation<double> _shapeAnim;
  int _fromIndex = 0;
  int _toIndex = 0;

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.selectedIndex;
    _toIndex = widget.selectedIndex;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _positionAnim = CurvedAnimation(
      parent: _controller,
      curve: const Cubic(0.22, 1.12, 0.36, 1.0),
    );
    _shapeAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    _controller.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant LiquidFloatingNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      final currentVisual = lerpDouble(
        _fromIndex.toDouble(),
        _toIndex.toDouble(),
        _positionAnim.value.clamp(0.0, 1.0),
      );
      _fromIndex = currentVisual?.round() ?? oldWidget.selectedIndex;
      _toIndex = widget.selectedIndex;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final pillBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final pillBorder = isDark ? AppColors.borderDark : AppColors.borderLight;
    final inactiveColor = isDark
        ? AppColors.secondaryTextDark
        : const Color(0xFF475569);

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Padding(
        padding: EdgeInsets.fromLTRB(14, 12, 14, 10 + bottomInset),
        child: SizedBox(
        height: 68,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final posT = _positionAnim.value;
            final shapeT = _shapeAnim.value.clamp(0.0, 1.0);
            final currentCenterSlot = lerpDouble(
                  _fromIndex.toDouble(),
                  _toIndex.toDouble(),
                  posT,
                ) ??
                _toIndex.toDouble();

            return Stack(
              clipBehavior: Clip.none,
              children: [
                // Floating frosted pill base
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: pillBorder, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? Colors.black.withValues(alpha: 0.45)
                              : AppColors.primaryNavy.withValues(alpha: 0.11),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                        if (!isDark)
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                      ],
                    ),
                  ),
                ),

                // Smooth Glossy Cobalt-Cyan Bubble Indicator
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _BubbleNavPainter(
                        fromIndex: _fromIndex,
                        toIndex: _toIndex,
                        posT: posT,
                        shapeT: shapeT,
                        itemCount: widget.destinations.length,
                        isDark: isDark,
                      ),
                    ),
                  ),
                ),

                // Destination touch targets + icons/labels
                Positioned.fill(
                  child: Row(
                    children: List.generate(widget.destinations.length, (i) {
                      final dest = widget.destinations[i];
                      final isSelected = i == widget.selectedIndex;
                      final distance = (currentCenterSlot - i).abs();
                      final activeAmount = (1.0 - (distance / 0.58)).clamp(
                        0.0,
                        1.0,
                      );
                      final fgColor = Color.lerp(
                        inactiveColor,
                        Colors.white,
                        activeAmount,
                      )!;
                      final scale = 1.0 + 0.10 * activeAmount;
                      final liftY = -2.0 * activeAmount;

                      return Expanded(
                        child: Semantics(
                          button: true,
                          selected: isSelected,
                          label: dest.label,
                          child: InkWell(
                            onTap: () => widget.onDestinationSelected(i),
                            borderRadius: BorderRadius.circular(28),
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            child: Center(
                              child: Transform.translate(
                                offset: Offset(0, liftY),
                                child: Transform.scale(
                                  scale: scale,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        activeAmount > 0.5
                                            ? dest.selectedIcon
                                            : dest.icon,
                                        size: 21,
                                        color: fgColor,
                                      ),
                                      const SizedBox(height: 2.5),
                                      Text(
                                        dest.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10.2,
                                          fontWeight: activeAmount > 0.5
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: fgColor,
                                          letterSpacing: 0.1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      ),
    );
  }
}

class _BubbleNavPainter extends CustomPainter {
  const _BubbleNavPainter({
    required this.fromIndex,
    required this.toIndex,
    required this.posT,
    required this.shapeT,
    required this.itemCount,
    required this.isDark,
  });

  final int fromIndex;
  final int toIndex;
  final double posT;
  final double shapeT;
  final int itemCount;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (itemCount <= 0 || size.width <= 0 || size.height <= 0) return;

    final slotWidth = size.width / itemCount;
    final fromX = (fromIndex + 0.5) * slotWidth;
    final toX = (toIndex + 0.5) * slotWidth;
    final cx = lerpDouble(fromX, toX, posT) ?? toX;
    final cy = (size.height / 2) - 1.5;

    final distanceSlots = (toIndex - fromIndex).abs().clamp(0, 4);
    final travelWave = math.sin(math.pi * shapeT);
    final direction = (toX - fromX).sign;

    // Smooth capsule-bubble proportions that gently elongate horizontally in flight
    // and buoyantly bounce into a plush floating bubble at rest
    final baseWidth = math.max(slotWidth * 0.94, 62.0);
    final baseHeight = size.height + 6.0;

    final stretchW =
        travelWave * slotWidth * 0.34 * math.min(distanceSlots, 2);
    final squashH = travelWave * 6.0;

    final bubbleW = baseWidth + stretchW;
    final bubbleH = baseHeight - squashH;

    final bubbleRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: bubbleW,
      height: bubbleH,
    );
    final bubbleRRect = RRect.fromRectAndRadius(
      bubbleRect,
      Radius.circular(bubbleH / 2),
    );

    // Optional trailing micro-bubble during travel for true bubble feel
    if (distanceSlots > 0 && travelWave > 0.08) {
      final trailOffset = -direction * (bubbleW * 0.56 + 6.0 * travelWave);
      final microR = 5.5 * travelWave;
      final microCenter = Offset(cx + trailOffset, cy + 4.0 * travelWave);
      final microPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.secondaryNavy.withValues(alpha: 0.78),
            AppColors.liquidBrightCyan.withValues(alpha: 0.88),
          ],
        ).createShader(Rect.fromCircle(center: microCenter, radius: microR));
      canvas.drawCircle(microCenter, microR, microPaint);
    }

    // Soft outer luminous cyan-blue glow
    final glowPaint = Paint()
      ..color = AppColors.liquidBrightCyan.withValues(alpha: isDark ? 0.38 : 0.30)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawRRect(bubbleRRect, glowPaint);

    // Main glossy Cobalt-to-Cyan Bubble fill
    final bubblePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [
                Color(0xFF1358BD),
                Color(0xFF1C79EB),
                Color(0xFF00C6FF),
              ]
            : const [
                AppColors.liquidDeepCobalt,
                AppColors.secondaryNavy,
                AppColors.liquidBrightCyan,
              ],
        stops: const [0.0, 0.52, 1.0],
      ).createShader(bubbleRect);
    canvas.drawRRect(bubbleRRect, bubblePaint);

    // Soft inner rim highlight
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.28);
    canvas.drawRRect(bubbleRRect.deflate(0.8), rimPaint);

    // Top-left glossy bubble reflection highlight
    final glossRect = Rect.fromCenter(
      center: Offset(cx - bubbleW * 0.14, bubbleRect.top + 8.5),
      width: bubbleW * 0.44,
      height: 7.0,
    );
    final glossPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.38),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(glossRect);
    canvas.drawOval(glossRect, glossPaint);
  }

  @override
  bool shouldRepaint(covariant _BubbleNavPainter oldDelegate) {
    return oldDelegate.fromIndex != fromIndex ||
        oldDelegate.toIndex != toIndex ||
        oldDelegate.posT != posT ||
        oldDelegate.shapeT != shapeT ||
        oldDelegate.itemCount != itemCount ||
        oldDelegate.isDark != isDark;
  }
}
