import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class Header1 extends StatelessWidget {
  final String text;
  const Header1({super.key, this.text = ""});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.15,
        color: DefaultColors.ink,
      ),
    );
  }
}

class Header2 extends StatelessWidget {
  final String text;
  const Header2({super.key, this.text = ""});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.15,
        color: DefaultColors.ink,
      ),
    );
  }
}
