// Forza Motorsport 2023 — Sled + Car Dash Data (331 bytes)
// Offset reference: https://support.forzamotorsport.net/hc/en-us/articles/21742934024211

class ForzaData {
  // ── SLED (bytes 0‑231) ──────────────────────────────────────────────
  final bool isRaceOn;
  final int  timestampMs;

  // Engine
  final double engineMaxRpm;
  final double engineIdleRpm;
  final double currentEngineRpm;

  // Acceleration (m/s²) — world axes
  final double accelX, accelY, accelZ;

  // Velocity (m/s) — world axes
  final double velX, velY, velZ;

  // Angular velocity (rad/s)
  final double angVelX, angVelY, angVelZ;

  // Yaw / Pitch / Roll  (radians)
  final double yaw, pitch, roll;

  // Suspension travel (normalized 0‑1) — FL FR RL RR
  final double suspFL, suspFR, suspRL, suspRR;

  // Suspension travel (meters)
  final double suspVelFL, suspVelFR, suspVelRL, suspVelRR;

  // Wheel speed (rad/s)
  final double wheelSpeedFL, wheelSpeedFR, wheelSpeedRL, wheelSpeedRR;

  // Wheel slip angle (rad)
  final double wheelSlipAngleFL, wheelSlipAngleFR,
               wheelSlipAngleRL, wheelSlipAngleRR;

  // Wheel on rumble strip (0‑1)
  final double wheelOnRumbleFL, wheelOnRumbleFR,
               wheelOnRumbleRL, wheelOnRumbleRR;

  // Wheel in puddle depth (0‑1)
  final double wheelInPuddleFL, wheelInPuddleFR,
               wheelInPuddleRL, wheelInPuddleRR;

  // Surface rumble (displacement noise)
  final double surfaceRumbleFL, surfaceRumbleFR,
               surfaceRumbleRL, surfaceRumbleRR;

  // Tire slip angle (rad)
  final double tireSlipAngleFL, tireSlipAngleFR,
               tireSlipAngleRL, tireSlipAngleRR;

  // Tire combined slip
  final double tireCombinedSlipFL, tireCombinedSlipFR,
               tireCombinedSlipRL, tireCombinedSlipRR;

  // Suspension travel (m) — actual position
  final double suspTravelMetersFL, suspTravelMetersFR,
               suspTravelMetersRL, suspTravelMetersRR;

  // Car ID
  final int  carOrdinal;
  final int  carClass;       // 0=D … 7=X
  final int  carPerformanceIndex;
  final int  drivetrainType; // 0=FWD 1=RWD 2=AWD
  final int  numCylinders;

  // ── CAR DASH (bytes 232‑330) ────────────────────────────────────────
  final double posX, posY, posZ;    // position (m)

  final double speed;               // m/s
  final double power;               // watts
  final double torque;              // N·m

  // Tire temperature (°C) — FL FR RL RR
  final double tireTempFL, tireTempFR, tireTempRL, tireTempRR;

  final double boost;               // bar (turbo boost)
  final double fuel;                // 0‑1 (remaining ratio)
  final double distanceTraveled;    // m

  final double bestLap;             // s (0 = no best yet)
  final double lastLap;             // s
  final double currentLap;          // s
  final double currentRaceTime;     // s

  final int  lapNumber;
  final int  racePosition;

  // Inputs (0‑255 → normalised 0‑1 in getters)
  final int  accel;
  final int  brake;
  final int  clutch;
  final int  handbrake;

  final int  gear;       // 0=reverse, 1‑10
  final int  steer;      // –127…128 signed

  final int  normalDrivingLine;
  final int  normalAiBrakeDifference;

  // ── Computed helpers ──────────────────────────────────────────────
  double get speedKmh       => (speed * 3.6).clamp(0, 500);
  double get speedMph       => (speed * 2.237).clamp(0, 310);
  double get rpmPct         => engineMaxRpm > 0
                                ? (currentEngineRpm / engineMaxRpm).clamp(0, 1)
                                : 0;
  double get accelNorm      => accel / 255.0;
  double get brakeNorm      => brake / 255.0;
  double get clutchNorm     => clutch / 255.0;
  double get handbrakeNorm  => handbrake / 255.0;
  double get steerAngleDeg  => steer * (180.0 / 127.0);

  // Lateral + longitudinal G  (approx from world accel)
  double get lateralG       => (accelX / 9.81).clamp(-5, 5);
  double get longitudinalG  => (accelZ / 9.81).clamp(-5, 5);

  // Fuel pct
  double get fuelPct        => (fuel * 100).clamp(0, 100);

  // Tire temp colour helper  (cold=blue, optimal=green, hot=red)
  static String tireTempLabel(double t) {
    if (t < 60)  return 'FRÍA';
    if (t < 80)  return 'OK';
    if (t < 100) return 'CALIENTE';
    return 'CRÍTICA';
  }

  const ForzaData({
    required this.isRaceOn, required this.timestampMs,
    required this.engineMaxRpm, required this.engineIdleRpm,
    required this.currentEngineRpm,
    required this.accelX, required this.accelY, required this.accelZ,
    required this.velX,   required this.velY,   required this.velZ,
    required this.angVelX, required this.angVelY, required this.angVelZ,
    required this.yaw, required this.pitch, required this.roll,
    required this.suspFL, required this.suspFR,
    required this.suspRL, required this.suspRR,
    required this.suspVelFL, required this.suspVelFR,
    required this.suspVelRL, required this.suspVelRR,
    required this.wheelSpeedFL, required this.wheelSpeedFR,
    required this.wheelSpeedRL, required this.wheelSpeedRR,
    required this.wheelSlipAngleFL, required this.wheelSlipAngleFR,
    required this.wheelSlipAngleRL, required this.wheelSlipAngleRR,
    required this.wheelOnRumbleFL, required this.wheelOnRumbleFR,
    required this.wheelOnRumbleRL, required this.wheelOnRumbleRR,
    required this.wheelInPuddleFL, required this.wheelInPuddleFR,
    required this.wheelInPuddleRL, required this.wheelInPuddleRR,
    required this.surfaceRumbleFL, required this.surfaceRumbleFR,
    required this.surfaceRumbleRL, required this.surfaceRumbleRR,
    required this.tireSlipAngleFL, required this.tireSlipAngleFR,
    required this.tireSlipAngleRL, required this.tireSlipAngleRR,
    required this.tireCombinedSlipFL, required this.tireCombinedSlipFR,
    required this.tireCombinedSlipRL, required this.tireCombinedSlipRR,
    required this.suspTravelMetersFL, required this.suspTravelMetersFR,
    required this.suspTravelMetersRL, required this.suspTravelMetersRR,
    required this.carOrdinal, required this.carClass,
    required this.carPerformanceIndex, required this.drivetrainType,
    required this.numCylinders,
    required this.posX, required this.posY, required this.posZ,
    required this.speed, required this.power, required this.torque,
    required this.tireTempFL, required this.tireTempFR,
    required this.tireTempRL, required this.tireTempRR,
    required this.boost, required this.fuel, required this.distanceTraveled,
    required this.bestLap, required this.lastLap,
    required this.currentLap, required this.currentRaceTime,
    required this.lapNumber, required this.racePosition,
    required this.accel, required this.brake,
    required this.clutch, required this.handbrake,
    required this.gear, required this.steer,
    required this.normalDrivingLine, required this.normalAiBrakeDifference,
  });

  factory ForzaData.empty() => ForzaData(
    isRaceOn: false, timestampMs: 0,
    engineMaxRpm: 11000, engineIdleRpm: 1000, currentEngineRpm: 0,
    accelX: 0, accelY: 0, accelZ: 0,
    velX: 0, velY: 0, velZ: 0,
    angVelX: 0, angVelY: 0, angVelZ: 0,
    yaw: 0, pitch: 0, roll: 0,
    suspFL: 0, suspFR: 0, suspRL: 0, suspRR: 0,
    suspVelFL: 0, suspVelFR: 0, suspVelRL: 0, suspVelRR: 0,
    wheelSpeedFL: 0, wheelSpeedFR: 0, wheelSpeedRL: 0, wheelSpeedRR: 0,
    wheelSlipAngleFL: 0, wheelSlipAngleFR: 0,
    wheelSlipAngleRL: 0, wheelSlipAngleRR: 0,
    wheelOnRumbleFL: 0, wheelOnRumbleFR: 0,
    wheelOnRumbleRL: 0, wheelOnRumbleRR: 0,
    wheelInPuddleFL: 0, wheelInPuddleFR: 0,
    wheelInPuddleRL: 0, wheelInPuddleRR: 0,
    surfaceRumbleFL: 0, surfaceRumbleFR: 0,
    surfaceRumbleRL: 0, surfaceRumbleRR: 0,
    tireSlipAngleFL: 0, tireSlipAngleFR: 0,
    tireSlipAngleRL: 0, tireSlipAngleRR: 0,
    tireCombinedSlipFL: 0, tireCombinedSlipFR: 0,
    tireCombinedSlipRL: 0, tireCombinedSlipRR: 0,
    suspTravelMetersFL: 0, suspTravelMetersFR: 0,
    suspTravelMetersRL: 0, suspTravelMetersRR: 0,
    carOrdinal: 0, carClass: 0, carPerformanceIndex: 0,
    drivetrainType: 2, numCylinders: 6,
    posX: 0, posY: 0, posZ: 0,
    speed: 0, power: 0, torque: 0,
    tireTempFL: 25, tireTempFR: 25, tireTempRL: 25, tireTempRR: 25,
    boost: 0, fuel: 1, distanceTraveled: 0,
    bestLap: 0, lastLap: 0, currentLap: 0, currentRaceTime: 0,
    lapNumber: 0, racePosition: 0,
    accel: 0, brake: 0, clutch: 0, handbrake: 0,
    gear: 0, steer: 0,
    normalDrivingLine: 0, normalAiBrakeDifference: 0,
  );
}
