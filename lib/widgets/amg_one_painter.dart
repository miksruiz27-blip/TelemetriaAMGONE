import 'dart:math' as math;
import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════════
//  AMG ONE Speedometer Painter
//  Replicates the W11 F1-derived digital cluster aesthetic:
//  • Dark carbon background
//  • Central speed in large white numerals
//  • Red/orange RPM arc with tick marks
//  • Gear indicator bottom-left, mode top-right
//  • Horizontal boost bar (hybrid)
//  • Rev warning flash zone
// ═══════════════════════════════════════════════════════════════════
class AmgOnePainter extends CustomPainter {
  final double speedKmh;
  final double rpmPct;       // 0‑1
  final double maxRpm;
  final double currentRpm;
  final int    gear;          // 0=R 1‑10
  final double accelNorm;    // 0‑1
  final double brakeNorm;    // 0‑1
  final double fuelPct;
  final double boostBar;     // turbo boost in bar
  final bool   isRaceOn;

  const AmgOnePainter({
    required this.speedKmh,
    required this.rpmPct,
    required this.maxRpm,
    required this.currentRpm,
    required this.gear,
    required this.accelNorm,
    required this.brakeNorm,
    required this.fuelPct,
    required this.boostBar,
    required this.isRaceOn,
  });

  // ── colour constants ─────────────────────────────────────────────
  static const _bg         = Color(0xFF050508);
  static const _carbon1    = Color(0xFF0D0D10);
  static const _carbon2    = Color(0xFF111115);
  static const _rpmTrack   = Color(0xFF1A1A1F);
  static const _rpmNormal  = Color(0xFFE84020);   // AMG red-orange
  static const _rpmWarn    = Color(0xFFFF2200);   // redline
  static const _rpmCaution = Color(0xFFFFAA00);   // shift point
  static const _white      = Color(0xFFFFFFFF);
  static const _dimWhite   = Color(0xCCFFFFFF);
  static const _grey       = Color(0xFF505060);
  static const _hybrid     = Color(0xFF00C87A);   // EQ green

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width  / 2;
    final cy = size.height / 2;
    final r  = math.min(cx, cy) * 0.88;

    _drawBackground(canvas, size, cx, cy);
    _drawCarbonTexture(canvas, size);
    _drawRpmArc(canvas, cx, cy, r);
    _drawTicks(canvas, cx, cy, r);
    _drawSpeedNumerals(canvas, cx, cy, size);
    _drawGearIndicator(canvas, size);
    _drawInputBars(canvas, size);
    _drawHybridBar(canvas, size);
    _drawFuelIndicator(canvas, size);
    _drawRpmDigital(canvas, size);
  }

  // ── Background ────────────────────────────────────────────────────
  void _drawBackground(Canvas canvas, Size s, double cx, double cy) {
    canvas.drawRect(Rect.fromLTWH(0, 0, s.width, s.height),
        Paint()..color = _bg);

    // Subtle radial vignette
    final vignette = RadialGradient(
      colors: [Colors.transparent, Colors.black.withOpacity(0.55)],
      stops: const [0.55, 1.0],
    ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: cx));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, s.width, s.height),
      Paint()..shader = vignette,
    );
  }

  // ── Carbon fibre grid (very subtle) ──────────────────────────────
  void _drawCarbonTexture(Canvas canvas, Size s) {
    final p = Paint()
      ..color  = _carbon2.withOpacity(0.18)
      ..strokeWidth = 0.5
      ..style  = PaintingStyle.stroke;
    const step = 18.0;
    for (double x = 0; x < s.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, s.height), p);
    }
    for (double y = 0; y < s.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(s.width, y), p);
    }
  }

  // ── RPM arc ───────────────────────────────────────────────────────
  void _drawRpmArc(Canvas canvas, double cx, double cy, double r) {
    const startAngle = math.pi * 0.75;   // bottom-left  (225°)
    const sweepTotal = math.pi * 1.50;   // 270° sweep

    // Track (dark)
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      startAngle, sweepTotal, false,
      Paint()
        ..color       = _rpmTrack
        ..style       = PaintingStyle.stroke
        ..strokeWidth = r * 0.082
        ..strokeCap   = StrokeCap.butt,
    );

    // Caution zone (last 15% — yellow)
    final cautionStart = startAngle + sweepTotal * 0.85;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      cautionStart, sweepTotal * 0.08, false,
      Paint()
        ..color       = _rpmCaution.withOpacity(0.55)
        ..style       = PaintingStyle.stroke
        ..strokeWidth = r * 0.082
        ..strokeCap   = StrokeCap.butt,
    );

    // Redline zone (last 7%)
    final redlineStart = startAngle + sweepTotal * 0.93;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      redlineStart, sweepTotal * 0.07, false,
      Paint()
        ..color       = _rpmWarn.withOpacity(0.75)
        ..style       = PaintingStyle.stroke
        ..strokeWidth = r * 0.082
        ..strokeCap   = StrokeCap.butt,
    );

    if (rpmPct <= 0) return;

    // Active sweep with gradient simulation (dark red → bright red)
    final activeSweep = sweepTotal * rpmPct.clamp(0, 1);
    final arcColor = rpmPct > 0.93
        ? _rpmWarn
        : rpmPct > 0.85
            ? Color.lerp(_rpmNormal, _rpmCaution, (rpmPct - 0.85) / 0.08)!
            : _rpmNormal;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      startAngle, activeSweep, false,
      Paint()
        ..color       = arcColor
        ..style       = PaintingStyle.stroke
        ..strokeWidth = r * 0.082
        ..strokeCap   = StrokeCap.butt,
    );

    // Bright leading edge dot
    final tipAngle = startAngle + activeSweep;
    final tipX = cx + math.cos(tipAngle) * r;
    final tipY = cy + math.sin(tipAngle) * r;
    canvas.drawCircle(
      Offset(tipX, tipY), r * 0.048,
      Paint()..color = arcColor.withOpacity(0.9),
    );
  }

  // ── Tick marks + RPM labels ───────────────────────────────────────
  void _drawTicks(Canvas canvas, double cx, double cy, double r) {
    const startAngle = math.pi * 0.75;
    const sweepTotal = math.pi * 1.50;
    const majorCount = 11;   // 0 1 2 … 10 (×1000 rpm)
    const minorCount = 4;    // minor ticks between majors

    final majorPaint = Paint()
      ..color       = _dimWhite
      ..strokeWidth = 1.8
      ..strokeCap   = StrokeCap.round;
    final minorPaint = Paint()
      ..color       = _grey
      ..strokeWidth = 0.8
      ..strokeCap   = StrokeCap.round;

    for (int i = 0; i < majorCount; i++) {
      final angle = startAngle + sweepTotal * (i / (majorCount - 1));
      _drawTick(canvas, cx, cy, r, angle, r * 0.13, majorPaint);

      // RPM label
      if (i % 2 == 0) {
        final lx = cx + math.cos(angle) * (r * 0.68);
        final ly = cy + math.sin(angle) * (r * 0.68);
        _drawText(canvas, '${i * 1}', lx, ly,
            fontSize: r * 0.095, color: _grey);
      }

      // Minor ticks between majors
      if (i < majorCount - 1) {
        for (int j = 1; j <= minorCount; j++) {
          final mAngle = startAngle +
              sweepTotal * ((i + j / (minorCount + 1)) / (majorCount - 1));
          _drawTick(canvas, cx, cy, r, mAngle, r * 0.07, minorPaint);
        }
      }
    }
  }

  void _drawTick(Canvas canvas, double cx, double cy, double r,
      double angle, double len, Paint paint) {
    final outerX = cx + math.cos(angle) * (r + r * 0.055);
    final outerY = cy + math.sin(angle) * (r + r * 0.055);
    final innerX = cx + math.cos(angle) * (r + r * 0.055 - len);
    final innerY = cy + math.sin(angle) * (r + r * 0.055 - len);
    canvas.drawLine(Offset(outerX, outerY), Offset(innerX, innerY), paint);
  }

  // ── Central speed numerals ────────────────────────────────────────
  void _drawSpeedNumerals(Canvas canvas, double cx, double cy, Size s) {
    final speed = speedKmh.clamp(0, 400).toStringAsFixed(0);

    // Large speed
    _drawText(canvas, speed, cx, cy - s.height * 0.04,
        fontSize: s.height * 0.22,
        color: _white,
        fontWeight: FontWeight.w200);

    // km/h label
    _drawText(canvas, 'km/h', cx, cy + s.height * 0.145,
        fontSize: s.height * 0.052,
        color: _grey);

    // Central hub circle
    canvas.drawCircle(
      Offset(cx, cy),
      s.height * 0.03,
      Paint()..color = _carbon1,
    );
    canvas.drawCircle(
      Offset(cx, cy),
      s.height * 0.03,
      Paint()
        ..color       = _grey.withOpacity(0.5)
        ..style       = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
  }

  // ── Gear indicator (bottom-left) ──────────────────────────────────
  void _drawGearIndicator(Canvas canvas, Size s) {
    final gearStr = gear == 0 ? 'R' : '$gear';
    final gx = s.width  * 0.22;
    final gy = s.height * 0.72;

    // Background pill
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(gx, gy),
          width: s.width * 0.18, height: s.height * 0.13),
      Radius.circular(s.height * 0.025),
    );
    canvas.drawRRect(rect,
        Paint()..color = _rpmNormal.withOpacity(rpmPct > 0.88 ? 0.9 : 0.15));
    canvas.drawRRect(rect,
        Paint()
          ..color       = _rpmNormal.withOpacity(0.6)
          ..style       = PaintingStyle.stroke
          ..strokeWidth = 0.8);

    _drawText(canvas, gearStr, gx, gy,
        fontSize: s.height * 0.085,
        color: rpmPct > 0.88 ? _white : _rpmNormal,
        fontWeight: FontWeight.w300);
  }

  // ── Throttle / Brake input bars (bottom-right) ────────────────────
  void _drawInputBars(Canvas canvas, Size s) {
    final bx = s.width * 0.80;
    final by = s.height * 0.62;
    final barW = s.width * 0.06;
    final barH = s.height * 0.22;
    final gap  = s.width * 0.05;

    void drawBar(double x, double y, double fill,
        Color activeColor, String label) {
      // Track
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x - barW / 2, y, barW, barH),
            const Radius.circular(3)),
        Paint()..color = _rpmTrack,
      );
      // Fill (grows upward)
      if (fill > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(
                  x - barW / 2, y + barH * (1 - fill), barW, barH * fill),
              const Radius.circular(3)),
          Paint()..color = activeColor,
        );
      }
      _drawText(canvas, label, x, y + barH + s.height * 0.04,
          fontSize: s.height * 0.045, color: _grey);
    }

    drawBar(bx - gap / 2, by, accelNorm, _hybrid, 'ACC');
    drawBar(bx + gap / 2, by, brakeNorm, _rpmNormal, 'FRE');
  }

  // ── Hybrid boost bar (bottom centre) ─────────────────────────────
  void _drawHybridBar(Canvas canvas, Size s) {
    final barY = s.height * 0.88;
    final barL = s.width  * 0.20;
    final barW = s.width  * 0.46;
    final barH = s.height * 0.025;
    final boostFill = (boostBar / 2.5).clamp(0.0, 1.0); // max ~2.5 bar

    // Background
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(barL, barY, barW, barH),
          Radius.circular(barH / 2)),
      Paint()..color = _rpmTrack,
    );

    // Fill
    if (boostFill > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(barL, barY, barW * boostFill, barH),
            Radius.circular(barH / 2)),
        Paint()..color = _hybrid.withOpacity(0.85),
      );
    }

    _drawText(canvas, 'HYBRID / EQ BOOST', s.width / 2, barY + barH + s.height * 0.035,
        fontSize: s.height * 0.04, color: _hybrid.withOpacity(0.7));
  }

  // ── Fuel (top-right) ──────────────────────────────────────────────
  void _drawFuelIndicator(Canvas canvas, Size s) {
    final fx = s.width * 0.82;
    final fy = s.height * 0.14;
    final fuelColor = fuelPct < 15
        ? _rpmWarn
        : fuelPct < 30
            ? _rpmCaution
            : _dimWhite;

    _drawText(canvas, 'FUEL', fx, fy,
        fontSize: s.height * 0.042, color: _grey);
    _drawText(canvas, '${fuelPct.toStringAsFixed(0)}%', fx, fy + s.height * 0.07,
        fontSize: s.height * 0.065, color: fuelColor,
        fontWeight: FontWeight.w300);
  }

  // ── Digital RPM readout (top-left) ───────────────────────────────
  void _drawRpmDigital(Canvas canvas, Size s) {
    final rx = s.width * 0.18;
    final ry = s.height * 0.14;

    _drawText(canvas, 'RPM', rx, ry,
        fontSize: s.height * 0.042, color: _grey);
    _drawText(canvas, currentRpm.toStringAsFixed(0), rx, ry + s.height * 0.07,
        fontSize: s.height * 0.065, color: _dimWhite,
        fontWeight: FontWeight.w300);
  }

  // ── Text helper ───────────────────────────────────────────────────
  void _drawText(Canvas canvas, String text, double x, double y,
      {required double fontSize,
      required Color color,
      FontWeight fontWeight = FontWeight.w400}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize:   fontSize,
          color:      color,
          fontWeight: fontWeight,
          letterSpacing: fontSize * 0.04,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
  }

  @override
  bool shouldRepaint(AmgOnePainter old) =>
      old.speedKmh     != speedKmh     ||
      old.rpmPct       != rpmPct       ||
      old.gear         != gear         ||
      old.accelNorm    != accelNorm    ||
      old.brakeNorm    != brakeNorm    ||
      old.fuelPct      != fuelPct      ||
      old.boostBar     != boostBar;
}
