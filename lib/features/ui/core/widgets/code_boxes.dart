import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class CodeBoxes extends StatelessWidget {
  final String code;
  final bool dimmed;

  const CodeBoxes({super.key, required this.code, required this.dimmed});

  @override
  Widget build(BuildContext context) {
    final chars = code.split('');
    Widget row(List<String> part) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < part.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Container(
            width: 52,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: DefaultColors.border),
            ),
            child: Text(
              part[i],
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: dimmed ? DefaultColors.border : DefaultColors.ink,
              ),
            ),
          ),
        ],
      ],
    );
    return Semantics(
      label: 'Security code : ${chars.join(' ')}',
      child: ExcludeSemantics(
        child: Column(
          children: [
            row(chars.take(5).toList()),
            const SizedBox(height: 8),
            row(chars.skip(5).toList()),
          ],
        ),
      ),
    );
  }
}
