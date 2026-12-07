# Étape 8 : Couche Domaine — L'Entité Turbine

Après avoir modélisé le technicien (`Profile`), le code d'enregistrement (`PairingCode`) et la position géographique (`Position`), nous arrivons à l'élément central de notre application : **l'éolienne** (`Turbine`).

Dans cette étape, nous allons étudier et reproduire le fichier `lib/features/domain/entities/turbine.dart`.

---

## 1. Les besoins métier autour d'une éolienne

Dans une station d'énergie éolienne, chaque turbine possède :
1. Un identifiant unique en base de données (`id`).
2. Un numéro de série constructeur (`serialNumber`) gravé sur le mât ou la nacelle de l'éolienne (ex: `"WT-4552156SFSF"`).
3. Un nom personnalisé (`customName`) choisi par l'équipe d'exploitation pour la repérer facilement sur le terrain (ex: `"Éolienne Crête Nord 01"`).
4. Des coordonnées géodésiques précises (`position`).
5. Un statut opérationnel (`status`) permettant de savoir si l'éolienne est active et communique en ligne, ou si elle est inactive/hors-ligne.
6. Une date de mise en service ou d'enregistrement (`createdAt`).
7. Deux getters métiers pratiques : `isOnline` (booléen) et `statusDesc` (`"online"` ou `"offline"`) pour éviter de dupliquer cette condition dans tous nos écrans.

---

## 2. Le code source : `lib/features/domain/entities/turbine.dart`

Ouvrez ou créez le fichier [lib/features/domain/entities/turbine.dart](file:///d:/PROJECT2026/windenergy/lib/features/domain/entities/turbine.dart) :

```dart
import 'package:equatable/equatable.dart';
import 'package:windenergy/features/domain/entities/position.dart';

enum TurbineStatus {
  active,
  inactive,
}

class Turbine extends Equatable {
  final int id;
  final String serialNumber;
  final String customName;
  final Position position;
  final TurbineStatus status;
  final DateTime? createdAt;

  const Turbine({
    this.id = 0,
    this.serialNumber = "",
    this.customName = "",
    this.position = const Position(),
    this.status = TurbineStatus.inactive,
    this.createdAt,
  });

  bool get isOnline => status == TurbineStatus.active;
  String get statusDesc => isOnline ? "online" : "offline";

  @override
  List<Object?> get props => [id];
}
```

---

## 3. Analyse des concepts pour débutant

### A. L'énumération `TurbineStatus { active, inactive }`
- Pourquoi pas un simple booléen dans la base ? Parce qu'une éolienne industrielle peut évoluer vers d'autres états (`maintenance`, `error`, `calibrating`) sans casser le modèle de données.

### B. Composition d'objets (`Position position`)
- `final Position position;` illustre le principe de **composition** : la classe `Turbine` embarque une instance immuable de notre classe `Position` créée à l'étape précédente (`this.position = const Position()`).

### C. Les getters dérivés `isOnline` et `statusDesc`
```dart
bool get isOnline => status == TurbineStatus.active;
String get statusDesc => isOnline ? "online" : "offline";
```
- **Pourquoi créer ces getters dans `Turbine` ?**  
  Au lieu de répéter `turbine.status == TurbineStatus.active ? "online" : "offline"` dans la carte du tableau de bord **et** dans la page de détail, on centralise la logique en un seul endroit. Si demain on veut afficher `"En ligne"` ou ajouter une condition supplémentaire, une seule ligne change !

### D. La comparaison `Equatable` basée sur `[id]`
- En Clean Architecture, une éolienne est identifiée de manière unique par son `id`. Même si son nom personnalisé change, cela reste la même turbine physique.

---

## 4. Attendu final

Pour valider cette étape :
1. Vérifiez que le fichier existe dans [lib/features/domain/entities/turbine.dart](file:///d:/PROJECT2026/windenergy/lib/features/domain/entities/turbine.dart) avec ses getters `isOnline` et `statusDesc`.
2. Lancez l'analyse :
   ```bash
   flutter analyze
   ```
3. **Ce que vous devez observer :**
   - Aucune erreur de compilation.
   - L'entité centrale `Turbine` est prête à être connectée à la télémétrie de monitoring.

Passons à la mesure de l'énergie et de la production dans l'[Étape 9 : Couche Domaine — Entités Télémétrie et Monitoring](file:///d:/PROJECT2026/windenergy/tutoriel/jour%202/09_couche_domaine_entites_telemetrie_et_monitoring.md).
