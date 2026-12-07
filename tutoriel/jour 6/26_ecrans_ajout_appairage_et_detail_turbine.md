# Étape 26 : Écrans d'Ajout, Appairage et Détail d'Éolienne

Pour compléter l'expérience utilisateur complète du technicien sur le terrain, nous concevons dans cette étape les **3 écrans opérationnels** qui entourent le tableau de bord :
1. `AddTurbinePage` : Formulaire d'enregistrement d'une nouvelle éolienne (numéro de série, nom, scan QR, localisation GPS).
2. `PairingCodePage` : Écran d'affichage du code de sécurité temporaire à 10 caractères, compte à rebours et étapes de validation.
3. `TurbineDetailPage` : Vue détaillée de supervision d'une turbine avec ses cartes de métriques et sa boussole d'orientation.

> [!NOTE]
> **Progression étape par étape (UI-First puis branchement ViewModel) :**  
> À ce stade du projet, nous construisons d'abord les **interfaces graphiques complètes** de ces 3 écrans avec des données de démonstration locales, tout en préparant leurs fichiers ViewModels vides (`add_turbine_page_model.dart`, `pairing_code_view_model.dart`, `turbine_detail_page_view_model.dart`) prêts à être connectés aux repositories dans la suite du projet.

---

## 1. Formulaire d'Enregistrement : `AddTurbinePage`

Créez [lib/features/ui/pages/add_turbine/add_turbine_page.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/pages/add_turbine/add_turbine_page.dart) (ainsi que le fichier vide `add_turbine_page_model.dart` prêt pour le ViewModel) :

```dart
import 'package:flutter/material.dart' hide BackButton;
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/custom_buttons.dart';
import 'package:windenergy/features/ui/core/widgets/custom_card.dart';
import 'package:windenergy/features/ui/core/widgets/custom_form_label.dart';
import 'package:windenergy/features/ui/core/widgets/custom_text_form_field.dart';
import 'package:windenergy/features/ui/core/widgets/headers.dart';
import 'package:windenergy/features/ui/core/widgets/hint_labels.dart';

class AddTurbinePage extends StatefulWidget {
  const AddTurbinePage({super.key});

  @override
  State<AddTurbinePage> createState() => _AddTurbinePageState();
}

class _AddTurbinePageState extends State<AddTurbinePage> {
  final loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DefaultColors.background,
      body: loading ? _buildLoader() : _buildForm(),
    );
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
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BackButton(),
                    const SizedBox(height: 16),
                    Header2(text: "Add a new turbine"),
                    const SizedBox(height: 16),
                    HintLabel1(
                      text:
                          "Enter the serial number found on your wind turbine's nameplate.",
                    ),
                    const SizedBox(height: 32),
                    CustomFormLabel(text: "Serial number"),
                    const SizedBox(height: 6),
                    StringFormField(hintText: "Serial number"),
                    const SizedBox(height: 6),
                    HintLabel3(text: "serial number on turbine's nameplate"),
                    const SizedBox(height: 20),
                    CustomFormLabel(text: "Custom name"),
                    const SizedBox(height: 6),
                    StringFormField(hintText: "Custom name"),
                    const SizedBox(height: 20),
                    DefaultOutlinedButton(
                      label: "Scan QR code",
                      onPressed: () {},
                    ),
                    const SizedBox(height: 20),
                    CustomFormLabel(text: "Localization"),
                    const SizedBox(height: 6),
                    DefaultOutlinedButton(
                      label: "Locate turbine",
                      icon: Icons.place_outlined,
                      onPressed: () {},
                    ),
                    const SizedBox(height: 6),
                    HintLabel3(text: "use your device position"),
                    const SizedBox(height: 32),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const CustomCard(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Text(
                            'Once added, the wind turbine appears in your list, and its measurements are reported automatically.',
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: DefaultColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    CustomFilledButton(
                      text: "Add turbine",
                      onPressed: () {},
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
*Admirez la vitesse de construction : grâce à nos composants (`StringFormField`, `DefaultOutlinedButton`, `CustomCard`, `CustomFilledButton`), toute cette page est assemblée comme un jeu de Lego !*

---

## 2. Écran d'Appairage Sécurisé : `PairingCodePage`

Créez [lib/features/ui/pages/pairing_code/pairing_code_page.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/pages/pairing_code/pairing_code_page.dart) (et `pairing_code_view_model.dart`) :

```dart
import 'dart:math';
import 'package:flutter/material.dart' hide BackButton;
import 'package:windenergy/features/domain/entities/pairing_code.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/code_boxes.dart';
import 'package:windenergy/features/ui/core/widgets/custom_buttons.dart';
import 'package:windenergy/features/ui/core/widgets/custom_text_button.dart';
import 'package:windenergy/features/ui/core/widgets/headers.dart';
import 'package:windenergy/features/ui/core/widgets/hint_labels.dart';
import 'package:windenergy/features/ui/core/widgets/pairing_status_card.dart';
import 'package:windenergy/features/ui/core/widgets/pairing_step.dart';

class PairingCodePage extends StatefulWidget {
  const PairingCodePage({super.key});

  @override
  State<PairingCodePage> createState() => _PairingCodePageState();
}

class _PairingCodePageState extends State<PairingCodePage> {
  final loading = false;
  String serialNumber = "WT-AA123ALM65";
  PairingCode pairingCode = PairingCode(codeHash: "OLBM1KLP78");

  String _generatePairingCode() {
    const alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890";
    final rnd = Random();
    return String.fromCharCodes(
      Iterable.generate(
        10,
        (_) => alphabet.codeUnitAt(rnd.nextInt(alphabet.length - 1)),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    pairingCode = PairingCode(codeHash: _generatePairingCode());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DefaultColors.background,
      body: SafeArea(child: loading ? _buildLoader() : _buildForm()),
    );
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
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BackButton(),
                    const SizedBox(height: 16),
                    Header2(text: "Security code"),
                    const SizedBox(height: 16),
                    HintLabel1(
                      text:
                          "Enter this code on the wind turbine $serialNumber to confirm its association with your account.",
                    ),
                    const SizedBox(height: 32),
                    CodeBoxes(code: pairingCode.codeHash, dimmed: false),
                    const SizedBox(height: 20),
                    PairingStatusCard(
                      code: pairingCode.codeHash,
                      expiringDelaySec: 240,
                      validation: true,
                    ),
                    const SizedBox(height: 20),
                    PairingStep(label: "Code generated", done: true),
                    const SizedBox(height: 20),
                    PairingStep(label: "Validation on turbine", active: true),
                    const SizedBox(height: 20),
                    PairingStep(label: "Turbine has added to your list"),
                    Spacer(),
                    CustomFilledButton(
                      text: "Regenerate security code",
                      onPressed: () {
                        setState(() {
                          pairingCode = PairingCode(
                            codeHash: _generatePairingCode(),
                          );
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CancelTextButton(onPressed: () {}),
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

### Ce qui se passe quand on clique sur *"Regenerate security code"* :
1. `setState` crée un nouveau `PairingCode` avec un nouveau code de 10 caractères.
2. `CodeBoxes` se redessine instantanément avec les 10 nouvelles lettres.
3. `PairingStatusCard` détecte le changement dans `didUpdateWidget(old)` (`old.code != widget.code`) pour réinitialiser le chronomètre !

---

## 3. Écran de Détail & Supervision : `TurbineDetailPage`

Créez [lib/features/ui/pages/tubine_detail/turbine_detail_page.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/pages/tubine_detail/turbine_detail_page.dart) (et `turbine_detail_page_view_model.dart`) :

```dart
import 'package:flutter/material.dart' hide BackButton;
import 'package:windenergy/features/domain/entities/turbine.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/custom_buttons.dart';
import 'package:windenergy/features/ui/core/widgets/headers.dart';
import 'package:windenergy/features/ui/core/widgets/hint_labels.dart';
import 'package:windenergy/features/ui/core/widgets/metric_cards.dart';
import 'package:windenergy/features/ui/core/widgets/orientation_card.dart';
import 'package:windenergy/features/ui/core/widgets/turbine_status_indicator.dart';

class TurbineDetailPage extends StatefulWidget {
  const TurbineDetailPage({super.key});

  @override
  State<TurbineDetailPage> createState() => _TurbineDetailPageState();
}

class _TurbineDetailPageState extends State<TurbineDetailPage> {
  final loading = false;
  final turbine = Turbine(
    customName: "Test Turbine",
    serialNumber: "WT-4552156SFSF",
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DefaultColors.background,
      body: SafeArea(child: loading ? _buildLoader() : _buildForm()),
    );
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
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BackButton(),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Header2(text: turbine.customName),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                HintLabel1(text: turbine.serialNumber),
                                const SizedBox(width: 16),
                                TurbineStatusIndicator(
                                  online: turbine.isOnline,
                                  label: turbine.statusDesc,
                                ),
                              ],
                            ),
                          ],
                        ),
                        Spacer(),
                        IconButton(
                          tooltip: 'Change the name and location',
                          onPressed: () {},
                          style: IconButton.styleFrom(
                            backgroundColor: DefaultColors.accent,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(44, 44),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.edit_outlined, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: MetricCard1(
                            label: "Rotation speed",
                            value: "0.0",
                            unit: "rpm",
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: MetricCard1(
                            label: "Power",
                            value: "0.0",
                            unit: "kw",
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const OrientationCard(orientationDeg: 0.0),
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
1. Vérifiez que les 3 écrans existent dans `lib/features/ui/pages/` (`add_turbine`, `pairing_code`, `tubine_detail`).
2. Exécutez :
   ```bash
   flutter analyze
   ```
3. **Ce que vous devez observer :**
   - Aucune erreur de compilation.
   - Toutes les vues de votre application WindEnergy sont maintenant créées !

Il ne reste plus qu'à relier toutes les routes et initialiser le Service Locator dans l'[Étape 27 : Assemblage Final dans `main.dart` et Navigation par Routes Nommées](file:///d:/PROJECT2026/windenergy/tutoriel/jour%206/27_assemblage_final_main_et_navigation.md).
