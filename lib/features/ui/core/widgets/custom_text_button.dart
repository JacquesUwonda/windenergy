import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class CustomTextButton extends StatelessWidget {
  final String text;
  final void Function()? onPressed;
  const CustomTextButton({super.key, this.text = "", this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: DefaultColors.accent,
        padding: const EdgeInsets.symmetric(vertical: 8),
        minimumSize: const Size(0, 44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class CancelTextButton extends StatelessWidget {
  final String text;
  final void Function()? onPressed;
  const CancelTextButton({super.key, this.text = "Cancel", this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: DefaultColors.muted,
        minimumSize: const Size(0, 44),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    );
  }
}
