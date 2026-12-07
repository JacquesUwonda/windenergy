import 'package:material_ui/material_ui.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class CustomTextFormField extends StatelessWidget{
  final TextEditingController? controller;
  final String hintText;
  final TextInputType? textInputType;
  final Iterable<String>? autofillHints;
  final bool obscureText;
  final String? Function(String?)? validator;
  const CustomTextFormField({
    super.key,
    this.hintText = "",
    this.obscureText = false,
    this.autofillHints,
    this.textInputType,
    this.controller,
    this.validator
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
    return   TextFormField(
      controller: controller,
      keyboardType: textInputType,
      obscureText: obscureText,
      textInputAction: TextInputAction.next,
      autofillHints: autofillHints,
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: border(DefaultColors.border),
        focusedBorder: border(DefaultColors.accent, 2),
        errorBorder: border(DefaultColors.danger),
        focusedErrorBorder: border(DefaultColors.danger, 2),
      ),
      validator: validator,
    );
  }
}

class EmailFormField extends CustomTextFormField{
  EmailFormField({
    super.key,
    super.controller
  }):super(
      autofillHints: const [AutofillHints.email],
      hintText: "email",
      obscureText: false,
      textInputType: TextInputType.emailAddress,
      validator: (v) {
        final value = v?.trim() ?? '';
        if (value.isEmpty) return 'Enter your email address.';
        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
          return 'Invalid email address.';
        }
        return null;
      }
  );
}

class PasswordFormField extends CustomTextFormField{
  final bool confirmed;
  PasswordFormField({
    super.key,
    super.controller,
    this.confirmed = true,
  }):super(
      autofillHints: const [AutofillHints.email],
      hintText: "password",
      obscureText: true,
      validator: (v) => (v == null || v.isEmpty) ? 'Enter your password.' : (confirmed? null : 'The passwords are not the same'),
  );
}

class StringFormField extends CustomTextFormField{
  StringFormField({
    super.key,
    super.controller,
    super.hintText
  }):super(
    autofillHints: const [AutofillHints.email],
    obscureText: false,
    textInputType: TextInputType.emailAddress,
    validator: (v) => (v == null || v.isEmpty) ? 'The field is empty.' : null
  );
}

