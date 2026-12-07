import 'package:material_ui/material_ui.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class MetricIndicator extends StatelessWidget{
  final String label;
  final String value;
  const MetricIndicator({super.key, this.label = "", this.value=""});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: DefaultColors.muted)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      ],
    );
  }
}