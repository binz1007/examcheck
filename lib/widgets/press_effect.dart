import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Máy đang bật chế độ giảm chuyển động. Trên web, trình duyệt báo qua cờ
/// `reduceMotion`, cờ này không nằm trong `MediaQuery.disableAnimations`.
bool get _reduceMotion {
  final features = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures;
  return features.reduceMotion || features.disableAnimations;
}

/// Vệt loang mặc định của Material chỉ đậm 10%, gần như không thấy.
/// Lớp này giữ nguyên chuyển động, chỉ tô đậm màu: trắng trên nền màu, đỏ gạch trên nền sáng.
class StrongRipple extends InteractiveInkFeatureFactory {
  const StrongRipple();

  @override
  InteractiveInkFeature create({
    required MaterialInkController controller,
    required RenderBox referenceBox,
    required Offset position,
    required Color color,
    required TextDirection textDirection,
    bool containedInkWell = false,
    RectCallback? rectCallback,
    BorderRadius? borderRadius,
    ShapeBorder? customBorder,
    double? radius,
    VoidCallback? onRemoved,
  }) {
    // Chữ trắng: nút nền màu. Chữ sáng ở nền tối: loang nhẹ. Còn lại: đỏ gạch
    final Color ink;
    if (color.computeLuminance() > 0.95) {
      ink = Colors.white.withValues(alpha: 0.24);
    } else if (color.computeLuminance() > 0.5) {
      ink = color.withValues(alpha: 0.14);
    } else {
      ink = AppColors.mossAccent.withValues(alpha: 0.16);
    }
    final factory = _reduceMotion ? NoSplash.splashFactory : InkRipple.splashFactory;
    return factory.create(
      controller: controller,
      referenceBox: referenceBox,
      position: position,
      color: ink,
      textDirection: textDirection,
      containedInkWell: containedInkWell,
      rectCallback: rectCallback,
      borderRadius: borderRadius,
      customBorder: customBorder,
      radius: radius,
      onRemoved: onRemoved,
    );
  }
}

/// Bọc một widget bấm được để nó nhún nhẹ khi ấn.
///
/// Nút và chip tự loang màu qua theme ([StrongRipple]). Với [InkWell] và
/// [GestureDetector], phần con thường có nền đặc che mất vệt loang của Material,
/// nên lớp này tự vẽ vệt loang ở trên, cắt theo bo góc của phần con.
///
/// Không chạy khi nút bị khoá, khi người dùng đang cuộn, hoặc khi máy bật
/// chế độ giảm chuyển động.
class PressEffect extends StatefulWidget {
  final Widget child;

  const PressEffect({super.key, required this.child});

  @override
  State<PressEffect> createState() => _PressEffectState();
}

class _PressEffectState extends State<PressEffect> with TickerProviderStateMixin {
  // Nút nằm trong thẻ bấm được: chỉ phần tử trong cùng phản ứng với lần chạm đó
  static int? _claimedPointer;

  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 90),
    reverseDuration: const Duration(milliseconds: 160),
  )..addStatusListener(_onPressStatus);

  late final AnimationController _ripple = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  int? _pointer;
  Offset _origin = Offset.zero;
  double _shrink = 0;

  @override
  void dispose() {
    _press.dispose();
    _ripple.dispose();
    super.dispose();
  }

  bool get _enabled {
    final c = widget.child;
    if (c is ButtonStyleButton) return c.enabled;
    if (c is IconButton) return c.onPressed != null;
    if (c is ActionChip) return c.onPressed != null;
    if (c is ChoiceChip) return c.onSelected != null;
    if (c is InkWell) return c.onTap != null;
    return true;
  }

  // Chạm thật nhanh vẫn phải thấy nhún: đợi nhún xong mới nảy về
  void _onPressStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _pointer == null) _press.reverse();
  }

  void _down(PointerDownEvent e) {
    if (_claimedPointer == e.pointer || e.buttons != kPrimaryButton || !_enabled) return;
    _claimedPointer = e.pointer;
    if (_reduceMotion) return;

    final size = context.size ?? Size.zero;
    if (size.isEmpty) return;
    _pointer = e.pointer;
    _origin = e.localPosition;
    // Thu vào khoảng 6px dù phần tử lớn hay nhỏ, để thẻ rộng không giật
    setState(() => _shrink = (6 / size.longestSide).clamp(0.012, 0.06));
    _press.forward(from: 0);
    _ripple.forward(from: 0);
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer == _pointer && (e.localPosition - _origin).distance > kTouchSlop) _release();
  }

  void _release() {
    if (_pointer == null) return;
    _pointer = null;
    if (_press.isCompleted) _press.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    final surface = switch (child) {
      InkWell(:final child, :final borderRadius) => _Surface.of(child, borderRadius),
      GestureDetector(:final child) => _Surface.of(child, null),
      _ => null,
    };

    Widget content = child;
    if (surface != null) {
      content = CustomPaint(
        foregroundPainter: _RipplePainter(
          progress: _ripple,
          origin: () => _origin,
          surface: surface,
        ),
        // Tắt vệt loang gốc để không bị hai vệt chồng nhau
        child: Theme(
          data: Theme.of(context).copyWith(splashFactory: NoSplash.splashFactory),
          child: child,
        ),
      );
    }

    return Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: (e) {
        if (e.pointer == _pointer) _release();
      },
      onPointerCancel: (e) {
        if (e.pointer == _pointer) _release();
      },
      child: AnimatedBuilder(
        animation: _press,
        builder: (context, child) => Transform.scale(
          scale: 1 - _shrink * Curves.easeOutCubic.transform(_press.value),
          child: child,
        ),
        child: content,
      ),
    );
  }
}

/// Hình dạng và màu nền của phần con, để vệt loang khớp góc bo và đủ tương phản.
class _Surface {
  final BorderRadius radius;
  final EdgeInsets margin;
  final bool circle;
  final Color ink;

  const _Surface({
    required this.radius,
    required this.margin,
    required this.circle,
    required this.ink,
  });

  factory _Surface.of(Widget? child, BorderRadius? radius) {
    Decoration? decoration;
    EdgeInsetsGeometry? margin;
    if (child is Container) {
      decoration = child.decoration;
      margin = child.margin;
    } else if (child is AnimatedContainer) {
      decoration = child.decoration;
      margin = child.margin;
    }

    final box = decoration is BoxDecoration ? decoration : null;
    final fill = box?.color;
    final onDark = fill != null && fill.a > 0.5 && fill.computeLuminance() < 0.3;

    return _Surface(
      radius: radius ??
          box?.borderRadius?.resolve(TextDirection.ltr) ??
          BorderRadius.circular(4),
      margin: margin?.resolve(TextDirection.ltr) ?? EdgeInsets.zero,
      circle: child is CircleAvatar || box?.shape == BoxShape.circle,
      ink: onDark
          ? Colors.white.withValues(alpha: AppColors.isDark ? 0.14 : 0.24)
          : AppColors.mossAccent.withValues(alpha: 0.16),
    );
  }
}

class _RipplePainter extends CustomPainter {
  final Animation<double> progress;
  final Offset Function() origin;
  final _Surface surface;

  _RipplePainter({required this.progress, required this.origin, required this.surface})
      : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (!progress.isAnimating) return;
    final t = progress.value;
    final rect = surface.margin.deflateRect(Offset.zero & size);
    final center = origin();

    // Bán kính cuối chạm tới góc xa nhất
    final dx = math.max((center.dx - rect.left).abs(), (rect.right - center.dx).abs());
    final dy = math.max((center.dy - rect.top).abs(), (rect.bottom - center.dy).abs());
    final reach = math.sqrt(dx * dx + dy * dy);

    final spread = Curves.easeOutCubic.transform((t / 0.7).clamp(0.0, 1.0));
    final fade = 1 - ((t - 0.4) / 0.6).clamp(0.0, 1.0);

    canvas.save();
    if (surface.circle) {
      canvas.clipPath(Path()..addOval(rect));
    } else {
      canvas.clipRRect(surface.radius.toRRect(rect));
    }
    canvas.drawCircle(
      center,
      reach * spread,
      Paint()..color = surface.ink.withValues(alpha: surface.ink.a * fade),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RipplePainter old) => old.surface.ink != surface.ink || old.progress != progress;
}
