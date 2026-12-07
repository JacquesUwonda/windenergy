# Étape 17 : Le Moteur d'État MVVM avec `StateNotifier`

Jusqu'à présent, nous avons construit le socle métier (**Domain**) et la couche d'accès aux données (**Data + Supabase**). Avant d'écrire nos écrans et nos ViewModels, nous devons répondre à une question fondamentale en Flutter : **comment nos ViewModels vont-ils prévenir nos écrans qu'une action est en cours de chargement, qu'elle a réussi, ou qu'elle a échoué ?**

Dans cette étape, nous allons créer une classe utilitaire très puissante : `StateNotifier` dans [lib/utils/state_notifier.dart](file:///d:/PROJECT2026/windenergy/lib/utils/state_notifier.dart).

---

## 1. Le problème de la répétition dans les ViewModels

Dans une application complète (`SigninPage`, `SignupPage`, `TurbinesPage`, `AddTurbinePage`...), **chaque écran** qui appelle un repository suit exactement le même cycle de vie asynchrone :
1. L'utilisateur clique sur un bouton (ex: *"Sign-In"*).
2. On passe en état de chargement (`running = true`) pour afficher un spinner et **bloquer les doubles clics**.
3. On réinitialise l'ancien résultat (`result = null`) et on notifie l'UI (`notifyListeners()`).
4. On attend la réponse asynchrone du repository (`await cb()`).
5. On stocke le résultat (`Success` ou `Error`), on coupe le chargement (`running = false`), et on notifie à nouveau l'UI (`notifyListeners()`).

Si nous écrivions ces 15 lignes dans chaque méthode de chaque ViewModel, nous dupliquerions des dizaines de fois exactement la même mécanique !

### La solution : Factoriser dans une classe mère `StateNotifier`
En créant une classe `StateNotifier` qui hérite du `ChangeNotifier` natif de Flutter, tous nos ViewModels n'auront plus qu'à hériter de `StateNotifier` et appeler `execute(() async => ...)`.

---

## 2. Création de `lib/utils/state_notifier.dart`

Créez le fichier [lib/utils/state_notifier.dart](file:///d:/PROJECT2026/windenergy/lib/utils/state_notifier.dart) :

```dart
import 'package:flutter/material.dart';
import 'package:windenergy/utils/result.dart';

class StateNotifier extends ChangeNotifier {
  bool _running = false;
  Result? _result;

  bool get running => _running;
  bool get completed => _result != null;
  bool get error => _result is Error;
  Result? get result => _result;

  void execute(FutureResult Function() cb) async {
    if (_running) return;
    _running = true;
    _result = null;
    notifyListeners();
    _result = await cb();
    _running = false;
    notifyListeners();
  }
}
```

---

## 3. Décryptage pédagogique ligne par ligne

### A. `extends ChangeNotifier`
- `ChangeNotifier` est une classe intégrée au framework Flutter (aucun package externe requis !).
- Elle implémente le **pattern Observer** : n'importe quel widget Flutter (via `ListenableBuilder` ou `addListener`) peut s'abonner à un `ChangeNotifier`. Dès que `notifyListeners()` est appelé, Flutter reconstruit automatiquement les widgets abonnés.

### B. L'encapsulation de l'état privé (`_running` et `_result`)
- En Dart, le préfixe `_` (underscore) rend une variable **privée** au fichier.
- Les écrans peuvent **lire** l'état via les getters publics (`running`, `completed`, `error`, `result`), mais ne peuvent **jamais** le modifier directement. Seule la méthode `execute(...)` contrôle les transitions d'état !

### C. La méthode `execute(FutureResult Function() cb)`
Décortiquons son fonctionnement :
1. **`FutureResult Function() cb`** : Le paramètre `cb` (*callback*) est une fonction anonyme asynchrone qui retourne un `FutureResult` (notre alias de `Future<Result<T>>`).
2. **`if (_running) return;`** : **Protection anti double-clic** ! Si un appel est déjà en cours, tout nouvel appel est ignoré tant que le premier n'est pas terminé. Cela évite par exemple de créer deux fois le même compte utilisateur ou deux fois la même turbine si l'utilisateur appuie nerveusement deux fois sur le bouton.
3. **Premier `notifyListeners()`** : Signale à l'écran de passer en mode chargement (`_running = true`).
4. **`_result = await cb();`** : Exécute la requête repository et capture le `Success` ou l'`Error`.
5. **Second `notifyListeners()`** : Signale à l'écran que l'opération est terminée (`_running = false`) et que le résultat est prêt à être lu (`result`).

---

## 4. Aperçu d'un ViewModel grâce à `StateNotifier`

Regardez à quel point nos futurs ViewModels deviendront propres et lisibles :
```dart
class SigninPageViewModel extends StateNotifier {
  final AuthenticationRepository repository;
  SigninPageViewModel({required this.repository});

  void signIn({required String email, required String password}) {
    execute(() async {
      return await repository.signIn(email: email, password: password);
    });
  }
}
```
Seulement 3 lignes de logique pour gérer le chargement, l'anti-double-clic, le succès et l'erreur !

---

## 5. Attendu final

Pour valider cette étape :
1. Créez le fichier [lib/utils/state_notifier.dart](file:///d:/PROJECT2026/windenergy/lib/utils/state_notifier.dart).
2. Lancez l'analyse statique :
   ```bash
   flutter analyze
   ```
3. **Ce que vous devez observer :**
   - Aucune erreur sur `state_notifier.dart`.
   - Vous disposez d'un moteur d'état MVVM léger, réutilisable et 100% natif Flutter.

Passons maintenant aux fondations visuelles de l'application dans l'[Étape 18 : Design System — Palette de Couleurs et Utilitaires UI](file:///d:/PROJECT2026/windenergy/tutoriel/jour%205/18_design_system_theme_et_utilitaires.md).
