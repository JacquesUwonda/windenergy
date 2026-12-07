# Tutoriel Flutter : Construction pas à pas du projet WindEnergy

Bienvenue dans ce cours complet d'ingénierie Flutter ! En tant qu'enseignant, je vous guide pas à pas dans la reproduction fidèle et la compréhension approfondie de l'application **WindEnergy**.

**WindEnergy** est une application professionnelle dédiée à la **supervision et au monitoring d'une station d'énergie éolienne**, permettant d'**enregistrer et appairer une éolienne** (via un code d'appairage sécurisé temporaire à 10 caractères) et de **la monitorer** (puissance électrique en Watts, vitesse de rotation du rotor en RPM, orientation de la nacelle sur boussole 2D et historique horaire).

Le cours est construit dans un **ordre strictement causal** : aucune étape n'utilise une classe ou un concept qui n'aurait pas déjà été créé et expliqué dans les étapes précédentes. Chaque fichier `.md` correspond à une notion/étape unique, explique en détail le **pourquoi** de chaque choix, décortique le code et se termine par un **attendu final**.

---

## 🧭 Sommaire complet du parcours

### 🌅 [Jour 1 : Fondations, Architecture et Modélisation du Domaine (Partie 1)](file:///d:/PROJECT2026/windenergy/tutoriel/jour%201/)
- [Étape 0 : Introduction générale et présentation du projet](file:///d:/PROJECT2026/windenergy/tutoriel/00_introduction.md)  
  *Mission de l'application WindEnergy, concepts clés pour débutant et feuille de route en 6 journées.*

- [Étape 1 : Création du projet et anatomie des fichiers](file:///d:/PROJECT2026/windenergy/tutoriel/jour%201/01_creation_projet_flutter.md)  
  *Initialisation du projet avec `flutter create`, anatomie complète des dossiers générés (`android`, `ios`, `lib`, etc.) et nettoyage du code de départ.*

- [Étape 2 : Gestion des dépendances avec `pubspec.yaml`](file:///d:/PROJECT2026/windenergy/tutoriel/jour%201/02_gestion_des_dependances.md)  
  *Rôle de `pubspec.yaml`, ajout des dépendances du projet (`equatable`, `get_it`, `supabase_flutter`, `flutter_dotenv`, `dotenv`, `http`, `google_fonts`, `mocktail`) et protection de `.env` dans `.gitignore`.*

- [Étape 3 : Architecture logicielle MVVM et arborescence du projet](file:///d:/PROJECT2026/windenergy/tutoriel/jour%201/03_architecture_mvvm_et_arborescence.md)  
  *Pourquoi l'architecture est indispensable, principes du MVVM combiné à la Clean Architecture, et structure complète des dossiers (`config`, `utils`, `domain`, `data`, `ui`).*

- [Étape 4 : Gestion des erreurs avec le Pattern Result et ServerException](file:///d:/PROJECT2026/windenergy/tutoriel/jour%201/04_pattern_result_gestion_erreurs.md)  
  *Pourquoi éviter les `try/catch` désordonnés ? Étude de `lib/utils/exceptions.dart` et `lib/utils/result.dart` (`Result<T>`, `Success<T>`, `Error<T>`, `FutureResult<T>`).*

- [Étape 5 : Couche Domaine — L'Entité Profile](file:///d:/PROJECT2026/windenergy/tutoriel/jour%201/05_couche_domaine_entite_profile.md)  
  *Qu'est-ce qu'une entité métier ? Étude de `lib/features/domain/entities/profile.dart` (immutabilité, constructeur const, `Equatable` et getter calculé `initials`).*

- [Étape 6 : Couche Domaine — L'Entité PairingCode (Enregistrement)](file:///d:/PROJECT2026/windenergy/tutoriel/jour%201/06_couche_domaine_entite_pairing_code.md)  
  *Modélisation du mécanisme d'appairage sécurisé : étude de `lib/features/domain/entities/pairing_code.dart` (`enum PairingStatus`, hash de sécurité, gestion des dates).*

---

### ☀️ [Jour 2 : Modélisation Spatiale & Énergétique, et Contrats du Domaine](file:///d:/PROJECT2026/windenergy/tutoriel/jour%202/)
- [Étape 7 : Couche Domaine — L'Entité Position (Géolocalisation)](file:///d:/PROJECT2026/windenergy/tutoriel/jour%202/07_couche_domaine_entite_position.md)  
  *Modélisation des coordonnées géodésiques de l'éolienne : étude de `lib/features/domain/entities/position.dart` (Value Object, encapsulation, `Equatable`).*

- [Étape 8 : Couche Domaine — L'Entité Turbine](file:///d:/PROJECT2026/windenergy/tutoriel/jour%202/08_couche_domaine_entite_turbine.md)  
  *Modélisation de l'éolienne industrielle : étude de `lib/features/domain/entities/turbine.dart` (`serialNumber`, `customName`, composition avec `Position`, `TurbineStatus`, getters `isOnline` et `statusDesc`).*

- [Étape 9 : Couche Domaine — Entités Télémétrie et Monitoring](file:///d:/PROJECT2026/windenergy/tutoriel/jour%202/09_couche_domaine_entites_telemetrie_et_monitoring.md)  
  *Modélisation de la télémétrie temps réel (`telemetry.dart` avec `rotationRpm`) et agrégée par heure (`telemetry_hourly.dart`) : puissance en Watts, rotation, giration et énergie en Watt-heure.*

- [Étape 10 : Couche Domaine — Contrats des Repositories](file:///d:/PROJECT2026/windenergy/tutoriel/jour%202/10_couche_domaine_contrats_repositories.md)  
  *Principe d'Inversion des Dépendances (DIP) et Ségrégation des Interfaces (ISP) : contrats abstraits `authentication_repository.dart`, `profile_repository.dart` et `turbine_repository.dart`.*

- [Étape 11 : Couche Données — Services Abstraits](file:///d:/PROJECT2026/windenergy/tutoriel/jour%202/11_couche_donnees_services_abstraits.md)  
  *Séparation des responsabilités techniques : étude des interfaces de services `position_service.dart` (GPS) et `db_service.dart` (contrat technique unifié).*

---

### 🚀 [Jour 3 : Session, Implémentations des Repositories et Tests Unitaires](file:///d:/PROJECT2026/windenergy/tutoriel/jour%203/)
- [Étape 12 : Gestion de Session et Injection de Dépendances avec GetIt](file:///d:/PROJECT2026/windenergy/tutoriel/jour%203/12_gestion_de_session_et_injection_get_it.md)  
  *Modélisation de l'utilisateur connecté via `Session`, distinction `registerSingleton` vs `registerCachedFactory`, et récupération via `GetIt`.*

- [Étape 13 : Couche Données — Implémentations des Repositories](file:///d:/PROJECT2026/windenergy/tutoriel/jour%203/13_couche_donnees_implementations_repositories.md)  
  *Implémentation concrète de `AuthenticationRepositoryImpl`, `ProfileRepositoryImpl` et `TurbineRepositoryImpl` : orchestration de la session, délégation à `DbService` et interception de `ServerException`.*

- [Étape 14 : Tests Unitaires des Repositories avec Mocktail](file:///d:/PROJECT2026/windenergy/tutoriel/jour%203/14_tests_unitaires_des_repositories_avec_mocktail.md)  
  *Tests automatisés sans base de données réelle : simulation de `DbService` avec `mocktail` (`when`, `thenAnswer`, `thenThrow`), vérification avec `expect` et couverture complète avec `flutter test`.*

---

### ⚡ [Jour 4 : Backend Supabase (SQL + Service Dart)](file:///d:/PROJECT2026/windenergy/tutoriel/jour%204/)
- [Étape 15 : Setup Supabase et Décryptage du Script SQL `windenergy.sql`](file:///d:/PROJECT2026/windenergy/tutoriel/jour%204/15_setup_supabase_et_script_sql_windenergy.md)  
  *Setup cloud Supabase, décryptage complet de `windenergy.sql` (extension `pgcrypto`, tables relationnelles, vues `turbines_with_status`, sécurité RLS, trigger `handle_new_user`, fonctions `turbine_insert_telemetry` et `turbine_activate`).*

- [Étape 16 : Couche Données — Modèles Supabase et SupabaseService](file:///d:/PROJECT2026/windenergy/tutoriel/jour%204/16_couche_donnees_supabase_modeles_et_service.md)  
  *Modèles DTO (`ProfileSupabaseModel`, `PositionSupabaseModel`, `TurbineSupabaseModel`, `PairingCodeSupabaseModel`) et implémentation concrète de `DbService` via `SupabaseService`.*

---

### 🎨 [Jour 5 : Moteur d'État MVVM et Design System Complet](file:///d:/PROJECT2026/windenergy/tutoriel/jour%205/)
- [Étape 17 : Le Moteur d'État MVVM avec `StateNotifier`](file:///d:/PROJECT2026/windenergy/tutoriel/jour%205/17_moteur_etat_state_notifier.md)  
  *Création de `lib/utils/state_notifier.dart` (`ChangeNotifier`, gestion générique de `running`/`result`/`error`, protection anti double-clic dans `execute`).*

- [Étape 18 : Design System — Palette de Couleurs et Utilitaires UI](file:///d:/PROJECT2026/windenergy/tutoriel/jour%205/18_design_system_theme_et_utilitaires.md)  
  *Centralisation des couleurs dans `DefaultColors` (`default.dart`) et formatage numérique européen dans `UiUtils.fmtNum` (`ui_utils.dart`).*

- [Étape 19 : Widgets de Base — Typographie, Logo, Cartes et Boutons](file:///d:/PROJECT2026/windenergy/tutoriel/jour%205/19_widgets_de_base_typographie_cartes_et_boutons.md)  
  *Construction des 7 briques de base (`Logo`, `Header1/2`, `HintLabel1/2/3`, `CustomCard`, `CustomFilledButton`, `BackButton`, `OutlineAction`, `CustomTextButton`, `ProfileButton`).*

- [Étape 20 : Widgets de Formulaire et Validation](file:///d:/PROJECT2026/windenergy/tutoriel/jour%205/20_widgets_de_formulaire_et_validation.md)  
  *Héritage de champs (`CustomTextFormField`, `EmailFormField`, `PasswordFormField`, `StringFormField`), `CustomFormLabel` et case à cocher interactive `TermValidation`.*

- [Étape 21 : Widgets Métier Éolien, Compte à Rebours et Boussole `CustomPainter`](file:///d:/PROJECT2026/windenergy/tutoriel/jour%205/21_widgets_metier_eolien_et_custom_painter.md)  
  *Composants spécialisés (`TurbineStatusIndicator`, `MetricIndicator`, `MetricCard1`, `TotalPowerCard`, `TurbineCard`, `CodeBoxes` avec `Semantics`, `PairingStep`, `PairingStatusCard` avec `Timer` + Dart 3 Records, et boussole vectorielle `OrientationCard` avec `CustomPainter`).*

---

### 🧭 [Jour 6 : ViewModels, Service Locator, Pages et Routage Final](file:///d:/PROJECT2026/windenergy/tutoriel/jour%206/)
- [Étape 22 : Couche Présentation — Les ViewModels MVVM](file:///d:/PROJECT2026/windenergy/tutoriel/jour%206/22_couche_presentation_viewmodels_mvvm.md)  
  *Création de `SigninPageViewModel`, `SignupPageViewModel` et `TurbinesPageViewModel` en étendant `StateNotifier`.*

- [Étape 23 : Configuration `.env` et Service Locator (`service_locator.dart`)](file:///d:/PROJECT2026/windenergy/tutoriel/jour%206/23_configuration_env_et_service_locator.md)  
  *Sécurisation des clés avec `.env` + `flutter_dotenv`, initialisation Supabase et câblage complet de toutes les couches dans `initSl()` avec `GetIt`.*

- [Étape 24 : Écrans d'Authentification (`SigninPage` et `SignupPage`)](file:///d:/PROJECT2026/windenergy/tutoriel/jour%206/24_ecrans_authentification_signin_et_signup.md)  
  *Assemblage des pages de connexion et d'inscription : `ListenableBuilder`, `addListener`, `SnackBar`, formulaire responsive anti-overflow et validation.*

- [Étape 25 : Écran Tableau de Bord des Éoliennes (`TurbinesPage`)](file:///d:/PROJECT2026/windenergy/tutoriel/jour%206/25_ecran_dashboard_turbines_page.md)  
  *Chargement initial dans `initState()`, filtrage typé `Success<T>`, `ListView.separated`, état vide, carte de puissance totale et déconnexion.*

- [Étape 26 : Écrans d'Ajout, Appairage et Détail d'Éolienne](file:///d:/PROJECT2026/windenergy/tutoriel/jour%206/26_ecrans_ajout_appairage_et_detail_turbine.md)  
  *Construction des 3 écrans métier complets : `AddTurbinePage`, `PairingCodePage` (génération aléatoire 10 caractères + compte à rebours) et `TurbineDetailPage` (métriques + boussole).*

- [Étape 27 : Assemblage Final dans `main.dart` et Navigation par Routes Nommées](file:///d:/PROJECT2026/windenergy/tutoriel/jour%206/27_assemblage_final_main_et_navigation.md)  
  *Initialisation asynchrone `await initSl()`, configuration de la table de routage `MaterialApp(routes: ...)` et validation finale avec `flutter test` et `flutter run`.*

---

### 🔥 [Module Spécialisé : Intégration Alternative avec Google Firebase](file:///d:/PROJECT2026/windenergy/tutoriel/firebase/)
*Apprenez à maîtriser l'écosystème Google Cloud / Firebase (y compris installation pas à pas de Node.js et dépannage Windows) et découvrez comment changer de backend dans `service_locator.dart` sans réécrire l'application.*

- [Étape 0 : Introduction à Firebase et Grand Comparatif Firebase vs Supabase](file:///d:/PROJECT2026/windenergy/tutoriel/firebase/00_introduction_et_comparatif_firebase_vs_supabase.md)
- [Étape 1 : Installation de Node.js, Console Firebase, Troubleshooting et FlutterFire CLI](file:///d:/PROJECT2026/windenergy/tutoriel/firebase/01_setup_firebase_console_et_flutterfire_cli.md)
- [Étape 2 : Firebase Authentication vs Supabase Auth](file:///d:/PROJECT2026/windenergy/tutoriel/firebase/02_firebase_authentication_vs_supabase_auth.md)
- [Étape 3 : Cloud Firestore — Les Fondations NoSQL vs PostgreSQL](file:///d:/PROJECT2026/windenergy/tutoriel/firebase/03_cloud_firestore_fondations_nosql_vs_postgresql.md)
- [Étape 4 : Sécurité des Données — Firestore Security Rules vs Supabase RLS](file:///d:/PROJECT2026/windenergy/tutoriel/firebase/04_securite_firestore_rules_vs_supabase_rls.md)
- [Étape 5 : Modèles de Données DTO Firebase](file:///d:/PROJECT2026/windenergy/tutoriel/firebase/05_modeles_donnees_firebase_dto.md)
- [Étape 6 : Implémentation Concrète de `FirebaseService`](file:///d:/PROJECT2026/windenergy/tutoriel/firebase/06_implementation_concrete_firebase_service.md)
- [Étape 7 : Interchangeabilité Totale et Injection dans `service_locator.dart`](file:///d:/PROJECT2026/windenergy/tutoriel/firebase/07_interchangeabilite_et_injection_dans_get_it.md)

---

## 📌 Méthode de travail recommandée

- **Suivez les étapes dans l'ordre chronologique (00 à 27)**.
- **Lisez attentivement les explications conceptuelles** pour comprendre le *pourquoi* avant le *comment*.
- **Consultez le module Firebase** pour comparer chaque brique technique et développer des compétences polyvalentes SQL & NoSQL.
- **Vérifiez systématiquement l'attendu final** à la fin de chaque étape pour vous assurer que votre code est valide avant de passer à la suite.
