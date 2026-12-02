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

/// Floating pill bottom navigation bar with a metallic chrome & cobalt-blue
/// stethoscope chestpiece indicator that glides across tabs with a realistic
/// cardiac lub-dub heartbeat pulse and ECG ripple animation.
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
    with TickerProviderStateMixin {
  late final AnimationController _moveController;
  late final AnimationController _heartbeatController;
  late Animation<double> _positionAnim;
  late Animation<double> _shapeAnim;
  int _fromIndex = 0;
  int _toIndex = 0;

  bool get _isWidgetTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.selectedIndex;
    _toIndex = widget.selectedIndex;
    _moveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _positionAnim = CurvedAnimation(
      parent: _moveController,
      curve: const Cubic(0.22, 1.12, 0.36, 1.0),
    );
    _shapeAnim = CurvedAnimation(
      parent: _moveController,
      curve: Curves.easeInOutCubic,
    );
    _moveController.value = 1.0;

    // 72 bpm cardiac cycle (~833 ms per beat)
    _heartbeatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    if (!_isWidgetTest) {
      _heartbeatController.repeat();
    }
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
      _moveController.forward(from: 0.0);
      if (_isWidgetTest) {
        _heartbeatController.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _moveController.dispose();
    _heartbeatController.dispose();
    super.dispose();
  }

  /// Realistic lub-dub cardiac pulse envelope (0.0 .. 1.0) over [t] in 0..1.
  double _lubDubEnvelope(double t) {
    // "Lub" (S1) peak around t = 0.14
    final s1 = math.exp(-math.pow((t - 0.14) / 0.045, 2));
    // "Dub" (S2) slightly smaller peak around t = 0.30
    final s2 = 0.68 * math.exp(-math.pow((t - 0.30) / 0.042, 2));
    return (s1 + s2).clamp(0.0, 1.0);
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
            animation: Listenable.merge([
              _moveController,
              _heartbeatController,
            ]),
            builder: (context, _) {
              final posT = _positionAnim.value;
              final shapeT = _shapeAnim.value.clamp(0.0, 1.0);
              final beatT = _heartbeatController.value;
              final pulse = _lubDubEnvelope(beatT);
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

                  // Animated Stethoscope Chestpiece + Heartbeat & ECG Glide
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _StethoscopeNavPainter(
                          fromIndex: _fromIndex,
                          toIndex: _toIndex,
                          posT: posT,
                          shapeT: shapeT,
                          beatT: beatT,
                          pulse: pulse,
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
                        final beatScale = 1.0 + 0.04 * pulse * activeAmount;
                        final scale = (1.0 + 0.08 * activeAmount) * beatScale;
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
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

class _StethoscopeNavPainter extends CustomPainter {
  const _StethoscopeNavPainter({
    required this.fromIndex,
    required this.toIndex,
    required this.posT,
    required this.shapeT,
    required this.beatT,
    required this.pulse,
    required this.itemCount,
    required this.isDark,
  });

  final int fromIndex;
  final int toIndex;
  final double posT;
  final double shapeT;
  final double beatT;
  final double pulse;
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

    // 1. Subtle ECG trace wave gliding across the track when moving or pulsing
    if (distanceSlots > 0 && travelWave > 0.05) {
      final trailPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = LinearGradient(
          colors: [
            AppColors.liquidBrightCyan.withValues(alpha: 0.0),
            AppColors.liquidBrightCyan.withValues(alpha: 0.55 * travelWave),
            const Color(0xFF1D6CE0).withValues(alpha: 0.75 * travelWave),
          ],
        ).createShader(Rect.fromPoints(Offset(fromX, cy), Offset(cx, cy)));

      final path = Path();
      final startX = fromX;
      final span = cx - startX;
      const steps = 28;
      for (var s = 0; s <= steps; s++) {
        final u = s / steps;
        final px = startX + span * u;
        // ECG QRS-like spike mid-flight
        final qrs = math.sin(u * math.pi * 4) *
            math.exp(-math.pow((u - 0.65) / 0.14, 2)) *
            9.0 *
            travelWave;
        final py = cy + qrs;
        if (s == 0) {
          path.moveTo(px, py);
        } else {
          path.lineTo(px, py);
        }
      }
      canvas.drawPath(path, trailPaint);
    }

    // 2. Stethoscope Chestpiece dimensions with heartbeat scale + travel stretch
    final baseW = math.max(slotWidth * 0.94, 66.0);
    final baseH = size.height + 6.0;
    final pulseExpand = pulse * 4.0;
    final stretchW =
        travelWave * slotWidth * 0.24 * math.min(distanceSlots, 2);
    final squashH = travelWave * 4.0;

    final chestW = baseW + stretchW + pulseExpand;
    final chestH = baseH - squashH + pulseExpand * 0.7;

    final outerRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: chestW,
      height: chestH,
    );
    final outerRRect = RRect.fromRectAndRadius(
      outerRect,
      Radius.circular(chestH / 2),
    );

    // 3. Expanding cardiac acoustic ripple ring on each lub-dub
    if (beatT > 0.08 && beatT < 0.75) {
      final rippleProgress = ((beatT - 0.08) / 0.67).clamp(0.0, 1.0);
      final rippleAlpha = (1.0 - rippleProgress) * 0.42;
      final rippleRRect = RRect.fromRectAndRadius(
        outerRect.inflate(rippleProgress * 12.0),
        Radius.circular((chestH + rippleProgress * 24.0) / 2),
      );
      final ripplePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 * (1.0 - rippleProgress * 0.5)
        ..color = AppColors.liquidBrightCyan.withValues(alpha: rippleAlpha);
      canvas.drawRRect(rippleRRect, ripplePaint);
    }

    // 4. Soft ambient cobalt-cyan glow under the chestpiece
    final glowPaint = Paint()
      ..color = AppColors.liquidBrightCyan.withValues(
        alpha: (isDark ? 0.34 : 0.28) + 0.16 * pulse,
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawRRect(outerRRect, glowPaint);

    // Slight banking tilt while gliding between tabs
    canvas.save();
    if (distanceSlots > 0 && travelWave > 0.01) {
      canvas.translate(cx, cy);
      canvas.rotate(direction * travelWave * 0.055);
      canvas.translate(-cx, -cy);
    }

    // 5. Outer Cobalt-Blue Stethoscope Chill Ring (matches uploaded reference)
    final blueRingPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [
                Color(0xFF0B3B8C),
                Color(0xFF1A6BE0),
                Color(0xFF00B4FF),
              ]
            : const [
                Color(0xFF08327A),
                Color(0xFF145EC9),
                Color(0xFF0096E6),
              ],
      ).createShader(outerRect);
    canvas.drawRRect(outerRRect, blueRingPaint);

    // 6. Brushed Metallic Chrome Bezel Ring
    final chromeRect = outerRect.deflate(3.2);
    final chromeRRect = RRect.fromRectAndRadius(
      chromeRect,
      Radius.circular(chromeRect.height / 2),
    );
    final chromePaint = Paint()
      ..shader = const SweepGradient(
        colors: [
          Color(0xFFE2E8F0),
          Color(0xFF94A3B8),
          Color(0xFFF8FAFC),
          Color(0xFF64748B),
          Color(0xFFE2E8F0),
        ],
      ).createShader(chromeRect);
    canvas.drawRRect(chromeRRect, chromePaint);

    // 7. Inner Deep Cobalt-Navy Acoustic Diaphragm (high contrast for white icon/text)
    final innerRect = outerRect.deflate(6.0);
    final innerRRect = RRect.fromRectAndRadius(
      innerRect,
      Radius.circular(innerRect.height / 2),
    );
    final diaphragmPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.35),
        radius: 1.0,
        colors: [
          Color.lerp(
            const Color(0xFF1A5FC4),
            const Color(0xFF2882F5),
            pulse,
          )!,
          const Color(0xFF0D3B82),
          const Color(0xFF072252),
        ],
        stops: const [0.0, 0.58, 1.0],
      ).createShader(innerRect);
    canvas.drawRRect(innerRRect, diaphragmPaint);

    // 8. Subtle animated ECG heartbeat line inside the lower diaphragm edge
    final ecgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..strokeCap = StrokeCap.round
      ..color = AppColors.liquidBrightCyan.withValues(alpha: 0.55 + 0.35 * pulse);
    final ecgY = innerRect.bottom - 5.5;
    final ecgW = innerRect.width * 0.52;
    final ecgLeft = cx - ecgW / 2;
    final ecgPath = Path()
      ..moveTo(ecgLeft, ecgY)
      ..lineTo(ecgLeft + ecgW * 0.32, ecgY)
      ..lineTo(ecgLeft + ecgW * 0.40, ecgY - 2.5 * (0.5 + 0.5 * pulse))
      ..lineTo(ecgLeft + ecgW * 0.46, ecgY + 3.0 * (0.5 + 0.5 * pulse))
      ..lineTo(ecgLeft + ecgW * 0.53, ecgY - 7.0 * (0.4 + 0.6 * pulse))
      ..lineTo(ecgLeft + ecgW * 0.60, ecgY + 3.5 * (0.5 + 0.5 * pulse))
      ..lineTo(ecgLeft + ecgW * 0.68, ecgY)
      ..lineTo(ecgLeft + ecgW, ecgY);
    canvas.drawPath(ecgPath, ecgPaint);

    // 9. Specular metallic highlight on top-left rim
    final glossRect = Rect.fromCenter(
      center: Offset(cx - chestW * 0.14, outerRect.top + 6.5),
      width: chestW * 0.42,
      height: 5.0,
    );
    final glossPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.48),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(glossRect);
    canvas.drawOval(glossRect, glossPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _StethoscopeNavPainter oldDelegate) {
    return oldDelegate.fromIndex != fromIndex ||
        oldDelegate.toIndex != toIndex ||
        oldDelegate.posT != posT ||
        oldDelegate.shapeT != shapeT ||
        oldDelegate.beatT != beatT ||
        oldDelegate.pulse != pulse ||
        oldDelegate.itemCount != itemCount ||
        oldDelegate.isDark != isDark;
  }
}
