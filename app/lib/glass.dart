import 'dart:ui' as ui show Gradient;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const ink = Color(0xff061431);
const navy = Color(0xff042454);
const muted = Color(0xff364962);
const ice = Color(0xffeff9ff);

ThemeData verifyTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: navy).copyWith(
    primary: navy,
    onSurface: ink,
    surface: ice,
    onSurfaceVariant: muted,
    error: const Color(0xffaa1524),
  );
  final base = ThemeData(colorScheme: scheme, fontFamily: 'Roboto');
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: const BorderSide(color: Colors.white, width: 1.5),
  );
  return base.copyWith(
    textTheme: base.textTheme
        .apply(bodyColor: ink, displayColor: ink)
        .copyWith(
          titleMedium: const TextStyle(
            fontSize: 18,
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w700,
            letterSpacing: -.4,
            color: ink,
          ),
          bodySmall: const TextStyle(
            fontSize: 13,
            fontFamily: 'Roboto',
            height: 1.38,
            color: muted,
          ),
        ),
    dialogTheme: const DialogThemeData(backgroundColor: ice),
    popupMenuTheme: PopupMenuThemeData(
      color: ice,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xaaffffff),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(borderSide: const BorderSide(color: navy)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 54),
        textStyle: base.textTheme.titleMedium,
        backgroundColor: Colors.white54,
        side: const BorderSide(color: Colors.white, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style:
          FilledButton.styleFrom(
            minimumSize: const Size(0, 56),
            backgroundColor: navy,
            textStyle: const TextStyle(
              fontSize: 18,
              fontFamily: 'Roboto',
              fontWeight: FontWeight.bold,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            elevation: 5,
            shadowColor: const Color(0x66003d67),
          ).copyWith(
            backgroundBuilder: (context, states, child) => DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0x66ffffff), width: 1.5),
                gradient: states.contains(WidgetState.disabled)
                    ? null
                    : const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xff10487c), navy, Color(0xff00143b)],
                        stops: [0, .24, 1],
                      ),
              ),
              child: child,
            ),
          ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: ink,
    ),
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key, this.size = 40});
  final double size;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Frame the shield from the supplied vertical lockup.
      ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          widthFactor: .57,
          heightFactor: .7,
          child: Image.asset(
            'assets/verify.png',
            height: size * 1.43,
            width: size * 1.43,
            cacheWidth: 360,
            excludeFromSemantics: true,
          ),
        ),
      ),
      SizedBox(width: size * .12),
      Text(
        'VeriFy',
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: size * .67,
          letterSpacing: -size * .035,
        ),
      ),
    ],
  );
}

class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 26,
    this.blur = 14,
  });
  final Widget child;
  final double radius, blur;
  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: const [
          BoxShadow(
            color: Color(0x29035e85),
            blurStyle: BlurStyle.outer,
            blurRadius: 18,
            offset: Offset(0, 8),
            spreadRadius: -4,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: corners,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: corners,
              border: Border.all(color: const Color(0xe6ffffff), width: 1.4),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0x88ffffff),
                  Color(0x59ffffff),
                  Color(0x77e2f7ff),
                  Color(0x99ffffff),
                ],
                stops: [0, .35, .82, 1],
              ),
            ),
            child: Material(type: MaterialType.transparency, child: child),
          ),
        ),
      ),
    );
  }
}

class WavePage extends StatelessWidget {
  const WavePage({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark.copyWith(
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
    child: Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(child: CustomPaint(painter: _Waves())),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: child,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Waves extends CustomPainter {
  const _Waves();
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.45, -.18),
          radius: .85,
          colors: [Colors.white, Color(0xfff1faff), Color(0xffd4f1fc)],
        ).createShader(rect),
    );
    canvas.translate(0, size.height);
    canvas.scale(size.width / 400, size.height.clamp(0, 940) / 850);
    void ribbon(Path path, Offset start, Offset end, List<Color> colors) {
      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(
            start,
            end,
            colors,
            List.generate(colors.length, (i) => i / (colors.length - 1)),
          ),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = const Color(0x99ffffff),
      );
    }

    ribbon(
      Path()
        ..moveTo(-5, -50)
        ..cubicTo(100, -200, 220, -60, 405, -245)
        ..lineTo(405, 5)
        ..lineTo(-5, 5),
      const Offset(205, -147),
      const Offset(265, -29),
      const [
        Color(0xffcefffa),
        Color(0xff7aeee6),
        Color(0xff0bbdc8),
        Color(0xffabfff6),
      ],
    );
    ribbon(
      Path()
        ..moveTo(-5, -18)
        ..cubicTo(180, -49, 255, -223, 405, -218)
        ..lineTo(405, 5)
        ..lineTo(-5, 5),
      const Offset(205, -163),
      const Offset(265, -45),
      const [
        Color(0xffa4fffa),
        Color(0xff28eee1),
        Color(0xff00bbb6),
        Color(0xff009cae),
        Color(0xff5af1e7),
      ],
    );
    ribbon(
      Path()
        ..moveTo(-5, -90)
        ..cubicTo(145, -177, 220, -42, 405, -198)
        ..lineTo(405, 5)
        ..lineTo(-5, 5),
      const Offset(205, -109),
      const Offset(265, 9),
      const [
        Color(0x36ffffff),
        Color(0xad85fff5),
        Color(0xee00afba),
        Color(0xff91fff4),
      ],
    );
    ribbon(
      Path()
        ..moveTo(55, 5)
        ..cubicTo(199, -94, 280, -16, 405, -137)
        ..lineTo(405, 5),
      const Offset(205, -53),
      const Offset(265, 65),
      const [Color(0x33ffffff), Color(0x99a7fffa), Color(0x9900becb)],
    );
  }

  @override
  bool shouldRepaint(_Waves oldDelegate) => false;
}

class GlassSelector extends StatelessWidget {
  const GlassSelector({
    super.key,
    required this.selected,
    required this.labels,
    required this.onChanged,
    this.icons,
  }) : assert(labels.length > 1);
  final int selected;
  final List<String> labels;
  final List<IconData>? icons;
  final ValueChanged<int>? onChanged;
  @override
  Widget build(BuildContext context) {
    final nav = icons != null;
    return Glass(
      radius: 40,
      blur: nav ? 10 : 14,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedAlign(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 340),
                curve: Curves.easeOutBack,
                alignment: AlignmentDirectional(
                  2 * selected / (labels.length - 1) - 1,
                  0,
                ),
                child: FractionallySizedBox(
                  widthFactor: 1 / labels.length,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(36),
                      border: Border.all(color: Colors.white),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: nav
                            ? const [Color(0xe6d7fffa), Color(0xb342f4df)]
                            : const [Colors.white, Color(0xcceefaff)],
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x30004e71),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < labels.length; i++)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: i == selected,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(36),
                        onTap: onChanged == null
                            ? null
                            : () {
                                if (i != selected) {
                                  HapticFeedback.selectionClick();
                                  onChanged!(i);
                                }
                              },
                        child: Container(
                          alignment: Alignment.center,
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(
                            vertical: 7,
                            horizontal: 3,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (nav) Icon(icons![i], size: 25, color: ink),
                              Text(
                                labels[i],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: ink,
                                  fontSize: nav ? 13 : 16,
                                  fontWeight: i == selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  letterSpacing: -.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key});
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(22, 14, 22, 20),
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 40,
        letterSpacing: -1.5,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}
