import 'package:material_ui/material_ui.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/ui_utils/ui_utils.dart';

class TotalPowerCard extends StatelessWidget{
  final double kw;
  const TotalPowerCard({super.key, this.kw = 0});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: DefaultColors.ink, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total power at this moment', style: TextStyle(fontSize: 13, color: Color(0xFFB9D4D6))),
          const SizedBox(height: 4),
          Text(
            '${UiUtils.fmtNum(kw)} kW',
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ],
      ),
    );
  }
}