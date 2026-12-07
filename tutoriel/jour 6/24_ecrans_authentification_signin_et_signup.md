# Étape 24 : Écrans d'Authentification (`SigninPage` et `SignupPage`)

Maintenant que notre Design System (Jour 5), nos ViewModels (Étape 22) et notre Service Locator `sl` (Étape 23) sont prêts, nous construisons les deux premiers écrans réels de **WindEnergy** :
1. `SigninPage` : Connexion d'un technicien existant.
2. `SignupPage` : Inscription d'un nouveau technicien avec confirmation de mot de passe et acceptation des conditions.

---

## 1. Les 3 Patterns Flutter Clés de ces Écrans

Avant de lire le code, comprenez ces trois mécanismes professionnels utilisés dans nos pages :

### A. `ListenableBuilder` vs `addListener(_listener)`
Pourquoi utilisons-nous les **deux** pour écouter le même ViewModel (`signInModel`) ?
1. **`ListenableBuilder`** (dans `build`) : Sert uniquement à **reconstruire l'interface graphique** quand l'état change (par exemple passer du formulaire au spinner `_buildLoader()` lorsque `signInModel.running` vaut `true`).
2. **`signInModel.addListener(_listener)`** (dans `initState`) : Sert à déclencher des **effets de bord ponctuels** (navigation vers `/turbines` en cas de `Success`, ou affichage d'un `SnackBar` rouge en cas d'`Error`). En Flutter, on ne doit **jamais** appeler `Navigator.push` ou `showSnackBar` directement à l'intérieur de la méthode `build()` !

### B. La protection `if (!mounted) return;`
Si une requête asynchrone échoue alors que l'utilisateur a déjà quitté l'écran, tenter d'afficher un `SnackBar` avec `context` provoquerait une erreur. Vérifier `if (!mounted) return;` garantit que le widget est toujours affiché à l'écran.

### C. Le formulaire responsive qui ne déborde jamais
Observez cette combinaison magique :
```dart
LayoutBuilder(
  builder: (context, constraints) {
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight - 72),
        child: Form(
          key: _formKey,
          child: IntrinsicHeight(
            child: Column(
              children: [
                // ... champs ...
                Expanded(child: SizedBox()), // Pousse le bouton en bas !
                CustomFilledButton(...),
              ],
            ),
          ),
        ),
      ),
    );
  },
)
```
**Pourquoi ce motif ?**
- Sur un grand écran : `Expanded(child: SizedBox())` pousse élégamment le bouton principal tout en bas de la page.
- Sur un petit écran ou quand le clavier virtuel s'ouvre : `SingleChildScrollView` permet de faire défiler le formulaire sans jamais provoquer le redoutable bandeau jaune/noir *"Bottom Overflowed"* !

---

## 2. L'Écran de Connexion : `lib/features/ui/pages/signin/signin_page.dart`

Créez [lib/features/ui/pages/signin/signin_page.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/pages/signin/signin_page.dart) :

```dart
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
```

---

## 3. L'Écran d'Inscription : `lib/features/ui/pages/signup/signup_page.dart`

Créez [lib/features/ui/pages/signup/signup_page.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/pages/signup/signup_page.dart) :

```dart
import 'package:flutter/material.dart' hide BackButton;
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
import 'package:windenergy/utils/result.dart';

class SignupPage extends StatefulWidget {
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
        builder: (BuildContext context, Widget? child) {
          return SafeArea(
            child: signUpModel.running ? _buildLoader() : _buildForm(),
          );
        },
      ),
    );
  }

  void _onError() {
    if (!mounted) return;
    final reason = (signUpModel.result as Error).reason;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(reason),
        backgroundColor: DefaultColors.danger,
      ),
    );
  }

  void _onSuccess() {
    Navigator.of(context).pushReplacementNamed("/turbines");
  }

  void _listener() {
    final result = signUpModel.result;

    if (result is Success) {
      _onSuccess();
    } else if (result is Error) {
      _onError();
    }
  }

  @override
  void initState() {
    super.initState();
    signUpModel.addListener(_listener);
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
                    BackButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacementNamed("/");
                      },
                    ),
                    const SizedBox(height: 16),
                    Header2(text: "New account"),
                    const SizedBox(height: 16),
                    HintLabel1(
                      text:
                          "A few pieces of information are all it takes to monitor your wind turbines.",
                    ),
                    const SizedBox(height: 32),
                    CustomFormLabel(text: "Full name"),
                    const SizedBox(height: 6),
                    StringFormField(
                      hintText: "First and family name",
                      controller: fullNameCtrl,
                    ),
                    const SizedBox(height: 20),
                    CustomFormLabel(text: "E-mail"),
                    const SizedBox(height: 6),
                    EmailFormField(controller: emailCtrl),
                    const SizedBox(height: 20),
                    CustomFormLabel(text: "Password"),
                    const SizedBox(height: 6),
                    PasswordFormField(controller: passwordCtrl),
                    const SizedBox(height: 20),
                    CustomFormLabel(text: "Confirm password"),
                    const SizedBox(height: 6),
                    PasswordFormField(
                      controller: confirmPasswordCtrl,
                      confirmed: _passwordConfirmed,
                    ),
                    const SizedBox(height: 8),
                    TermValidation(
                      onTap: (accepted) {
                        setState(() {
                          _termAccepted = accepted;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    Expanded(child: SizedBox()),
                    CustomFilledButton(
                      text: "Create my account",
                      onPressed: () {
                        setState(() {
                          _passwordConfirmed =
                              passwordCtrl.text == confirmPasswordCtrl.text;
                          final valid = _formKey.currentState!.validate();
                          if (valid && _termAccepted) {
                            signUpModel.signUp(
                              fullName: fullNameCtrl.text,
                              email: emailCtrl.text,
                              password: passwordCtrl.text,
                            );
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "You already have an account ?",
                          style: TextStyle(
                            fontSize: 14,
                            color: DefaultColors.muted,
                          ),
                        ),
                        const SizedBox(width: 6),
                        CustomTextButton(
                          text: "Sign-In",
                          onPressed: () {
                            Navigator.of(context).pushReplacementNamed("/");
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
```

---

## 4. Attendu final

Pour valider cette étape :
1. Vérifiez que [signin_page.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/pages/signin/signin_page.dart) et [signup_page.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/pages/signup/signup_page.dart) sont créés.
2. Lancez :
   ```bash
   flutter analyze
   ```
3. **Ce que vous devez observer :**
   - Aucune erreur de compilation.
   - Vos deux écrans d'authentification réutilisent 100% du Design System et délèguent toute la logique à leurs ViewModels.

Passons au tableau de bord principal dans l'[Étape 25 : Écran Tableau de Bord des Éoliennes (`TurbinesPage`)](file:///d:/PROJECT2026/windenergy/tutoriel/jour%206/25_ecran_dashboard_turbines_page.md).
