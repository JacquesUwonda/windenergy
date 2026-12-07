# Étape 25 : Écran Tableau de Bord des Éoliennes (`TurbinesPage`)

Une fois le technicien connecté avec succès, l'application le redirige vers la route `"/turbines"` : le **Tableau de Bord de Supervision (`TurbinesPage`)**.

Cet écran rassemble :
- La barre supérieure avec le bouton de déconnexion (`BackButton`) et l'avatar du technicien (`ProfileButton`).
- La carte sombre de puissance totale instantanée (`TotalPowerCard`).
- La liste dynamique de ses éoliennes (`ListView.separated` de `TurbineCard`), ou un message invitant à ajouter sa première éolienne si la liste est vide.
- Le bouton principal `"+ Add a turbine"` en bas de l'écran.

---

## 1. Le code source : `lib/features/ui/pages/turbines/turbines_page.dart`

Créez [lib/features/ui/pages/turbines/turbines_page.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/pages/turbines/turbines_page.dart) :

```dart
import 'package:flutter/material.dart' hide BackButton;
import 'package:windenergy/features/domain/entities/profile.dart';
import 'package:windenergy/features/domain/entities/telemetry.dart';
import 'package:windenergy/features/domain/entities/turbine.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/custom_buttons.dart';
import 'package:windenergy/features/ui/core/widgets/headers.dart';
import 'package:windenergy/features/ui/core/widgets/hint_labels.dart';
import 'package:windenergy/features/ui/core/widgets/profile_button.dart';
import 'package:windenergy/features/ui/core/widgets/total_power_card.dart';
import 'package:windenergy/features/ui/core/widgets/turbine_card.dart';
import 'package:windenergy/config/service_locator.dart';
import 'package:windenergy/features/ui/pages/turbines/turbines_page_view_model.dart';
import 'package:windenergy/utils/result.dart';

class TurbinesPage extends StatefulWidget {
  const TurbinesPage({super.key});

  @override
  State<TurbinesPage> createState() => _TurbinesPageState();
}

class _TurbinesPageState extends State<TurbinesPage> {
  var listTurbines = <Turbine>[];
  var listTelemetry = <Telemetry>[];
  var profile = Profile(fullName: "");
  var readCount = 0;

  final turbinesPageModel = sl.get<TurbinesPageViewModel>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DefaultColors.background,
      body: ListenableBuilder(
        listenable: turbinesPageModel,
        builder: (BuildContext context, Widget? child) {
          final result = turbinesPageModel.result;
          if (result is Success<Profile>) {
            profile = result.value ?? profile;
          } else if (result is Success<List<Turbine>>) {
            listTurbines = result.value ?? listTurbines;
          } else if (result is Success<List<Telemetry>>) {
            listTelemetry = result.value ?? listTelemetry;
          } else if (result is Success<int>) {
            readCount = result.value ?? readCount;
          }
          return SafeArea(
            child: turbinesPageModel.running ? _buildLoader() : _buildForm(),
          );
        },
      ),
    );
  }

  void _onError() {
    if (!mounted) return;
    final reason = (turbinesPageModel.result as Error).reason;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(reason),
        backgroundColor: DefaultColors.danger,
      ),
    );
  }

  void _onSuccess() {}

  void _listener() {
    final result = turbinesPageModel.result;

    if (result is Success) {
      _onSuccess();
    } else if (result is Error) {
      _onError();
    }
  }

  @override
  void initState() {
    super.initState();
    turbinesPageModel.addListener(_listener);
    // Chargement de la liste des turbines dès l'ouverture de l'écran :
    turbinesPageModel.readTurbines();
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
      child: Form(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                BackButton(
                  onPressed: () {
                    turbinesPageModel.signOut();
                    Navigator.of(context).pushReplacementNamed("/");
                  },
                ),
                Expanded(child: SizedBox()),
                ProfileButton(profile: profile),
              ],
            ),
            const SizedBox(height: 16),
            Header2(text: "My wind turbines"),
            const SizedBox(height: 16),
            HintLabel1(text: "0 turbines monitored."),
            const SizedBox(height: 20),
            TotalPowerCard(kw: 3.4),
            const SizedBox(height: 16),
            Expanded(
              child: listTurbines.isEmpty
                  ? const Center(
                      child: Text(
                        'No wind turbines for the moment.\nAdd the first one along with its serial number.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: DefaultColors.muted,
                          height: 1.5,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: listTurbines.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final turbine = listTurbines[i];
                        Telemetry telemetry = Telemetry();
                        if (listTelemetry.isNotEmpty) {
                          telemetry = listTelemetry.firstWhere(
                            (t) => t.turbineId == turbine.id,
                          );
                        }
                        return TurbineCard(
                          turbine: turbine,
                          telemetry: telemetry,
                        );
                      },
                    ),
            ),
            const SizedBox(height: 16),
            CustomFilledButton(
              text: "+ Add a turbine",
              onPressed: () {
                Navigator.of(context).pushReplacementNamed("/pairing_code");
              },
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## 2. Analyse pédagogique des concepts Flutter utilisés

### A. Le chargement automatique dans `initState()`
```dart
@override
void initState() {
  super.initState();
  turbinesPageModel.addListener(_listener);
  turbinesPageModel.readTurbines();
}
```
`initState()` n'est exécuté **qu'une seule fois**, au tout début de la vie du widget. C'est l'endroit idéal pour déclencher la requête de chargement initial des éoliennes !

### B. Le filtrage par type générique `Success<T>`
Parce que `TurbinesPageViewModel` peut exécuter plusieurs types d'opérations (`Profile`, `List<Turbine>`, `int`), la vue distingue facilement quel résultat vient d'arriver grâce au typage générique de `Result<T>` :
```dart
if (result is Success<Profile>) {
  profile = result.value ?? profile;
} else if (result is Success<List<Turbine>>) {
  listTurbines = result.value ?? listTurbines;
}
```

### C. `ListView.separated` dans un `Expanded`
- En Flutter, placer un `ListView` directement dans une `Column` sans l'envelopper dans un `Expanded` provoque une erreur de hauteur infinie (*unbounded height*).
- `Expanded` indique au `ListView` d'occuper exactement tout l'espace vertical restant entre la `TotalPowerCard` et le bouton `"+ Add a turbine"`.
- `ListView.separated` insère automatiquement un espacement `const SizedBox(height: 12)` entre chaque `TurbineCard` (et uniquement *entre* elles, jamais en trop au bout).

---

## 3. Attendu final

Pour valider cette étape :
1. Vérifiez que [lib/features/ui/pages/turbines/turbines_page.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/pages/turbines/turbines_page.dart) compile sans erreur.
2. Lancez :
   ```bash
   flutter analyze
   ```
3. **Ce que vous devez observer :**
   - Aucune erreur.
   - Le tableau de bord est connecté à `TurbinesPageViewModel` via `sl` et sait afficher les cartes d'éoliennes ou un état vide propre.

Passons aux trois autres écrans métier dans l'[Étape 26 : Écrans d'Ajout, Appairage et Détail d'Éolienne](file:///d:/PROJECT2026/windenergy/tutoriel/jour%206/26_ecrans_ajout_appairage_et_detail_turbine.md).
