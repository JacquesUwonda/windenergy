import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/custom_buttons.dart';
import 'package:windenergy/features/ui/core/widgets/custom_form_label.dart';
import 'package:windenergy/features/ui/core/widgets/custom_text_button.dart';
import 'package:windenergy/features/ui/core/widgets/custom_text_form_field.dart';
import 'package:windenergy/features/ui/core/widgets/headers.dart';
import 'package:windenergy/features/ui/core/widgets/hint_labels.dart';
import 'package:windenergy/features/ui/core/widgets/logo.dart';
import 'package:windenergy/config/service_locator.dart';
import 'package:windenergy/features/ui/pages/signin/signin_page_view_model.dart';
import 'package:windenergy/utils/result.dart';

class SigninPage extends StatefulWidget {
  const SigninPage({super.key});

  @override
  State<SigninPage> createState() => _SigninPageState();
}

class _SigninPageState extends State<SigninPage> {
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final signInModel = sl.get<SigninPageViewModel>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DefaultColors.background,
      body: ListenableBuilder(
        listenable: signInModel,
        builder: (BuildContext context, Widget? child) {
          return SafeArea(
            child: signInModel.running ? _buildLoader() : _buildForm(),
          );
        },
      ),
    );
  }

  void _onError() {
    if (!mounted) return;
    final reason = (signInModel.result as Error).reason;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(reason), backgroundColor: DefaultColors.danger),
    );
  }

  void _onSuccess() {
    Navigator.of(context).pushReplacementNamed("/turbines");
  }

  void _listener() {
    final result = signInModel.result;

    if (result is Success) {
      _onSuccess();
    } else if (result is Error) {
      _onError();
    }
  }

  @override
  void initState() {
    super.initState();
    signInModel.addListener(_listener);
  }

  Widget _buildLoader() {
    return Center(
      child: SizedBox(
        height: 22,
        width: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: DefaultColors.accent,
        ),
      ),
    );
  }

  Widget _buildForm() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 72),
            child: Form(
              key: _formKey,
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Logo(),
                    const SizedBox(height: 16),
                    Header1(text: "Welcome to windenergy"),
                    const SizedBox(height: 16),
                    HintLabel1(
                      text: "Sign-in to monitor your wind turbines in realtime",
                    ),
                    const SizedBox(height: 32),
                    CustomFormLabel(text: "E-mail"),
                    const SizedBox(height: 6),
                    EmailFormField(controller: emailCtrl),
                    const SizedBox(height: 20),
                    CustomFormLabel(text: "Password"),
                    const SizedBox(height: 6),
                    PasswordFormField(controller: passwordCtrl),
                    const SizedBox(height: 8),
                    CustomTextButton(
                      text: "Recover password",
                      onPressed: () {},
                    ),
                    Expanded(child: SizedBox()),
                    CustomFilledButton(
                      text: "Sign-In",
                      onPressed: () {
                        final valid = _formKey.currentState!.validate();
                        if (valid) {
                          signInModel.signIn(
                            email: emailCtrl.text,
                            password: passwordCtrl.text,
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Don't have an account ?",
                          style: TextStyle(
                            fontSize: 14,
                            color: DefaultColors.muted,
                          ),
                        ),
                        const SizedBox(width: 6),
                        CustomTextButton(
                          text: "Sign-Up",
                          onPressed: () {
                            Navigator.of(context)
                                .pushReplacementNamed("/signup");
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
