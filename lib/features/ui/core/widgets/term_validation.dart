import 'package:material_ui/material_ui.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class TermValidation extends StatefulWidget{
  final Function(bool accepted) onTap;
  const TermValidation({super.key, required this.onTap});

  @override
  State<TermValidation> createState() => _TermValidationState();
}

class _TermValidationState extends State<TermValidation> {
  bool _accepted = false;
  bool _termsError = true;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: (){
            setState(() {
              _accepted = !_accepted;
              _termsError = !_accepted;
              widget.onTap(_accepted);
            });
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: _accepted,
                activeColor: DefaultColors.accent,
                onChanged: (v) => setState(() {
                  _accepted = v ?? false;
                  _termsError = !_accepted;
                  widget.onTap(_accepted);
                }),
              ),
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'I accept the terms of use and the privacy policy.',
                    style: TextStyle(fontSize: 14, height: 1.5, color: DefaultColors.muted),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_termsError)
          const Padding(
            padding: EdgeInsets.only(left: 14, top: 4),
            child: Text(
              'You must accept the terms.',
              style: TextStyle(fontSize: 13, color: DefaultColors.danger),
            ),
          ),
      ],
    );
  }
}