import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/forza_udp_service.dart';
import '../models/forza_data.dart';

class TelemetryScreen extends StatelessWidget {
  const TelemetryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final d = context.watch<ForzaUdpService>().data;

    return Scaffold(
      backgroundColor: const Color(0xFF07070C),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
          children: [
            _Section('MOVIMIENTO', [
              _Row2(
                _DataCard('VELOCIDAD',  '${d.speedKmh.toStringAsFixed(1)} km/h'),
                _DataCard('MARCHA',     _gearStr(d.gear),
                    accent: const Color(0xFFE84020)),
              ),
              _Row3(
                _DataCard('VEL. X', '${d.velX.toStringAsFixed(2)} m/s'),
                _DataCard('VEL. Y', '${d.velY.toStringAsFixed(2)} m/s'),
                _DataCard('VEL. Z', '${d.velZ.toStringAsFixed(2)} m/s'),
              ),
              _Row2(
                _DataCard('G LATERAL',     '${d.lateralG.toStringAsFixed(3)} G'),
                _DataCard('G LONGITUDINAL','${d.longitudinalG.toStringAsFixed(3)} G'),
              ),
              _GForceWidget(d),
            ]),

            _Section('MOTOR', [
              _Row2(
                _DataCard('RPM',
                    '${d.currentEngineRpm.toStringAsFixed(0)}',
                    sub: 'máx ${d.engineMaxRpm.toStringAsFixed(0)}'),
                _DataCard('RPM RALENTÍ',
                    '${d.engineIdleRpm.toStringAsFixed(0)} rpm'),
              ),
              _Row3(
                _DataCard('POTENCIA', '${(d.power / 1000).toStringAsFixed(1)} kW'),
                _DataCard('TORQUE',   '${d.torque.toStringAsFixed(0)} Nm'),
                _DataCard('BOOST',    '${d.boost.toStringAsFixed(2)} bar'),
              ),
              _Row2(
                _DataCard('CILINDROS',  '${d.numCylinders}'),
                _DataCard('TRACCIÓN',   _driveStr(d.drivetrainType)),
              ),
              _RpmBar(d),
            ]),

            _Section('ENTRADAS DEL PILOTO', [
              _InputBar('ACELERADOR', d.accelNorm,  const Color(0xFF00C87A)),
              _InputBar('FRENO',      d.brakeNorm,  const Color(0xFFE84020)),
              _InputBar('EMBRAGUE',   d.clutchNorm, const Color(0xFF4488FF)),
              _InputBar('FRENO DE MANO', d.handbrakeNorm, const Color(0xFFFFAA00)),
              _SteeringWidget(d.steerAngleDeg),
            ]),

            _Section('NEUMÁTICOS — TEMPERATURA', [
              _TireGrid(d),
            ]),

            _Section('NEUMÁTICOS — SLIP / GRIP', [
              _Row2(
                _DataCard('DESLIZ COMB FL',
                    d.tireCombinedSlipFL.toStringAsFixed(3)),
                _DataCard('DESLIZ COMB FR',
                    d.tireCombinedSlipFR.toStringAsFixed(3)),
              ),
              _Row2(
                _DataCard('DESLIZ COMB RL',
                    d.tireCombinedSlipRL.toStringAsFixed(3)),
                _DataCard('DESLIZ COMB RR',
                    d.tireCombinedSlipRR.toStringAsFixed(3)),
              ),
              _Row2(
                _DataCard('ÁNGULO SLIP FL',
                    '${d.tireSlipAngleFL.toStringAsFixed(3)} rad'),
                _DataCard('ÁNGULO SLIP FR',
                    '${d.tireSlipAngleFR.toStringAsFixed(3)} rad'),
              ),
              _Row2(
                _DataCard('ÁNGULO SLIP RL',
                    '${d.tireSlipAngleRL.toStringAsFixed(3)} rad'),
                _DataCard('ÁNGULO SLIP RR',
                    '${d.tireSlipAngleRR.toStringAsFixed(3)} rad'),
              ),
            ]),

            _Section('SUSPENSIÓN', [
              _SuspensionBars(d),
              const SizedBox(height: 8),
              _Row2(
                _DataCard('VEL. SUSP FL',
                    '${d.suspVelFL.toStringAsFixed(3)} m/s'),
                _DataCard('VEL. SUSP FR',
                    '${d.suspVelFR.toStringAsFixed(3)} m/s'),
              ),
              _Row2(
                _DataCard('VEL. SUSP RL',
                    '${d.suspVelRL.toStringAsFixed(3)} m/s'),
                _DataCard('VEL. SUSP RR',
                    '${d.suspVelRR.toStringAsFixed(3)} m/s'),
              ),
              _Row2(
                _DataCard('VIAJE FL',
                    '${d.suspTravelMetersFL.toStringAsFixed(4)} m'),
                _DataCard('VIAJE FR',
                    '${d.suspTravelMetersFR.toStringAsFixed(4)} m'),
              ),
              _Row2(
                _DataCard('VIAJE RL',
                    '${d.suspTravelMetersRL.toStringAsFixed(4)} m'),
                _DataCard('VIAJE RR',
                    '${d.suspTravelMetersRR.toStringAsFixed(4)} m'),
              ),
            ]),

            _Section('VELOCIDAD DE RUEDAS', [
              _Row2(
                _DataCard('RUEDA FL',
                    '${d.wheelSpeedFL.toStringAsFixed(2)} rad/s'),
                _DataCard('RUEDA FR',
                    '${d.wheelSpeedFR.toStringAsFixed(2)} rad/s'),
              ),
              _Row2(
                _DataCard('RUEDA RL',
                    '${d.wheelSpeedRL.toStringAsFixed(2)} rad/s'),
                _DataCard('RUEDA RR',
                    '${d.wheelSpeedRR.toStringAsFixed(2)} rad/s'),
              ),
            ]),

            _Section('DINÁMICA / ORIENTACIÓN', [
              _Row3(
                _DataCard('YAW',   '${d.yaw.toStringAsFixed(4)}'),
                _DataCard('PITCH', '${d.pitch.toStringAsFixed(4)}'),
                _DataCard('ROLL',  '${d.roll.toStringAsFixed(4)}'),
              ),
              _Row3(
                _DataCard('VEL ANG X', '${d.angVelX.toStringAsFixed(3)}'),
                _DataCard('VEL ANG Y', '${d.angVelY.toStringAsFixed(3)}'),
                _DataCard('VEL ANG Z', '${d.angVelZ.toStringAsFixed(3)}'),
              ),
            ]),

            _Section('POSICIÓN EN CIRCUITO', [
              _Row3(
                _DataCard('X', '${d.posX.toStringAsFixed(1)} m'),
                _DataCard('Y', '${d.posY.toStringAsFixed(1)} m'),
                _DataCard('Z', '${d.posZ.toStringAsFixed(1)} m'),
              ),
              _Row2(
                _DataCard('DISTANCIA', '${d.distanceTraveled.toStringAsFixed(0)} m'),
                _DataCard('POSICIÓN',  'P${d.racePosition}',
                    accent: const Color(0xFFE84020)),
              ),
            ]),

            _Section('TIEMPOS', [
              _Row2(
                _DataCard('VUELTA ACTUAL', _fmtTime(d.currentLap),
                    mono: true),
                _DataCard('MEJOR VUELTA',  _fmtTime(d.bestLap),
                    mono: true, accent: const Color(0xFF00C87A)),
              ),
              _Row2(
                _DataCard('ÚLTIMA VUELTA', _fmtTime(d.lastLap),    mono: true),
                _DataCard('TIEMPO CARRERA', _fmtTime(d.currentRaceTime), mono: true),
              ),
              _Row2(
                _DataCard('VUELTA Nº', '${d.lapNumber}'),
                _DataCard('COMBUSTIBLE', '${d.fuelPct.toStringAsFixed(1)}%',
                    accent: d.fuelPct < 20 ? const Color(0xFFE84020) : null),
              ),
            ]),

            _Section('COCHE', [
              _Row3(
                _DataCard('ORDINAL',   '${d.carOrdinal}'),
                _DataCard('CLASE',     _classStr(d.carClass)),
                _DataCard('PI',        '${d.carPerformanceIndex}'),
              ),
            ]),

            _Section('SUPERFICIE', [
              _Row2(
                _DataCard('RUMBLE FL', d.surfaceRumbleFL.toStringAsFixed(3)),
                _DataCard('RUMBLE FR', d.surfaceRumbleFR.toStringAsFixed(3)),
              ),
              _Row2(
                _DataCard('RUMBLE RL', d.surfaceRumbleRL.toStringAsFixed(3)),
                _DataCard('RUMBLE RR', d.surfaceRumbleRR.toStringAsFixed(3)),
              ),
              _Row2(
                _DataCard('CHARCO FL',
                    '${(d.wheelInPuddleFL * 100).toStringAsFixed(0)}%'),
                _DataCard('CHARCO FR',
                    '${(d.wheelInPuddleFR * 100).toStringAsFixed(0)}%'),
              ),
              _Row2(
                _DataCard('CHARCO RL',
                    '${(d.wheelInPuddleRL * 100).toStringAsFixed(0)}%'),
                _DataCard('CHARCO RR',
                    '${(d.wheelInPuddleRR * 100).toStringAsFixed(0)}%'),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

// ── Helpers ──────────────────────────────────────────────────────────
String _gearStr(int g) => g == 0 ? 'R' : '$g';
String _fmtTime(double s) {
  if (s <= 0) return '--:--.---';
  final m   = (s / 60).floor();
  final sec = s - m * 60;
  return '$m:${sec.toStringAsFixed(3).padLeft(6, '0')}';
}
String _driveStr(int t) => ['FWD', 'RWD', 'AWD'][t.clamp(0, 2)];
String _classStr(int c) =>
    ['D', 'C', 'B', 'A', 'S1', 'S2', 'X'][c.clamp(0, 6)];

// ── Section header ────────────────────────────────────────────────────
class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section(this.title, this.children);

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Row(children: [
            Container(width: 3, height: 12,
                color: const Color(0xFFE84020),
                margin: const EdgeInsets.only(right: 8)),
            Text(title,
                style: const TextStyle(
                    color: Color(0xFF606075),
                    fontSize: 11,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w500)),
          ]),
          const SizedBox(height: 6),
          const Divider(color: Color(0xFF1A1A22), height: 1),
          const SizedBox(height: 8),
          ...children,
        ],
      );
}

// ── Data card ─────────────────────────────────────────────────────────
class _DataCard extends StatelessWidget {
  final String label, value;
  final Color? accent;
  final bool   mono;
  const _DataCard(this.label, this.value,
      {this.accent, this.mono = false, String? sub})
      : _sub = sub;
  final String? _sub;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF0D0D15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: accent?.withOpacity(0.25) ?? const Color(0xFF1A1A22),
              width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    color: Color(0xFF505065),
                    fontSize: 9,
                    letterSpacing: 0.8)),
            const SizedBox(height: 3),
            Text(value,
                style: TextStyle(
                    color:      accent ?? const Color(0xCCFFFFFF),
                    fontSize:   15,
                    fontFamily: mono ? 'monospace' : null,
                    fontWeight: FontWeight.w300)),
            if (_sub != null)
              Text(_sub!,
                  style: const TextStyle(
                      color: Color(0xFF404055), fontSize: 9)),
          ],
        ),
      );
}

// ── 2-column row ──────────────────────────────────────────────────────
class _Row2 extends StatelessWidget {
  final Widget a, b;
  const _Row2(this.a, this.b);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Expanded(child: a),
          const SizedBox(width: 6),
          Expanded(child: b),
        ]),
      );
}

// ── 3-column row ──────────────────────────────────────────────────────
class _Row3 extends StatelessWidget {
  final Widget a, b, c;
  const _Row3(this.a, this.b, this.c);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Expanded(child: a),
          const SizedBox(width: 6),
          Expanded(child: b),
          const SizedBox(width: 6),
          Expanded(child: c),
        ]),
      );
}

// ── RPM progress bar ──────────────────────────────────────────────────
class _RpmBar extends StatelessWidget {
  final ForzaData d;
  const _RpmBar(this.d);

  @override
  Widget build(BuildContext context) {
    final pct = d.rpmPct;
    final color = pct > 0.93
        ? const Color(0xFFFF2200)
        : pct > 0.85
            ? const Color(0xFFFFAA00)
            : const Color(0xFFE84020);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${d.currentEngineRpm.toStringAsFixed(0)} / ${d.engineMaxRpm.toStringAsFixed(0)} rpm',
            style: const TextStyle(color: Color(0xFF505065), fontSize: 10)),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 10,
            backgroundColor: const Color(0xFF1A1A22),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ]),
    );
  }
}

// ── Input progress bar ────────────────────────────────────────────────
class _InputBar extends StatelessWidget {
  final String label;
  final double value;
  final Color  color;
  const _InputBar(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: const TextStyle(
                    color: Color(0xFF505065), fontSize: 10)),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: const Color(0xFF1A1A22),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 38,
            child: Text('${(value * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                    color: color, fontSize: 10,
                    fontFamily: 'monospace')),
          ),
        ]),
      );
}

// ── Tire temperature grid (colour-coded) ─────────────────────────────
class _TireGrid extends StatelessWidget {
  final ForzaData d;
  const _TireGrid(this.d);

  @override
  Widget build(BuildContext context) => Column(children: [
        Row(children: [
          Expanded(child: _TireCard('FL', d.tireTempFL)),
          const SizedBox(width: 6),
          Expanded(child: _TireCard('FR', d.tireTempFR)),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: _TireCard('RL', d.tireTempRL)),
          const SizedBox(width: 6),
          Expanded(child: _TireCard('RR', d.tireTempRR)),
        ]),
      ]);
}

class _TireCard extends StatelessWidget {
  final String pos;
  final double temp;
  const _TireCard(this.pos, this.temp);

  Color _color() {
    if (temp < 50)  return const Color(0xFF4488FF); // cold
    if (temp < 70)  return const Color(0xFF44BBFF);
    if (temp < 85)  return const Color(0xFF00C87A); // optimal
    if (temp < 100) return const Color(0xFFFFAA00); // warm
    return const Color(0xFFFF3300);                  // hot
  }

  @override
  Widget build(BuildContext context) {
    final c = _color();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: c.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.withOpacity(0.4), width: 0.8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(pos,
              style: TextStyle(
                  color: c, fontSize: 12, fontWeight: FontWeight.w500)),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${temp.toStringAsFixed(1)}°C',
                style: TextStyle(
                    color: c, fontSize: 16, fontWeight: FontWeight.w300)),
            Text(ForzaData.tireTempLabel(temp),
                style: TextStyle(
                    color: c.withOpacity(0.6), fontSize: 9)),
          ]),
        ],
      ),
    );
  }
}

// ── Suspension travel bars ────────────────────────────────────────────
class _SuspensionBars extends StatelessWidget {
  final ForzaData d;
  const _SuspensionBars(this.d);

  @override
  Widget build(BuildContext context) {
    bar(String label, double v) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [
            SizedBox(
                width: 50,
                child: Text(label,
                    style: const TextStyle(
                        color: Color(0xFF505065), fontSize: 10))),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: ((v + 1) / 2).clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: const Color(0xFF1A1A22),
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF4488FF)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 48,
              child: Text(v.toStringAsFixed(3),
                  style: const TextStyle(
                      color: Color(0xFF4488FF),
                      fontSize: 10,
                      fontFamily: 'monospace')),
            ),
          ]),
        );

    return Column(children: [
      bar('FL', d.suspFL),
      bar('FR', d.suspFR),
      bar('RL', d.suspRL),
      bar('RR', d.suspRR),
    ]);
  }
}

// ── G-Force visual dot ────────────────────────────────────────────────
class _GForceWidget extends StatelessWidget {
  final ForzaData d;
  const _GForceWidget(this.d);

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 6),
        height: 140,
        decoration: BoxDecoration(
          color: const Color(0xFF0D0D15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF1A1A22), width: 0.5),
        ),
        child: CustomPaint(
          painter: _GForcePainter(
              lat:  d.lateralG.clamp(-2.5, 2.5),
              lon:  d.longitudinalG.clamp(-2.5, 2.5)),
        ),
      );
}

class _GForcePainter extends CustomPainter {
  final double lat, lon;
  const _GForcePainter({required this.lat, required this.lon});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width  / 2;
    final cy = size.height / 2;
    final r  = (size.height / 2) * 0.82;

    // Rings
    for (final frac in [0.33, 0.67, 1.0]) {
      canvas.drawCircle(Offset(cx, cy), r * frac,
          Paint()
            ..color       = const Color(0xFF1A1A28)
            ..style       = PaintingStyle.stroke
            ..strokeWidth = 0.5);
    }

    // Cross
    canvas.drawLine(Offset(cx - r, cy), Offset(cx + r, cy),
        Paint()..color = const Color(0xFF1A1A28)..strokeWidth = 0.5);
    canvas.drawLine(Offset(cx, cy - r), Offset(cx, cy + r),
        Paint()..color = const Color(0xFF1A1A28)..strokeWidth = 0.5);

    // Dot
    final dx = cx + (lat  / 2.5) * r;
    final dy = cy - (lon  / 2.5) * r;
    canvas.drawCircle(Offset(dx, dy), 7,
        Paint()..color = const Color(0xFFE84020));

    // Labels
    void lbl(String t, double x, double y) {
      final tp = TextPainter(
        text: TextSpan(text: t,
            style: const TextStyle(
                color: Color(0xFF404055), fontSize: 9)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
    }

    lbl('${lat.toStringAsFixed(2)}G', cx, cy + r + 14);
    lbl('${lon.toStringAsFixed(2)}G', cx + r + 22, cy);
  }

  @override
  bool shouldRepaint(_GForcePainter old) =>
      old.lat != lat || old.lon != lon;
}

// ── Steering angle widget ─────────────────────────────────────────────
class _SteeringWidget extends StatelessWidget {
  final double angleDeg;
  const _SteeringWidget(this.angleDeg);

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 6),
        height: 90,
        decoration: BoxDecoration(
          color: const Color(0xFF0D0D15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF1A1A22), width: 0.5),
        ),
        child: CustomPaint(
          painter: _SteeringPainter(angleDeg),
        ),
      );
}

class _SteeringPainter extends CustomPainter {
  final double angleDeg;
  const _SteeringPainter(this.angleDeg);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width  / 2;
    final cy = size.height / 2;
    final r  = (size.height / 2) * 0.72;
    final a  = angleDeg * (3.14159 / 180);

    // Circle
    canvas.drawCircle(Offset(cx, cy), r,
        Paint()
          ..color       = const Color(0xFF1A1A28)
          ..style       = PaintingStyle.stroke
          ..strokeWidth = 1.2);

    // Spoke
    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx + r * 0.85 * -a.clamp(-1, 1),
             cy - r * 0.85 * (1 - (a * a).clamp(0, 1))),
      Paint()
        ..color       = const Color(0xFFE84020)
        ..strokeWidth = 2
        ..strokeCap   = StrokeCap.round,
    );

    // Angle text
    final tp = TextPainter(
      text: TextSpan(text: '${angleDeg.toStringAsFixed(1)}°',
          style: const TextStyle(
              color: Color(0xFF606075), fontSize: 11,
              fontFamily: 'monospace')),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy + r + 6));
  }

  @override
  bool shouldRepaint(_SteeringPainter old) => old.angleDeg != angleDeg;
}
