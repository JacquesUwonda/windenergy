import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class CustomCard extends StatelessWidget {
  final Widget? child;
  final void Function()? onTap;
  final EdgeInsetsGeometry padding;
  const CustomCard({
    super.key,
    this.padding = const EdgeInsets.all(16),
    this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: DefaultColors.divider),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
