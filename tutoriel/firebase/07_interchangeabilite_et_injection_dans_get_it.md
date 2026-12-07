# Firebase Étape 7 : Interchangeabilité Totale et Injection dans `service_locator.dart`

Dans cette dernière étape du module Firebase, nous allons assister à la concrétisation ultime de tous les efforts architecturaux déployés depuis le Jour 1 : **la substitution transparente de backend**.

---

## 1. Le Principe de Substitution de Liskov (Le "L" de SOLID)

Rappelez-vous le principe de substitution de Liskov :
> *"Si une classe $S$ implémente une interface $T$, alors tout objet de type $T$ doit pouvoir être remplacé par un objet de type $S$ sans altérer le bon fonctionnement du programme."*

Dans **WindEnergy** :
- `DbService` est notre interface $T$.
- `SupabaseService` est une implémentation $S_1$.
- `FirebaseService` est une implémentation $S_2$.

Puisque nos Repositories (`AuthenticationRepositoryImpl`, `ProfileRepositoryImpl`, `TurbineRepositoryImpl`) dépendent uniquement de l'abstraction `DbService`, **ils ignorent totalement quel backend est branché** !

```text
                     ┌──────────────────┐
                     │    DbService     │ (Interface abstraite)
                     └────────▲─────────┘
                              │
               ┌──────────────┴──────────────┐
               │                             │
    ┌──────────────────┐          ┌──────────────────┐
    │ SupabaseService  │          │ FirebaseService  │
    └──────────────────┘          └──────────────────┘
```

---

## 2. Basculer de Supabase à Firebase dans `lib/config/service_locator.dart`

Où se fait le choix du backend dans notre code ? **En un seul et unique endroit : la fonction `initSl()` dans [lib/config/service_locator.dart](file:///d:/PROJECT2026/windenergy/lib/config/service_locator.dart) !**

Regardez comme le changement est chirurgical :

```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:windenergy/features/data/repositories/authentication_repository_impl.dart';
import 'package:windenergy/features/data/repositories/profile_repository_impl.dart';
import 'package:windenergy/features/data/repositories/turbine_repository_impl.dart';
import 'package:windenergy/features/data/services/db_service.dart';
import 'package:windenergy/features/data/services/supabase/supabase_service.dart';
// Import Firebase si vous activez Firebase :
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:windenergy/firebase_options.dart';
// import 'package:windenergy/features/data/services/firebase/firebase_service.dart';
import 'package:windenergy/features/domain/repositories/authentication_repository.dart';
import 'package:windenergy/features/domain/repositories/profile_repository.dart';
import 'package:windenergy/features/domain/repositories/turbine_repository.dart';
import 'package:windenergy/features/ui/pages/signin/signin_page_view_model.dart';
import 'package:windenergy/features/ui/pages/signup/signup_page_view_model.dart';
import 'package:windenergy/features/ui/pages/turbines/turbines_page_view_model.dart';

enum BackendType { supabase, firebase }

Future initSl({BackendType backend = BackendType.supabase}) async {
  final sl = GetIt.instance;

  // ========================================================
  // 1. CHOIX DU BACKEND (SEULE ZONE QUI CHANGE !)
  // ========================================================
  if (backend == BackendType.supabase) {
    await dotenv.load();
    final supabaseUrl = dotenv.get("supabase_url");
    final supabaseKey = dotenv.get("supabase_key");
    final supabase = await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseKey,
    );
    sl.registerCachedFactory<SupabaseClient>(() => supabase.client);
    sl.registerCachedFactory<DbService>(
      () => SupabaseService(supabaseClient: sl()),
    );
  } else {
    // Avec Firebase :
    // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    // sl.registerCachedFactory<DbService>(
    //   () => FirebaseService(
    //     auth: FirebaseAuth.instance,
    //     firestore: FirebaseFirestore.instance,
    //   ),
    // );
  }

  // ========================================================
  // 2. REPOSITORIES ET VIEWMODELS : 0 LIGNE MODIFIÉE !
  // ========================================================
  sl.registerCachedFactory<AuthenticationRepository>(
    () => AuthenticationRepositoryImpl(dbService: sl()),
  );
  sl.registerCachedFactory<TurbineRepository>(
    () => TurbineRepositoryImpl(dbService: sl()),
  );
  sl.registerCachedFactory<ProfileRepository>(
    () => ProfileRepositoryImpl(dbService: sl()),
  );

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

final sl = GetIt.instance;
```

---

## 3. Pourquoi les tests unitaires continuent-ils de passer ?

Rappelez-vous les tests unitaires écrits au [Jour 3 - Étape 14](file:///d:/PROJECT2026/windenergy/tutoriel/jour%203/14_tests_unitaires_des_repositories_avec_mocktail.md) :

```dart
class MockDbService extends Mock implements DbService {}
```

Dans nos tests, nous n'avions injecté ni `SupabaseService` ni `FirebaseService`, mais un `MockDbService`. 
Par conséquent :
- Le comportement de vos repositories a été validé de manière universelle.
- Que vous utilisiez Supabase en production ou Firebase sur un autre parc éolien, la logique métier et l'ensemble de vos écrans Flutter (`SigninPage`, `SignupPage`, `TurbinesPage`...) fonctionnent sans aucune modification !

---

## 4. Synthèse comparative finale : Supabase vs Firebase

| Situation | Privilégier Supabase | Privilégier Firebase |
| :--- | :--- | :--- |
| **Requêtes relationnelles complexes** (Jointures, calculs SQL avancés, vues agrégées) | ✅ **Idéal** (PostgreSQL natif) | ❌ Complexe (nécessite de la dénormalisation manuelle) |
| **Mode hors-ligne natif** (Techniciens en zone blanche sans aucun réseau) | ⚠️ Nécessite du code custom ou du cache local | ✅ **Exceptionnel** (Cache Firestore automatique) |
| **Souveraineté des données & Auto-hébergement** | ✅ **Idéal** (100% open-source, Docker sur site) | ❌ Propriétaire (Google Cloud uniquement) |
| **Intégration d'outils Google** (Analytics, Notifications Push FCM, Crashlytics) | ⚠️ Nécessite d'ajouter Firebase en parallèle | ✅ **Écosystème unifié en un clic** |

---

## 5. Attendu final

Pour valider l'ensemble du module Firebase :
1. Vous êtes capable d'expliquer comment basculer de `SupabaseService` à `FirebaseService` dans `lib/config/service_locator.dart` sans toucher à l'UI ni aux repositories.
2. Vous comprenez la complémentarité entre PostgreSQL (Supabase) et Firestore (Firebase).
3. Vous disposez de la boîte à outils complète pour bâtir des applications mobiles professionnelles parées pour n'importe quelle stack technologique !
