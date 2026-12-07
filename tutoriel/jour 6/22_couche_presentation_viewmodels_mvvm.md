# Étape 22 : Couche Présentation — Les ViewModels MVVM

Nous entrons dans le **Jour 6**, où toutes les pièces de notre architecture s'assemblent enfin !

Dans le patron **MVVM** (*Model - View - ViewModel*), le **ViewModel** est le pont intelligent entre les **Vues** (les écrans Flutter) et le **Domaine** (les Repositories abstraits). Grâce à notre classe mère `StateNotifier` construite à l'[Étape 17](file:///d:/PROJECT2026/windenergy/tutoriel/jour%205/17_moteur_etat_state_notifier.md), nos ViewModels sont remarquablement concis et lisibles.

Dans cette étape, nous créons les **3 ViewModels opérationnels** du projet :
1. `SigninPageViewModel` (Connexion).
2. `SignupPageViewModel` (Inscription).
3. `TurbinesPageViewModel` (Tableau de bord des éoliennes).

---

## 1. `SigninPageViewModel`

Créez le fichier [lib/features/ui/pages/signin/signin_page_view_model.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/pages/signin/signin_page_view_model.dart) :

```dart
import 'package:windenergy/features/domain/repositories/authentication_repository.dart';
import 'package:windenergy/utils/state_notifier.dart';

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

### Pourquoi c'est si propre ?
- `SigninPageViewModel` dépend uniquement de l'interface abstraite `AuthenticationRepository` (jamais de `SupabaseService` ni de `FirebaseService`).
- Il hérite de `StateNotifier` : quand `signIn(...)` est appelé, `execute(...)` passe automatiquement `running = true`, exécute le repository, stocke le `Success` ou l'`Error` dans `result`, puis repasse `running = false` en notifiant la vue !

---

## 2. `SignupPageViewModel`

Créez le fichier [lib/features/ui/pages/signup/signup_page_view_model.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/pages/signup/signup_page_view_model.dart) :

```dart
import 'package:windenergy/features/domain/repositories/authentication_repository.dart';
import 'package:windenergy/utils/state_notifier.dart';

class SignupPageViewModel extends StateNotifier {
  final AuthenticationRepository repository;

  SignupPageViewModel({required this.repository});

  void signUp({
    required String fullName,
    required String email,
    required String password,
  }) {
    execute(() async {
      return await repository.signUp(
        fullName: fullName,
        email: email,
        password: password,
      );
    });
  }
}
```

---

## 3. `TurbinesPageViewModel`

Contrairement aux écrans d'authentification qui n'ont besoin que d'un seul repository, le tableau de bord du parc éolien doit orchestrer **3 repositories** :
- `TurbineRepository` : compter les turbines, lire la puissance totale et la liste des éoliennes.
- `ProfileRepository` : charger le profil du technicien (pour afficher ses initiales dans `ProfileButton`).
- `AuthenticationRepository` : permettre au technicien de se déconnecter (`signOut`).

Créez le fichier [lib/features/ui/pages/turbines/turbines_page_view_model.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/pages/turbines/turbines_page_view_model.dart) :

```dart
import 'package:windenergy/features/domain/repositories/authentication_repository.dart';
import 'package:windenergy/features/domain/repositories/profile_repository.dart';
import 'package:windenergy/features/domain/repositories/turbine_repository.dart';
import 'package:windenergy/utils/state_notifier.dart';

class TurbinesPageViewModel extends StateNotifier {
  final TurbineRepository turbineRepository;
  final ProfileRepository profileRepository;
  final AuthenticationRepository authenticationRepository;

  TurbinesPageViewModel({
    required this.turbineRepository,
    required this.profileRepository,
    required this.authenticationRepository,
  });

  void readCount() {
    execute(() async {
      return await turbineRepository.readCount();
    });
  }

  void readTurbines() {
    execute(() async {
      return await turbineRepository.readTurbines();
    });
  }

  void readTelemetries() {
    // Prévu pour le chargement des télémétries en direct
  }

  void readProfile() {
    execute(() async {
      return await profileRepository.readProfile();
    });
  }

  void signOut() {
    execute(() async {
      return await authenticationRepository.signOut();
    });
  }

  void readTotalPowerW() {
    execute(() async {
      return await turbineRepository.readTotalPowerW();
    });
  }
}
```

### Remarque importante d'architecture :
Notez que les 3 repositories sont injectés par le constructeur (`required this.turbineRepository`, etc.). Aucun `new` n'est fait à l'intérieur du ViewModel : c'est le **Service Locator** (étape suivante !) qui se charge de tout assembler automatiquement.

---

## 4. Attendu final

Pour valider cette étape :
1. Vérifiez que les 3 ViewModels existent :
   - [signin_page_view_model.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/pages/signin/signin_page_view_model.dart)
   - [signup_page_view_model.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/pages/signup/signup_page_view_model.dart)
   - [turbines_page_view_model.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/pages/turbines/turbines_page_view_model.dart)
2. Lancez :
   ```bash
   flutter analyze
   ```
3. **Ce que vous devez observer :**
   - Aucune erreur de compilation.
   - Tous les composants nécessaires sont prêts pour être enregistrés dans notre conteneur d'injection de dépendances !

Passons à l'[Étape 23 : Configuration `.env` et Service Locator (`service_locator.dart`)](file:///d:/PROJECT2026/windenergy/tutoriel/jour%206/23_configuration_env_et_service_locator.md).
