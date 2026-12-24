import 'dart:math';

import 'package:flutter/material.dart';

/// The look of the azkar book: parchment and leather. Dark mode keeps the
/// same book by lamplight, so that it does not glare.
class PaperColors {
  final Color desk, page, pageEdge, ink, faded, gold, leather, onLeather;

  const PaperColors._(this.desk, this.page, this.pageEdge, this.ink, this.faded,
      this.gold, this.leather, this.onLeather);

  static const _day = PaperColors._(
      Color(0xFFD9C9A3),
      Color(0xFFF3E6C4),
      Color(0xFFDFC791),
      Color(0xFF38260F),
      Color(0xFF6E5A38),
      Color(0xFF9C7430),
      Color(0xFF4A2C18),
      Color(0xFFF0DCA8));

  static const _night = PaperColors._(
      Color(0xFF000000),
      Color(0xFF211A10),
      Color(0xFF14100A),
      Color(0xFFE6D5AC),
      Color(0xFFAD9B74),
      Color(0xFF9F7D42),
      Color(0xFF1B1109),
      Color(0xFFDCC48C));

  static PaperColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _night : _day;
}

/// The eight-pointed star made of two squares.
Path starPath(Offset center, double radius) {
  final path = Path();
  for (var i = 0; i < 16; i++) {
    // The inner points are where the two squares cross.
    final r = i.isEven ? radius : radius * cos(pi / 4) / cos(pi / 8);
    final angle = i * pi / 8 - pi / 2;
    final point = center + Offset(cos(angle), sin(angle)) * r;
    i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
  }
  return path..close();
}

/// A leather bar with a faint star lattice and a scalloped lower edge.
class PaperAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget> actions;

  const PaperAppBar({super.key, required this.title, this.actions = const []});

  static const _scallop = 10.0;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + _scallop);

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    return AppBar(
      title: Text(title),
      actions: actions,
      foregroundColor: colors.onLeather,
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: kToolbarHeight,
      bottom: const PreferredSize(
          preferredSize: Size.fromHeight(_scallop), child: SizedBox()),
      flexibleSpace: CustomPaint(
          painter: _LeatherPainter(colors), child: const SizedBox.expand()),
    );
  }
}

class _LeatherPainter extends CustomPainter {
  final PaperColors colors;

  const _LeatherPainter(this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final base = size.height - PaperAppBar._scallop;
    final count = (size.width / 30).round();
    final width = size.width / count;
    final shape = Path()..lineTo(0, base);
    for (var i = 0; i < count; i++) {
      shape.quadraticBezierTo(
          (i + 0.5) * width, size.height + 4, (i + 1) * width, base);
    }
    shape
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(shape, Paint()..color = colors.leather);

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = colors.gold.withValues(alpha: 0.18);
    canvas.save();
    canvas.clipPath(shape);
    for (var x = 0.0; x < size.width + 44; x += 44) {
      for (var y = 0.0; y < base; y += 44) {
        canvas.drawPath(starPath(Offset(x, y), 17), line);
      }
    }
    canvas.restore();
    canvas.drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = colors.gold);
  }

  @override
  bool shouldRepaint(_LeatherPainter old) => old.colors != colors;
}

/// A sheet of a scroll: a rod above and below, shaded edges and a ruled frame.
class ScrollSheet extends StatelessWidget {
  final Widget child;

  const ScrollSheet({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    return CustomPaint(
      painter: _ScrollPainter(colors),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
        child: child,
      ),
    );
  }
}

class _ScrollPainter extends CustomPainter {
  final PaperColors colors;

  const _ScrollPainter(this.colors);

  static const _rod = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    final sheet =
        Rect.fromLTRB(8, _rod / 2, size.width - 8, size.height - _rod / 2);
    canvas.drawRect(
        sheet,
        Paint()
          ..shader = LinearGradient(colors: [
            colors.pageEdge,
            colors.page,
            colors.page,
            colors.pageEdge,
          ], stops: const [
            0,
            0.12,
            0.88,
            1
          ]).createShader(sheet));

    final rule = Paint()
      ..style = PaintingStyle.stroke
      ..color = colors.gold;
    final frame = Rect.fromLTRB(
        sheet.left + 7, sheet.top + 13, sheet.right - 7, sheet.bottom - 13);
    canvas.drawRect(frame, rule..strokeWidth = 1.2);
    canvas.drawRect(frame.deflate(4), rule..strokeWidth = 0.5);
    for (final corner in [
      frame.topLeft,
      frame.topRight,
      frame.bottomLeft,
      frame.bottomRight
    ]) {
      canvas.drawPath(starPath(corner, 8), Paint()..color = colors.page);
      canvas.drawPath(starPath(corner, 8), rule..strokeWidth = 1);
    }

    for (final top in [0.0, size.height - _rod]) {
      final rod = Rect.fromLTWH(0, top, size.width, _rod);
      canvas.drawRRect(
          RRect.fromRectAndRadius(rod, const Radius.circular(_rod / 2)),
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [colors.pageEdge, colors.gold, colors.leather],
            ).createShader(rod));
    }
  }

  @override
  bool shouldRepaint(_ScrollPainter old) => old.colors != colors;
}

/// A number inside an eight-pointed star, solid once [filled].
class StarBadge extends StatelessWidget {
  final String label;

  final bool filled;

  const StarBadge(this.label, {super.key, this.filled = false});

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    return CustomPaint(
      painter: _StarPainter(colors.gold, filled),
      child: SizedBox.square(
        dimension: 44,
        child: Center(
            child:
                Text(label,
                    style: TextStyle(
                        color: filled ? colors.desk : colors.ink,
                        fontSize: 15))),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  final Color color;

  final bool filled;

  const _StarPainter(this.color, this.filled);

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
      starPath(size.center(Offset.zero), size.width / 2),
      Paint()
        ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = color);

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.color != color || old.filled != filled;
}
