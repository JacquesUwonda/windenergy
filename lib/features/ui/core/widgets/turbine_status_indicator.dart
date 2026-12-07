import 'package:material_ui/material_ui.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class TurbineStatusIndicator extends StatelessWidget{
  final String label;
  final bool online;
  final Color _background;
  final Color _foreground;
  const TurbineStatusIndicator({
    super.key,
    this.label = "",
    this.online=false
  }):_background = online? DefaultColors.successBg : const Color(0xFFE8ECEC),
        _foreground = online? DefaultColors.successFg : const Color(0xFF3B4F52)
  ;

  @override
  Widget build(BuildContext context) {
    return  Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: _background, borderRadius: BorderRadius.circular(99)),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _foreground),
      ),
    );
  }
}