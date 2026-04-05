import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/forza_udp_service.dart';

class ConnectionScreen extends StatefulWidget {
  const ConnectionScreen({super.key});

  @override
  State<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends State<ConnectionScreen> {
  final _portController = TextEditingController(text: '5300');
  bool _starting = false;

  static const _kBg     = Color(0xFF050508);
  static const _kCard   = Color(0xFF0D0D15);
  static const _kBorder = Color(0xFF1A1A28);
  static const _kRed    = Color(0xFFE84020);
  static const _kGreen  = Color(0xFF00C87A);
  static const _kGrey   = Color(0xFF505065);

  @override
  void dispose() {
    _portController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final svc = context.watch<ForzaUdpService>();

    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // ── Logo / Title ───────────────────────────────────────
              Row(children: [
                Container(
                  width: 4, height: 32,
                  color: _kRed,
                  margin: const EdgeInsets.only(right: 14),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('FORZA DASHBOARD',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w300,
                          letterSpacing: 3)),
                  Text('AMG ONE EDITION',
                      style: TextStyle(
                          color: _kRed,
                          fontSize: 11,
                          letterSpacing: 4)),
                ]),
              ]),

              const SizedBox(height: 48),

              // ── Instructions card ─────────────────────────────────
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Label('CONFIGURACIÓN EN FORZA MOTORSPORT 2023'),
                    const SizedBox(height: 12),
                    _Step('1', 'Menú → HUD y Gameplay → Telemetría de datos'),
                    _Step('2', 'Activar "Datos de UDP" → ON'),
                    _Step('3', 'IP de destino: la IP de tu celular (se muestra abajo al conectar)'),
                    _Step('4', 'Puerto: el mismo que pongas aquí'),
                    _Step('5', 'Formato de datos: "Sled" (seleccionarlo)'),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Port input ────────────────────────────────────────
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Label('PUERTO UDP'),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _portController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(5),
                      ],
                      style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'monospace',
                          fontSize: 22,
                          fontWeight: FontWeight.w300),
                      decoration: InputDecoration(
                        hintText: '5300',
                        hintStyle: TextStyle(color: _kGrey),
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: _kBorder)),
                        focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: _kRed)),
                        suffixText: 'puerto',
                        suffixStyle: TextStyle(color: _kGrey, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // ── Status ────────────────────────────────────────────
              if (svc.connected) ...[
                _Card(
                  color: _kGreen.withOpacity(0.07),
                  border: _kGreen.withOpacity(0.3),
                  child: Row(children: [
                    Container(
                        width: 8, height: 8,
                        decoration: const BoxDecoration(
                            shape: BoxShape.circle, color: _kGreen)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Label('ESCUCHANDO EN'),
                            const SizedBox(height: 4),
                            Text(svc.statusMsg,
                                style: const TextStyle(
                                    color: _kGreen,
                                    fontSize: 14,
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.w300)),
                            const SizedBox(height: 2),
                            Text('→ Introduce esta IP en Forza',
                                style: TextStyle(
                                    color: _kGreen.withOpacity(0.6),
                                    fontSize: 11)),
                          ]),
                    ),
                  ]),
                ),
                const SizedBox(height: 8),
              ],

              const Spacer(),

              // ── Connect / Disconnect button ───────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: svc.connected
                    ? OutlinedButton(
                        onPressed: () => svc.stop(),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: _kRed.withOpacity(0.5)),
                          foregroundColor: _kRed,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('DESCONECTAR',
                            style: TextStyle(letterSpacing: 2, fontSize: 13)),
                      )
                    : ElevatedButton(
                        onPressed: _starting ? null : _connect,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _kRed,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: _kRed.withOpacity(0.3),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: _starting
                            ? const SizedBox(
                                width: 18, height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white))
                            : const Text('CONECTAR',
                                style: TextStyle(
                                    letterSpacing: 3, fontSize: 13)),
                      ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _connect() async {
    final port = int.tryParse(_portController.text) ?? 5300;
    setState(() => _starting = true);
    await context.read<ForzaUdpService>().start(port: port);
    if (mounted) setState(() => _starting = false);
  }
}

// ── Shared small widgets ─────────────────────────────────────────────
class _Card extends StatelessWidget {
  final Widget child;
  final Color? color, border;
  const _Card({required this.child, this.color, this.border});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:  color ?? const Color(0xFF0D0D15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: border ?? const Color(0xFF1A1A28), width: 0.5),
        ),
        child: child,
      );
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          color: Color(0xFF505065),
          fontSize: 9,
          letterSpacing: 1.5));
}

class _Step extends StatelessWidget {
  final String num, text;
  const _Step(this.num, this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 18, height: 18,
            alignment: Alignment.center,
            margin: const EdgeInsets.only(right: 10, top: 1),
            decoration: BoxDecoration(
              border: Border.all(
                  color: const Color(0xFFE84020).withOpacity(0.4)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(num,
                style: const TextStyle(
                    color: Color(0xFFE84020), fontSize: 10)),
          ),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: Color(0xFF8888A0),
                    fontSize: 12,
                    height: 1.5)),
          ),
        ]),
      );
}
