# Étape 19 : Widgets de Base — Typographie, Logo, Cartes et Boutons

En Flutter, *"tout est Widget"*. Plutôt que de réécrire les styles de textes, de boutons et de cartes dans chaque écran, nous construisons une bibliothèque de composants réutilisables dans `lib/features/ui/core/widgets/`.

Dans cette étape, nous créons les **7 briques UI fondamentales** de notre Design System :
1. `logo.dart` : Le logo WindEnergy.
2. `headers.dart` : Les titres `Header1` et `Header2`.
3. `hint_labels.dart` : Les sous-titres et indications `HintLabel1`, `HintLabel2`, `HintLabel3`.
4. `custom_card.dart` : La carte blanche arrondie cliquable `CustomCard`.
5. `custom_buttons.dart` : `CustomFilledButton`, `BackButton`, `OutlineAction`, `DefaultOutlinedButton`, `DangerOutlinedButton`.
6. `custom_text_button.dart` : `CustomTextButton` et `CancelTextButton`.
7. `profile_button.dart` : L'avatar circulaire cliquable `ProfileButton`.

---

## 1. Le Logo (`logo.dart`)

Créez [lib/features/ui/core/widgets/logo.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/logo.dart) :

```dart
import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: DefaultColors.accent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.wind_power, color: Colors.white, size: 28),
    );
  }
}
```
*Un carré de 56×56 px aux coins arrondis abritant l'icône Material `Icons.wind_power`.*

---

## 2. La Typographie (`headers.dart` et `hint_labels.dart`)

Nous utilisons la police **Inter** grâce au package `google_fonts` (`GoogleFonts.inter(...)`), très appréciée dans les interfaces industrielles pour sa lisibilité remarquable.

### A. `lib/features/ui/core/widgets/headers.dart`
Créez [lib/features/ui/core/widgets/headers.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/headers.dart) :

```dart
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
```

### B. `lib/features/ui/core/widgets/hint_labels.dart`
Créez [lib/features/ui/core/widgets/hint_labels.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/hint_labels.dart) :

```dart
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class HintLabel1 extends StatelessWidget {
  final String text;
  const HintLabel1({super.key, this.text = ""});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(fontSize: 16, height: 1.5, color: DefaultColors.muted),
    );
  }
}

class HintLabel2 extends StatelessWidget {
  final String text;
  const HintLabel2({super.key, this.text = ""});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(fontSize: 15, height: 1.5, color: DefaultColors.muted),
    );
  }
}

class HintLabel3 extends StatelessWidget {
  final String text;
  const HintLabel3({super.key, this.text = ""});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(fontSize: 13, color: DefaultColors.muted),
    );
  }
}
```

---

## 3. La Carte Réutilisable (`custom_card.dart`)

Créez [lib/features/ui/core/widgets/custom_card.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/custom_card.dart) :

```dart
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
```

### Pourquoi `Material` + `InkWell` au lieu d'un simple `Container` + `GestureDetector` ?
- `InkWell` affiche l'effet tactile d'onde (*ripple effect*) typique de Material Design lorsqu'on appuie sur la carte.
- `InkWell` a besoin d'un ancêtre `Material` pour peindre cet effet.
- `clipBehavior: Clip.antiAlias` empêche l'effet d'onde de déborder hors des coins arrondis (`borderRadius: 16`).

---

## 4. Les Boutons Principaux et Secondaires (`custom_buttons.dart` et `custom_text_button.dart`)

### A. `lib/features/ui/core/widgets/custom_buttons.dart`
Créez [lib/features/ui/core/widgets/custom_buttons.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/custom_buttons.dart) :

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class CustomFilledButton extends StatelessWidget {
  final String text;
  final void Function()? onPressed;
  const CustomFilledButton({super.key, this.text = "", this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: DefaultColors.accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: Text(text),
      ),
    );
  }
}

class BackButton extends StatelessWidget {
  final Function()? onPressed;
  const BackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: IconButton(
        tooltip: 'Back',
        onPressed: onPressed ?? () => Navigator.maybePop(context),
        style: IconButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: DefaultColors.ink,
          side: const BorderSide(color: DefaultColors.divider),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
      ),
    );
  }
}

class OutlineAction extends StatelessWidget {
  const OutlineAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = DefaultColors.accent,
    this.height = 48,
  });
  final String label;
  final Function()? onPressed;
  final IconData? icon;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      foregroundColor: color,
      backgroundColor: Colors.white,
      side: BorderSide(color: color),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    );
    return SizedBox(
      width: double.infinity,
      height: height,
      child: icon == null
          ? OutlinedButton(
              onPressed: onPressed,
              style: style,
              child: Text(label),
            )
          : OutlinedButton.icon(
              onPressed: onPressed,
              style: style,
              icon: Icon(icon, size: 20),
              label: Text(label),
            ),
    );
  }
}

class DefaultOutlinedButton extends OutlineAction {
  const DefaultOutlinedButton({
    super.key,
    required super.label,
    required super.onPressed,
    super.icon,
  }) : super(color: DefaultColors.accent);
}

class DangerOutlinedButton extends OutlineAction {
  const DangerOutlinedButton({
    super.key,
    required super.label,
    required super.onPressed,
    super.icon,
  }) : super(color: DefaultColors.danger);
}
```

> [!IMPORTANT]
> **Astuce Dart sur le nom `BackButton` :**  
> Flutter possède déjà un widget natif appelé `BackButton` dans `package:flutter/material.dart`. Dans les écrans où nous voulons utiliser **notre** `BackButton` personnalisé sans conflit de nom, nous utilisons le mot-clé `hide` lors de l'import :
> ```dart
> import 'package:flutter/material.dart' hide BackButton;
> import 'package:windenergy/features/ui/core/widgets/custom_buttons.dart';
> ```
> De plus, notez l'usage de `onPressed ?? () => Navigator.maybePop(context)` : si aucun `onPressed` n'est passé, le bouton revient automatiquement à la page précédente s'il en existe une !

### B. `lib/features/ui/core/widgets/custom_text_button.dart`
Créez [lib/features/ui/core/widgets/custom_text_button.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/custom_text_button.dart) :

```dart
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
```
*Notez `minimumSize: const Size(0, 44)` : en ergonomie mobile (normes Apple HIG / Material), la zone tactile minimale recommandée pour un doigt humain est d'au moins 44×44 dp !*

---

## 5. Le Bouton Profil (`profile_button.dart`)

Ce widget illustre parfaitement la synergie entre le **Domain** (`Profile.initials`, créé au Jour 1) et l'**UI** !

Créez [lib/features/ui/core/widgets/profile_button.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/profile_button.dart) :

```dart
import 'package:flutter/material.dart';
import 'package:windenergy/features/domain/entities/profile.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class ProfileButton extends StatelessWidget {
  final Profile profile;
  final void Function()? onTap;
  const ProfileButton({super.key, this.onTap, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: CircleAvatar(
          radius: 22,
          backgroundColor: DefaultColors.accent,
          child: Text(
            profile.initials,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
```

---

## 6. Attendu final

Pour valider cette étape :
1. Vérifiez que les 7 fichiers suivants sont créés dans `lib/features/ui/core/widgets/` :
   - `logo.dart`, `headers.dart`, `hint_labels.dart`, `custom_card.dart`, `custom_buttons.dart`, `custom_text_button.dart`, `profile_button.dart`.
2. Exécutez :
   ```bash
   flutter analyze
   ```
3. **Ce que vous devez observer :**
   - Aucune erreur de compilation.
   - Vous disposez d'une base solide et cohérente de widgets prêts à être assemblés.

Passons aux composants de saisie et validation dans l'[Étape 20 : Widgets de Formulaire et Validation](file:///d:/PROJECT2026/windenergy/tutoriel/jour%205/20_widgets_de_formulaire_et_validation.md).
