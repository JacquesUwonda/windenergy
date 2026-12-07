import 'package:material_ui/material_ui.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class PairingStep extends StatelessWidget {
  const PairingStep({super.key, required this.label, this.done = false, this.active = false, this.last = false});
  final String label;
  final bool done;
  final bool active;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final highlighted = done || active;
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? DefaultColors.accent : Colors.white,
            border: Border.all(color: highlighted ? DefaultColors.accent : DefaultColors.border, width: 2),
          ),
          child: done
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : active
              ? Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: DefaultColors.accent),
          )
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: highlighted ? DefaultColors.ink : DefaultColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}