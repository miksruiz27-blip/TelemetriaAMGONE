import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/forza_udp_service.dart';
import '../widgets/amg_one_painter.dart';

class SpeedometerScreen extends StatelessWidget {
  const SpeedometerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final svc = context.watch<ForzaUdpService>();
    final d   = svc.data;

    return Scaffold(
      backgroundColor: const Color(0xFF050508),
      body: SafeArea(
        child: Column(
          children: [
            // ── Status bar ──────────────────────────────────────────
            _StatusBar(svc: svc),

            // ── Main speedometer ────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: AmgOnePainter(
                        speedKmh:   d.speedKmh,
                        rpmPct:     d.rpmPct,
                        maxRpm:     d.engineMaxRpm,
                        currentRpm: d.currentEngineRpm,
                        gear:       d.gear,
                        accelNorm:  d.accelNorm,
                        brakeNorm:  d.brakeNorm,
                        fuelPct:    d.fuelPct,
                        boostBar:   d.boost,
                        isRaceOn:   d.isRaceOn,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Bottom strip: position + lap + time ─────────────────
            _RaceStrip(d: d),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ── Tiny status bar ──────────────────────────────────────────────────
class _StatusBar extends StatelessWidget {
  final ForzaUdpService svc;
  const _StatusBar({required this.svc});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 8, height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: svc.connected ? const Color(0xFF00C87A) : Colors.red,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              svc.statusMsg,
              style: const TextStyle(
                color: Color(0xFF505060),
                fontSize: 11,
                fontFamily: 'monospace',
              ),
            ),
          ),
          Text(
            '${svc.packets} pkts',
            style: const TextStyle(
              color: Color(0xFF303040),
              fontSize: 11,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}

// ── Race info strip ───────────────────────────────────────────────────
class _RaceStrip extends StatelessWidget {
  final dynamic d; // ForzaData
  const _RaceStrip({required this.d});

  String _fmtTime(double s) {
    if (s <= 0) return '--:--.---';
    final m = (s / 60).floor();
    final sec = s - m * 60;
    return '$m:${sec.toStringAsFixed(3).padLeft(6, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF1E1E28), width: 0.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _Strip('POSICIÓN', 'P${d.racePosition}',
              color: const Color(0xFFE84020)),
          _Strip('VUELTA', '${d.lapNumber}'),
          _Strip('T. ACTUAL', _fmtTime(d.currentLap.toDouble()),
              mono: true),
          _Strip('MEJOR', _fmtTime(d.bestLap.toDouble()),
              color: const Color(0xFF00C87A), mono: true),
        ],
      ),
    );
  }
}

class _Strip extends StatelessWidget {
  final String label, value;
  final Color  color;
  final bool   mono;
  const _Strip(this.label, this.value,
      {this.color = const Color(0xCCFFFFFF), this.mono = false});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(label,
              style: const TextStyle(
                  color: Color(0xFF505060), fontSize: 10,
                  letterSpacing: 1)),
          const SizedBox(height: 3),
          Text(value,
              style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontFamily: mono ? 'monospace' : null,
                  fontWeight: FontWeight.w300)),
        ],
      );
}
