import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/custom_card.dart';

class MetricCard1 extends StatelessWidget{
  final String label;
  final String value;
  final String unit;
  const MetricCard1({super.key, required this.label, required this.value, required this.unit});

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 13, color: DefaultColors.muted)),
          const SizedBox(height: 4),
          Text(value, style: GoogleFonts.inter(fontSize: 30, fontWeight: FontWeight.w700)),
          Text(unit, style: GoogleFonts.inter(fontSize: 13, color: DefaultColors.muted)),
        ],
      ),
    );
  }
}