# Étape 3 : Architecture logicielle MVVM et arborescence du projet

Dans cette étape cruciale, nous allons comprendre et mettre en place l'architecture du projet **WindEnergy**. L'architecture logicielle est ce qui sépare un simple prototype d'une application professionnelle maintenable, testable et évolutive.

---

## 1. Pourquoi une architecture ?

Dans une application industrielle de supervision, mélanger l'interface graphique (les widgets), les appels réseau (Supabase) et la logique métier dans un même fichier conduit inévitablement au phénomène de **"code spaghetti"** :
- Impossible d'écrire des tests automatisés rapides.
- Dépendance totale envers la technologie de base de données : si vous changez d'outil, vous devez réécrire tous vos écrans.
- Risque élevé de régressions à chaque modification.

Pour éviter cela, nous combinons les principes de la **Clean Architecture** (proposée par Robert C. Martin "Uncle Bob") avec le patron de conception **MVVM** (Model-View-ViewModel).

---

## 2. Les Couches du Projet WindEnergy

Notre code source dans `lib/` est rigoureusement compartimenté :

```text
┌────────────────────────────────────────────────────────┐
│                       CONFIG                           │
│       Service Locator (GetIt) & Initialisation         │
└───────────────────────────┬────────────────────────────┘
                            │ câble toutes les couches
                            ▼
┌────────────────────────────────────────────────────────┐
│                        UI                              │
│  Design System (themes, widgets) + Pages & ViewModels  │
└───────────────────────────┬────────────────────────────┘
                            │ appelle les contrats
                            ▼
┌────────────────────────────────────────────────────────┐
│                      DOMAIN                            │
│  Entités pures (Profile, Turbine...) & Contrats Repos  │
└───────────────────────────▲────────────────────────────┘
                            │ implémenté par
┌───────────────────────────┴────────────────────────────┘
│                       DATA                             │
│   Services (Supabase, GPS), Modèles DTO, Repositories  │
└────────────────────────────────────────────────────────┘
                            ▲
                            │ utilise
┌───────────────────────────┴────────────────────────────┘
│                      UTILS                             │
│  Result Pattern, ServerException & StateNotifier       │
└────────────────────────────────────────────────────────┘
```

### Rôle de chaque couche :
1. **`lib/utils/` (Les outils transverses)** :
   Contient la gestion des résultats fonctionnels (`Result<T>`, `Success<T>`, `Error<T>`), les exceptions techniques (`ServerException`) et la classe de base des ViewModels (`StateNotifier`).
2. **`lib/features/domain/` (Le Cœur Métier - Domaine)** :
   - `entities/` : Les objets métiers fondamentaux (`Profile`, `Turbine`, `PairingCode`, `Position`, `Telemetry`, `TelemetryHourly`).
   - `repositories/` : Les **interfaces abstraites** (contrats) définissant ce que l'application sait faire, sans se soucier du *comment*.
   - **Règle absolue :** Le Domaine ne dépend d'aucune bibliothèque externe (ni Supabase, ni HTTP, ni widgets Flutter).
3. **`lib/features/data/` (La Couche Données)** :
   - `services/` : Les contrats et implémentations techniques pour interagir avec les API et le matériel (`DbService`, `SupabaseService`, `PositionService`).
   - `repositories/` : L'implémentation concrète des repositories du Domaine qui orchestrent les services et gèrent la `Session`.
4. **`lib/features/ui/` (La Présentation MVVM)** :
   - `core/themes/` : Palette de couleurs centralisée (`DefaultColors`).
   - `core/ui_utils/` : Fonctions utilitaires d'affichage (formatage des nombres).
   - `core/widgets/` : Bibliothèque complète de composants graphiques réutilisables (boutons, formulaires, cartes éoliennes, boussole d'orientation).
   - `pages/` : Les écrans découpés par fonctionnalité (`signin`, `signup`, `turbines`, `add_turbine`, `pairing_code`, `tubine_detail`), chacun accompagné de son **ViewModel**.
5. **`lib/config/` (La Configuration)** :
   - `service_locator.dart` : Le chef d'orchestre qui charge `.env`, initialise Supabase et enregistre toutes nos dépendances dans `GetIt`.

---

## 3. Structure exacte des répertoires du projet

Voici l'arborescence complète que nous allons construire progressivement dans `lib/` :

```text
lib/
├── config/
│   └── service_locator.dart        # Initialisation .env, Supabase et GetIt (sl)
├── features/
│   ├── data/
│   │   ├── repositories/           # AuthenticationRepositoryImpl, ProfileRepositoryImpl, TurbineRepositoryImpl
│   │   │   └── session.dart        # Modélisation de la session active (userId)
│   │   └── services/               # DbService, PositionService
│   │       └── supabase/           # SupabaseService et ses modèles DTO (fromMap)
│   │           └── models/
│   ├── domain/
│   │   ├── entities/               # Profile, PairingCode, Position, Turbine, Telemetry, TelemetryHourly
│   │   └── repositories/           # AuthenticationRepository, ProfileRepository, TurbineRepository
│   └── ui/
│       ├── core/
│       │   ├── themes/             # default.dart (DefaultColors)
│       │   ├── ui_utils/           # ui_utils.dart (UiUtils)
│       │   └── widgets/            # Tous les composants réutilisables du Design System
│       └── pages/
│           ├── signin/             # SigninPage + SigninPageViewModel
│           ├── signup/             # SignupPage + SignupPageViewModel
│           ├── turbines/           # TurbinesPage + TurbinesPageViewModel
│           ├── add_turbine/        # AddTurbinePage + AddTurbinePageModel
│           ├── pairing_code/       # PairingCodePage + PairingCodeViewModel
│           └── tubine_detail/      # TurbineDetailPage + TurbineDetailPageViewModel
├── utils/
│   ├── exceptions.dart             # ServerException
│   ├── result.dart                 # Result<T>, Success<T>, Error<T>, FutureResult<T>
│   └── state_notifier.dart         # StateNotifier (base des ViewModels MVVM)
└── main.dart                       # Point d'entrée et table des routes nommées
```

---

## 4. Attendu final

Pour valider cette étape :
1. Créez les dossiers de base dans `lib/` (`config`, `utils`, `features/domain`, `features/data`, `features/ui`).
2. Vous comprenez clairement que :
   - Le **Domain** est le cœur indépendant.
   - La **Data** fournit les données via des services et repositories.
   - L'**UI** sépare le Design System (`core/`) des écrans et ViewModels (`pages/`).
   - La **Config** relie le tout proprement grâce à `GetIt`.

Passons à la gestion fonctionnelle des erreurs dans l'[Étape 4 : Gestion des erreurs avec le Pattern Result et ServerException](file:///d:/PROJECT2026/windenergy/tutoriel/jour%201/04_pattern_result_gestion_erreurs.md).
