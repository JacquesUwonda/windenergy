# Étape 18 : Design System — Palette de Couleurs et Utilitaires UI

Avant de dessiner nos boutons, nos cartes d'éoliennes et nos écrans, nous devons définir la charte graphique de **WindEnergy**. Un développeur professionnel ne code jamais des couleurs au hasard dans ses widgets : il construit un **Design System** centralisé.

Dans cette étape, nous créons les deux fondations de `lib/features/ui/core/` :
1. La palette de couleurs dans [lib/features/ui/core/themes/default.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/themes/default.dart).
2. Les utilitaires de formatage d'affichage dans [lib/features/ui/core/ui_utils/ui_utils.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/ui_utils/ui_utils.dart).

---

## 1. Pourquoi centraliser les couleurs dans `DefaultColors` ?

Imaginez que vous écriviez `Color(0xFF0E7C86)` dans 35 fichiers différents. Si demain le client vous demande de passer le vert-bleu éolien en bleu marine, vous devriez fouiller tout votre projet.

Avec une classe de constantes `DefaultColors` :
- **Cohérence visuelle** : Tous les boutons, bordures, messages d'erreur et badges partagent exactement les mêmes teintes.
- **Sémantique claire** : On ne parle plus de `"gris foncé"` ou `"rouge"`, mais de `DefaultColors.ink` (encre/texte principal), `DefaultColors.muted` (texte secondaire), `DefaultColors.accent` (couleur principale d'action) et `DefaultColors.danger` (erreur/alerte).
- **Performance** : Toutes les couleurs sont déclarées `static const`, donc compilées une seule fois en mémoire.

---

## 2. Création de `lib/features/ui/core/themes/default.dart`

Créez le fichier [lib/features/ui/core/themes/default.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/themes/default.dart) :

```dart
import 'package:flutter/material.dart';

class DefaultColors {
  static const background = Color(0xFFF4F7F6);
  static const ink = Color(0xFF0F2A2E);
  static const muted = Color(0xFF4A6266);
  static const accent = Color(0xFF0E7C86);
  static const border = Color(0xFFB9CBCD);
  static const divider = Color(0xFFDCE7E8);
  static const danger = Color(0xFFB42318);
  static const warning = Color(0xFFB45309);
  static const successBg = Color(0xFFDDF3E6);
  static const successFg = Color(0xFF14532D);
}
```

### Comment lire une couleur hexadécimale en Flutter ?
Prenons `Color(0xFF0E7C86)` :
- `0x` : Indique un nombre en base hexadécimale.
- `FF` : Le canal **Alpha** (opacité). `FF` = 100% opaque, `00` = 100% transparent.
- `0E` : Quantité de **Rouge** (Red).
- `7C` : Quantité de **Vert** (Green).
- `86` : Quantité de **Bleu** (Blue).

### Rôle de chaque couleur dans WindEnergy :
| Constante | Rôle dans l'interface |
| :--- | :--- |
| `background` | Fond très doux légèrement teinté vert d'eau (`#F4F7F6`), bien plus reposant pour les yeux qu'un blanc pur. |
| `ink` | Couleur d'encre très sombre pour les titres et la carte de puissance totale. |
| `muted` | Couleur grisée pour les sous-titres, labels secondaires et descriptions. |
| `accent` | Couleur signature de la marque WindEnergy (boutons principaux, focus des champs, aiguille de boussole). |
| `border` / `divider` | Bordures fines des champs de saisie et des cartes. |
| `danger` | Messages d'erreur, champ invalide, code expiré et actions destructives. |
| `warning` | Indicateur visuel de direction du vent et alertes d'attention. |
| `successBg` / `successFg` | Fond vert pastel et texte vert foncé pour le badge `online` d'une éolienne active. |

---

## 3. Création de `lib/features/ui/core/ui_utils/ui_utils.dart`

Dans les écrans de monitoring, nous affichons régulièrement des mesures décimales (puissance en kW, énergie, etc.). Pour un affichage propre et homogène (1 décimale par défaut avec une virgule à la française/européenne : `3,4 kW`), créons une classe utilitaire dédiée.

Créez le fichier [lib/features/ui/core/ui_utils/ui_utils.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/ui_utils/ui_utils.dart) :

```dart
class UiUtils {
  static String fmtNum(double v, [int decimals = 1]) =>
      v.toStringAsFixed(decimals).replaceAll('.', ',');
}
```

### Analyse pédagogique :
- `[int decimals = 1]` : Les crochets `[...]` en Dart déclarent un **paramètre positionnel optionnel** avec valeur par défaut `1`.
  - `UiUtils.fmtNum(3.456)` -> `"3,5"`
  - `UiUtils.fmtNum(3.456, 2)` -> `"3,46"`
- `.toStringAsFixed(decimals)` arrondit et formate le `double` en chaîne avec exactement `decimals` chiffres après le point.
- `.replaceAll('.', ',')` remplace le point décimal anglo-saxon par une virgule.

---

## 4. Attendu final

Pour valider cette étape :
1. Vérifiez que [lib/features/ui/core/themes/default.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/themes/default.dart) et [lib/features/ui/core/ui_utils/ui_utils.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/ui_utils/ui_utils.dart) existent.
2. Lancez l'analyse statique :
   ```bash
   flutter analyze
   ```
3. **Ce que vous devez observer :**
   - Aucune erreur détectée.
   - Votre palette de couleurs et vos utilitaires de formatage sont prêts pour construire toute la bibliothèque de widgets !

Passons aux widgets de base dans l'[Étape 19 : Widgets de Base — Typographie, Logo, Cartes et Boutons](file:///d:/PROJECT2026/windenergy/tutoriel/jour%205/19_widgets_de_base_typographie_cartes_et_boutons.md).
