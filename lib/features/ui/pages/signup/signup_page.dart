import 'package:material_ui/material_ui.dart' hide BackButton;
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/custom_buttons.dart';
import 'package:windenergy/features/ui/core/widgets/custom_form_label.dart';
import 'package:windenergy/features/ui/core/widgets/custom_text_button.dart';
import 'package:windenergy/features/ui/core/widgets/custom_text_form_field.dart';
import 'package:windenergy/features/ui/core/widgets/headers.dart';
import 'package:windenergy/features/ui/core/widgets/hint_labels.dart';
import 'package:windenergy/features/ui/core/widgets/term_validation.dart';
import 'package:windenergy/config/service_locator.dart';


import 'package:windenergy/features/ui/pages/signup/signup_page_view_model.dart';
import 'package:windenergy/utils/result.dart';class SignupPage extends StatefulWidget{
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final fullNameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final signUpModel = sl.get<SignupPageViewModel>();
  bool _termAccepted = false;
  bool _passwordConfirmed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: DefaultColors.background,
        body: ListenableBuilder(
            listenable: signUpModel,
            builder: (BuildContext context, Widget? child){
              return SafeArea(child: signUpModel.running? _buildLoader():_buildForm());
            }
        )
    );
  }

  void _onError(){
    if(!mounted) return;
    final reason = (signUpModel.result as Error).reason;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(reason),
          backgroundColor: DefaultColors.danger,
        )
    );
  }

  void _onSuccess(){
    Navigator.of(context).pushReplacementNamed("/turbines");
  }

  void _listener(){
    final result = signUpModel.result;

    if(result is Success){
      _onSuccess();
    } else if(result is Error){
      _onError();
    }
  }

  @override
  void initState() {
    super.initState();
    signUpModel.addListener(_listener);
  }

  Widget _buildLoader(){
    return Center(
      child: SizedBox(
        height: 22,
        width: 22,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: DefaultColors.accent),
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
                      BackButton(onPressed: (){
                        Navigator.of(context).pushReplacementNamed("/");
                      },),
                      const SizedBox(height: 16),
                      Header2(text: "New account"),
                      const SizedBox(height: 16),
                      HintLabel1(text: "A few pieces of information are all it takes to monitor your wind turbines."),
                      const SizedBox(height: 32),
                      CustomFormLabel(text: "Full name"),
                      const SizedBox(height: 6),
                      StringFormField(hintText: "First and family name", controller: fullNameCtrl,),
                      const SizedBox(height: 20),
                      CustomFormLabel(text: "E-mail"),
                      const SizedBox(height: 6),
                      EmailFormField(controller: emailCtrl,),
                      const SizedBox(height: 20),
                      CustomFormLabel(text: "Password"),
                      const SizedBox(height: 6),
                      PasswordFormField(controller: passwordCtrl,),
                      const SizedBox(height: 20),
                      CustomFormLabel(text: "Confirm password"),
                      const SizedBox(height: 6),
                      PasswordFormField(controller: confirmPasswordCtrl, confirmed: _passwordConfirmed),
                      const SizedBox(height: 8),
                      TermValidation(onTap: (accepted){
                        setState(() {
                          _termAccepted = accepted;
                        });
                      }),
                      const SizedBox(height: 20),
                      Expanded(child: SizedBox()),
                      CustomFilledButton(text: "Create my account", onPressed: (){
                        setState(() {
                          _passwordConfirmed = passwordCtrl.text == confirmPasswordCtrl.text;
                          final valid = _formKey.currentState!.validate();
                          if(valid && _termAccepted){
                            signUpModel.signUp(fullName: fullNameCtrl.text, email: emailCtrl.text, password: passwordCtrl.text);
                          }
                        });
                      }),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "You already have an account ?",
                            style: TextStyle(fontSize: 14, color: DefaultColors.muted),
                          ),
                          const SizedBox(width: 6),
                          CustomTextButton(text: "Sign-In", onPressed: (){
                            Navigator.of(context).pushReplacementNamed("/");
                          },)
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
    );
  }
}