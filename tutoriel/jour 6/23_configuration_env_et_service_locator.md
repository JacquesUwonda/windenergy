# Étape 23 : Configuration `.env` et Service Locator (`service_locator.dart`)

Nous disposons désormais de toutes les briques de notre application : `SupabaseService`, les Repositories, et les ViewModels. Il nous manque une pièce essentielle : **qui crée ces objets et les branche ensemble au démarrage de l'application ?**

C'est le rôle du fichier [lib/config/service_locator.dart](file:///d:/PROJECT2026/windenergy/lib/config/service_locator.dart), combiné à la gestion sécurisée des clés d'API via un fichier `.env`.

---

## 1. Sécuriser vos clés Supabase avec `.env` et `flutter_dotenv`

**Règle d'or de sécurité :** On ne écrit **jamais** les clés d'API ou URLs de production en dur dans le code source Dart versionné sur Git.

### A. Créer le fichier `.env` à la racine du projet
À la racine de `windenergy/` (au même niveau que `pubspec.yaml`), créez un fichier nommé `.env` :

```env
supabase_url=https://VOTRE_PROJET.supabase.co
supabase_key=VOTRE_PUBLISHABLE_OR_ANON_KEY
```

### B. Protéger `.env` dans `.gitignore`
Vérifiez que la dernière ligne de votre fichier [.gitignore](file:///d:/PROJECT2026/windenergy/.gitignore) contient bien :
```gitignore
.env
```
Ainsi, Git ignorera toujours ce fichier confidentiel lors de vos `git push`.

> [!TIP]
> **Pour que `flutter_dotenv` trouve `.env` dans votre build mobile/web :**  
> Assurez-vous dans `pubspec.yaml` que la section `assets:` déclare bien `- .env` lorsque vous exécutez l'application sur émulateur ou téléphone :
> ```yaml
> flutter:
>   uses-material-design: true
>   assets:
>     - .env
> ```

---

## 2. Création de `lib/config/service_locator.dart`

Créez le fichier [lib/config/service_locator.dart](file:///d:/PROJECT2026/windenergy/lib/config/service_locator.dart) :

```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:windenergy/features/data/repositories/authentication_repository_impl.dart';
import 'package:windenergy/features/data/repositories/profile_repository_impl.dart';
import 'package:windenergy/features/data/repositories/turbine_repository_impl.dart';
import 'package:windenergy/features/data/services/db_service.dart';
import 'package:windenergy/features/data/services/supabase/supabase_service.dart';
import 'package:windenergy/features/domain/repositories/authentication_repository.dart';
import 'package:windenergy/features/domain/repositories/profile_repository.dart';
import 'package:windenergy/features/domain/repositories/turbine_repository.dart';
import 'package:windenergy/features/ui/pages/signin/signin_page_view_model.dart';
import 'package:windenergy/features/ui/pages/signup/signup_page_view_model.dart';
import 'package:windenergy/features/ui/pages/turbines/turbines_page_view_model.dart';

Future initSl() async {
  final sl = GetIt.instance;

  // 1. Chargement des variables d'environnement (.env)
  await dotenv.load();
  final supabaseUrl = dotenv.get("supabase_url");
  final supabaseKey = dotenv.get("supabase_key");

  // 2. Initialisation du client Supabase
  final supabase = await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseKey,
  );
  sl.registerCachedFactory<SupabaseClient>(() => supabase.client);

  // 3. Enregistrement de la couche Service (Data)
  sl.registerCachedFactory<DbService>(
    () => SupabaseService(supabaseClient: sl()),
  );

  // 4. Enregistrement des Repositories (liaison Contrat Domain -> Implémentation Data)
  sl.registerCachedFactory<AuthenticationRepository>(
    () => AuthenticationRepositoryImpl(dbService: sl()),
  );
  sl.registerCachedFactory<TurbineRepository>(
    () => TurbineRepositoryImpl(dbService: sl()),
  );
  sl.registerCachedFactory<ProfileRepository>(
    () => ProfileRepositoryImpl(dbService: sl()),
  );

  // 5. Enregistrement des ViewModels (Couche UI)
  sl.registerCachedFactory<SigninPageViewModel>(
    () => SigninPageViewModel(repository: sl()),
  );
  sl.registerCachedFactory<SignupPageViewModel>(
    () => SignupPageViewModel(repository: sl()),
  );
  sl.registerCachedFactory<TurbinesPageViewModel>(
    () => TurbinesPageViewModel(
      turbineRepository: sl(),
      profileRepository: sl(),
      authenticationRepository: sl(),
    ),
  );
}

/// Raccourci global pratique (`sl`) pour récupérer les dépendances dans les pages.
final sl = GetIt.instance;
```

---

## 3. Analyse pédagogique : Comprendre la magie de `sl()`

### A. Comment fonctionne l'appel `sl()` sans paramètres ?
Regardez cette ligne :
```dart
sl.registerCachedFactory<AuthenticationRepository>(
  () => AuthenticationRepositoryImpl(dbService: sl()),
);
```
Pourquoi n'avons-nous pas eu besoin d'écrire `sl.get<DbService>()` ?
- En Dart, `GetIt` définit une méthode `call<T>()`, ce qui permet d'appeler l'objet `sl` comme une fonction : `sl()`.
- Dart utilise l'**inférence de type** : il voit que le paramètre `dbService` attend un type `DbService`, donc `sl()` résout automatiquement `sl.get<DbService>()` !

### B. L'ordre d'enregistrement "du bas vers le haut"
Observez la logique pyramidale de `initSl()` :
1. **Infrastructure externe** : `.env` → `SupabaseClient`.
2. **Services Data** : `DbService` (reçoit `SupabaseClient`).
3. **Repositories** : `AuthenticationRepository`, `TurbineRepository`, `ProfileRepository` (reçoivent `DbService`).
4. **ViewModels** : `SigninPageViewModel`, `SignupPageViewModel`, `TurbinesPageViewModel` (reçoivent leurs Repositories).

### C. L'avantage ultime pour le changement de backend
Si demain vous passez sur **Firebase** (voir notre [Module Firebase](file:///d:/PROJECT2026/windenergy/tutoriel/firebase/07_interchangeabilite_et_injection_dans_get_it.md)), **seule l'étape 2 et 3 de ce fichier changent** (`SupabaseService` → `FirebaseService`). Tous les Repositories, ViewModels et Pages continuent de fonctionner sans une seule retouche !

---

## 4. Attendu final

Pour valider cette étape :
1. Vérifiez que [lib/config/service_locator.dart](file:///d:/PROJECT2026/windenergy/lib/config/service_locator.dart) est créé et que `.env` est dans `.gitignore`.
2. Lancez l'analyse statique :
   ```bash
   flutter analyze
   ```
3. **Ce que vous devez observer :**
   - Aucune erreur de compilation.
   - Toute la chaîne d'injection de dépendances de WindEnergy est désormais câblée.

Nous pouvons maintenant construire nos premiers écrans complets dans l'[Étape 24 : Écrans d'Authentification (`SigninPage` et `SignupPage`)](file:///d:/PROJECT2026/windenergy/tutoriel/jour%206/24_ecrans_authentification_signin_et_signup.md).
