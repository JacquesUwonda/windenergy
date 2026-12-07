import 'dart:async';

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/custom_card.dart';

enum PairingState { waiting, validated, expired }

class PairingStatusCard extends StatefulWidget{
  final String code;
  final bool validation;
  final int expiringDelaySec;

  const PairingStatusCard({
    super.key,
    this.validation = false,
    this.expiringDelaySec = 4,
    required this.code
  });

  @override
  State<PairingStatusCard> createState() => _PairingStatusCardState();
}

class _PairingStatusCardState extends State<PairingStatusCard> {
  
  int currentDelaySec = 0;
  Timer? _timer;
  PairingState _state = PairingState.waiting;

  String _fmtExpiringDelay(int currentDelaySec){
    final minutes = (currentDelaySec ~/ 60).toString().padLeft(2, '0');
    final seconds = (currentDelaySec % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  void _start() {
    _timer?.cancel();
    _state = PairingState.waiting;
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    currentDelaySec--;
    setState(() {
      currentDelaySec = currentDelaySec.isNegative ? 0 : currentDelaySec;
      if (currentDelaySec == 0 && _state == PairingState.waiting) {
        _state = PairingState.expired;
        _timer?.cancel();
      }
    });
  }

  (String, String, Widget) _content(PairingState state){
    return switch (state) {
      PairingState.waiting => (
      'En attente de validation…',
      'Code valable encore ${_fmtExpiringDelay(currentDelaySec)}',
      const SizedBox(
        width: 32,
        height: 32,
        child: CircularProgressIndicator(strokeWidth: 4, color: DefaultColors.accent),
      ),
      ),
      PairingState.validated => (
      'Éolienne validée',
      'Association confirmée',
      const Icon(Icons.check_circle, size: 32, color: DefaultColors.accent),
      ),
      PairingState.expired => (
      'Code expiré',
      'Générez un nouveau code pour continuer.',
      const Icon(Icons.timer_off_outlined, size: 32, color: DefaultColors.danger),
      ),
    };
  }

  @override
  void didUpdateWidget(PairingStatusCard old) {
    super.didUpdateWidget(old);
    if (old.code != widget.code && !widget.validation) {
      _start();
    } else if(widget.validation){
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    currentDelaySec = widget.expiringDelaySec;
    _start();
  }

  @override
  Widget build(BuildContext context) {
    if(widget.validation && currentDelaySec > 0){
      _state = PairingState.validated;
    }
    final (String title, String subtitle, Widget leading) = _content(_state);

    return CustomCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(subtitle, style: GoogleFonts.inter(fontSize: 13, color: DefaultColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}