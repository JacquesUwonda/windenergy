import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class CustomFormLabel extends StatelessWidget {
  final String text;
  const CustomFormLabel({super.key, this.text = ""});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: DefaultColors.ink,
        ),
      ),
    );
  }
}
