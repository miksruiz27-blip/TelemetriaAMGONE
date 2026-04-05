import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../models/forza_data.dart';

class ForzaUdpService extends ChangeNotifier {
  RawDatagramSocket? _socket;
  ForzaData _data = ForzaData.empty();
  bool _connected = false;
  String _statusMsg = 'Desconectado';
  int _packetsReceived = 0;
  String _localIp = '';
  int _port = 5300;

  ForzaData get data          => _data;
  bool       get connected     => _connected;
  String     get statusMsg     => _statusMsg;
  int        get packets       => _packetsReceived;
  String     get localIp       => _localIp;
  int        get port          => _port;

  // ── Start listening ───────────────────────────────────────────────
  Future<void> start({int port = 5300}) async {
    await stop();
    _port = port;

    try {
      _localIp = await _getLocalIp();
      _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, port);
      _connected  = true;
      _statusMsg  = 'Escuchando en $_localIp:$port';
      notifyListeners();

      _socket!.listen((event) {
        if (event == RawSocketEvent.read) {
          final dg = _socket!.receive();
          if (dg != null && dg.data.length >= 331) {
            _data = _parse(dg.data);
            _packetsReceived++;
            notifyListeners();
          }
        }
      });
    } catch (e) {
      _statusMsg  = 'Error: $e';
      _connected  = false;
      notifyListeners();
    }
  }

  Future<void> stop() async {
    _socket?.close();
    _socket     = null;
    _connected  = false;
    _statusMsg  = 'Desconectado';
    notifyListeners();
  }

  Future<String> _getLocalIp() async {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLinkLocal: false,
    );
    for (final iface in interfaces) {
      for (final addr in iface.addresses) {
        if (!addr.isLoopback) return addr.address;
      }
    }
    return '0.0.0.0';
  }

  // ── Packet parser (331-byte Sled + Car Dash) ─────────────────────
  ForzaData _parse(Uint8List b) {
    final d = ByteData.sublistView(b);
    // Helper — safe readers
    f32(int o) {
      if (o + 4 > b.length) return 0.0;
      final v = d.getFloat32(o, Endian.little);
      return v.isFinite ? v : 0.0;
    }
    i32(int o)  => o + 4 <= b.length ? d.getInt32(o,   Endian.little) : 0;
    u32(int o)  => o + 4 <= b.length ? d.getUint32(o,  Endian.little) : 0;
    u8(int o)   => o     < b.length  ? d.getUint8(o)                  : 0;
    i8(int o)   => o     < b.length  ? d.getInt8(o)                   : 0;

    return ForzaData(
      // ── SLED ───────────────────────────────────────────────────
      isRaceOn:             i32(0) == 1,
      timestampMs:          u32(4),
      engineMaxRpm:         f32(8),
      engineIdleRpm:        f32(12),
      currentEngineRpm:     f32(16),
      accelX:               f32(20),
      accelY:               f32(24),
      accelZ:               f32(28),
      velX:                 f32(32),
      velY:                 f32(36),
      velZ:                 f32(40),
      angVelX:              f32(44),
      angVelY:              f32(48),
      angVelZ:              f32(52),
      yaw:                  f32(56),   // actually stored as f32 but documented as s8
      pitch:                f32(60),
      roll:                 f32(64),
      suspFL:               f32(68),
      suspFR:               f32(72),
      suspRL:               f32(76),
      suspRR:               f32(80),
      suspVelFL:            f32(84),
      suspVelFR:            f32(88),
      suspVelRL:            f32(92),
      suspVelRR:            f32(96),
      wheelSpeedFL:         f32(100),
      wheelSpeedFR:         f32(104),
      wheelSpeedRL:         f32(108),
      wheelSpeedRR:         f32(112),
      wheelSlipAngleFL:     f32(116),
      wheelSlipAngleFR:     f32(120),
      wheelSlipAngleRL:     f32(124),
      wheelSlipAngleRR:     f32(128),
      wheelOnRumbleFL:      f32(132),
      wheelOnRumbleFR:      f32(136),
      wheelOnRumbleRL:      f32(140),
      wheelOnRumbleRR:      f32(144),
      wheelInPuddleFL:      f32(148),
      wheelInPuddleFR:      f32(152),
      wheelInPuddleRL:      f32(156),
      wheelInPuddleRR:      f32(160),
      surfaceRumbleFL:      f32(164),
      surfaceRumbleFR:      f32(168),
      surfaceRumbleRL:      f32(172),
      surfaceRumbleRR:      f32(176),
      tireSlipAngleFL:      f32(180),
      tireSlipAngleFR:      f32(184),
      tireSlipAngleRL:      f32(188),
      tireSlipAngleRR:      f32(192),
      tireCombinedSlipFL:   f32(196),
      tireCombinedSlipFR:   f32(200),
      tireCombinedSlipRL:   f32(204),
      tireCombinedSlipRR:   f32(208),
      suspTravelMetersFL:   f32(212),
      suspTravelMetersFR:   f32(216),
      suspTravelMetersRL:   f32(220),
      suspTravelMetersRR:   f32(224),
      carOrdinal:           i32(228),
      carClass:             i32(232),
      carPerformanceIndex:  i32(236),
      drivetrainType:       i32(240),
      numCylinders:         i32(244),
      // ── CAR DASH (offset 232 in full packet, but after Sled=232 bytes) ─
      // In the 331-byte packet the Car Dash starts at byte 232
      posX:                 f32(248),
      posY:                 f32(252),
      posZ:                 f32(256),
      speed:                f32(260),
      power:                f32(264),
      torque:               f32(268),
      tireTempFL:           f32(272),
      tireTempFR:           f32(276),
      tireTempRL:           f32(280),
      tireTempRR:           f32(284),
      boost:                f32(288),
      fuel:                 f32(292),
      distanceTraveled:     f32(296),
      bestLap:              f32(300),
      lastLap:              f32(304),
      currentLap:           f32(308),
      currentRaceTime:      f32(312),
      lapNumber:            b.length > 316 ? d.getUint16(316, Endian.little) : 0,
      racePosition:         b.length > 318 ? u8(318) : 0,
      accel:                b.length > 319 ? u8(319) : 0,
      brake:                b.length > 320 ? u8(320) : 0,
      clutch:               b.length > 321 ? u8(321) : 0,
      handbrake:            b.length > 322 ? u8(322) : 0,
      gear:                 b.length > 323 ? u8(323) : 0,
      steer:                b.length > 324 ? i8(324) : 0,
      normalDrivingLine:    b.length > 325 ? u8(325) : 0,
      normalAiBrakeDifference: b.length > 326 ? u8(326) : 0,
    );
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
