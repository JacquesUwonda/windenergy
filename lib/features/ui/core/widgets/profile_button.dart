import 'package:material_ui/material_ui.dart';
import 'package:windenergy/features/domain/entities/profile.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class ProfileButton extends StatelessWidget{
  final Profile profile;
  final void Function()? onTap;
  const ProfileButton({super.key, this.onTap, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Material(
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: CircleAvatar(
          radius: 22,
          backgroundColor: DefaultColors.accent,
          child: Text(
            profile.initials,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}