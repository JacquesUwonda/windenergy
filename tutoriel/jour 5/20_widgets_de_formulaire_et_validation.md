# Étape 20 : Widgets de Formulaire et Validation

Dans **WindEnergy**, l'utilisateur remplit plusieurs formulaires critiques : connexion (`SigninPage`), création de compte (`SignupPage`), et ajout d'une nouvelle éolienne (`AddTurbinePage`).

Pour éviter de recopier les bordures, le padding, les types de clavier et les expressions régulières (RegExp) d'email partout, nous allons concevoir **3 fichiers spécialisés** dans `lib/features/ui/core/widgets/` :
1. `custom_form_label.dart` : L'étiquette au-dessus de chaque champ.
2. `custom_text_form_field.dart` : Un champ de base `CustomTextFormField` et ses 3 variantes héritées (`EmailFormField`, `PasswordFormField`, `StringFormField`).
3. `term_validation.dart` : La case à cocher des conditions d'utilisation avec gestion d'erreur.

---

## 1. L'Étiquette de Champ (`custom_form_label.dart`)

Créez [lib/features/ui/core/widgets/custom_form_label.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/custom_form_label.dart) :

```dart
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
```

---

## 2. Les Champs de Saisie par Héritage (`custom_text_form_field.dart`)

Observez comment l'héritage orienté objet rend nos formulaires incroyablement propres : on crée une classe mère `CustomTextFormField` qui gère tout le style visuel, puis des classes filles spécialisées qui pré-configurent le clavier, l'obfuscation du mot de passe et la fonction `validator` !

Créez [lib/features/ui/core/widgets/custom_text_form_field.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/custom_text_form_field.dart) :

```dart
import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class CustomTextFormField extends StatelessWidget {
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
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );

    return TextFormField(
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

class EmailFormField extends CustomTextFormField {
  EmailFormField({
    super.key,
    super.controller,
  }) : super(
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
          },
        );
}

class PasswordFormField extends CustomTextFormField {
  final bool confirmed;
  PasswordFormField({
    super.key,
    super.controller,
    this.confirmed = true,
  }) : super(
          autofillHints: const [AutofillHints.password],
          hintText: "password",
          obscureText: true,
          validator: (v) => (v == null || v.isEmpty)
              ? 'Enter your password.'
              : (confirmed ? null : 'The passwords are not the same'),
        );
}

class StringFormField extends CustomTextFormField {
  StringFormField({
    super.key,
    super.controller,
    super.hintText,
  }) : super(
          obscureText: false,
          textInputType: TextInputType.text,
          validator: (v) =>
              (v == null || v.isEmpty) ? 'The field is empty.' : null,
        );
}
```

### Décryptage des notions clés :
1. **Fonction locale `border(Color color, [double width = 1])`** : Permet d'éviter de répéter 4 fois la configuration `OutlineInputBorder(...)` pour les 4 états visuels du champ (`enabled`, `focused`, `error`, `focusedError`).
2. **Comment fonctionne `validator` dans un `Form` Flutter ?**
   - Si le champ est **valide**, la fonction retourne `null`.
   - Si le champ est **invalide**, elle retourne un `String` (le message d'erreur), que Flutter affiche automatiquement en rouge sous le champ !
3. **L'astuce de `PasswordFormField(confirmed: ...)`** :
   - Sur la page de connexion, `confirmed` vaut `true` par défaut : on vérifie juste que le champ n'est pas vide.
   - Sur la page d'inscription (`SignupPage`), le deuxième champ reçoit `confirmed: passwordCtrl.text == confirmPasswordCtrl.text` pour vérifier que les deux mots de passe concordent !

---

## 3. La Validation des Conditions d'Utilisation (`term_validation.dart`)

Sur la page d'inscription, le technicien doit accepter les conditions d'utilisation. Ce widget possède son propre état interne (`_accepted`, `_termsError`) et remonte le choix au parent grâce à une fonction de rappel (**callback**) `onTap(bool accepted)`.

Créez [lib/features/ui/core/widgets/term_validation.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/term_validation.dart) :

```dart
import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class TermValidation extends StatefulWidget {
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
          onTap: () {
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
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: DefaultColors.muted,
                    ),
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
```

### Pourquoi un `StatefulWidget` ici ?
Parce que cocher/décocher la case est un **état purement visuel et local** à ce composant. Utiliser un `StatefulWidget` + un callback `widget.onTap(_accepted)` évite d'encombrer le ViewModel avec la gestion de la case à cocher. Notez également que l'ensemble de la ligne est enveloppé dans un `InkWell` : l'utilisateur peut cliquer sur le texte **ou** sur la petite case !

---

## 4. Attendu final

Pour valider cette étape :
1. Vérifiez que `custom_form_label.dart`, `custom_text_form_field.dart` et `term_validation.dart` sont présents dans `lib/features/ui/core/widgets/`.
2. Lancez l'analyse :
   ```bash
   flutter analyze
   ```
3. **Ce que vous devez observer :**
   - Aucune erreur.
   - Tous vos formulaires d'authentification et d'ajout d'éolienne peuvent désormais réutiliser ces champs prêts à l'emploi.

Passons aux composants visuels dédiés au monitoring éolien dans l'[Étape 21 : Widgets Métier Éolien, Compte à Rebours et Boussole `CustomPainter`](file:///d:/PROJECT2026/windenergy/tutoriel/jour%205/21_widgets_metier_eolien_et_custom_painter.md).
