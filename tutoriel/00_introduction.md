# Étape 0 : Introduction générale et présentation du projet

Bienvenue dans ce cours ! En tant qu'enseignant, mon objectif est de vous accompagner pour passer du statut de développeur débutant ayant quelques notions de Flutter à celui d'un développeur capable d'architecturer une application industrielle complète selon les règles de l'art.

---

## 1. Présentation de l'application : "WindEnergy"

### Le contexte métier : Monitoring d'une station d'énergie éolienne
**WindEnergy** est une application professionnelle destinée à la supervision et à la gestion d'un parc éolien. Dans une station d'énergie éolienne, chaque turbine génère de l'électricité à partir de la force cinétique du vent.

L'application répond à trois besoins fondamentaux :
1. **Authentification & Gestion des Techniciens** :
   Chaque technicien possède un compte sécurisé (`Profile` avec extraction automatique de ses `initials`), lui donnant accès aux éoliennes qui lui sont attribuées sur le parc.
2. **Enregistrement et Appairage d'une Éolienne** :
   Lorsqu'un technicien prend en charge une nouvelle éolienne sur le site, il doit l'enregistrer (numéro de série, nom personnalisé, position GPS) et l'appairer via un code de sécurité temporaire à 10 caractères (`PairingCode` valable 15 minutes).
3. **Monitoring Énergétique en Temps Réel et Historique** :
   Une fois l'éolienne activée, l'application permet de surveiller :
   - La puissance électrique instantanée générée en Watts (`powerW`).
   - La vitesse de rotation du rotor en tours par minute (`rotationRpm`).
   - L'orientation de la nacelle par rapport au vent (`orientationDeg`) visualisée grâce à une boussole dessinée en 2D (`CustomPainter`).
   - Les statistiques horaires agrégées (`TelemetryHourly`) : puissance moyenne, pic maximal (`maxPowerW`), et énergie totale produite en Watt-heure (`energyWh`).
   - La puissance totale combinée de toutes les turbines actives du technicien via une vue SQL dédiée (`total_power_view`).

---

## 2. Les choix d'ingénierie logicielle

Ce projet applique les meilleures pratiques du développement logiciel professionnel :
- **Clean Architecture & MVVM** : Découpage strict et étanche en couches :
  - `domain` : Règles et entités métiers pures, indépendantes de tout framework et de toute base de données.
  - `data` : Services techniques (Supabase, GPS) et implémentation concrète des repositories.
  - `ui` : Design System complet (`themes`, `ui_utils`, `widgets`) + Écrans et ViewModels réactifs basés sur `StateNotifier`.
  - `config` : Service Locator centralisé (`service_locator.dart`) avec `GetIt` et variables d'environnement (`flutter_dotenv`).
  - `utils` : Gestion fonctionnelle des erreurs (`Result<T>`), exceptions (`ServerException`) et moteur d'état (`StateNotifier`).
- **Base de Données Cloud PostgreSQL / Supabase** : Un schéma SQL robuste (`windenergy.sql`) avec sécurité au niveau des lignes (**Row Level Security - RLS**), triggers automatiques et fonctions stockées, doublé d'un module alternatif complet **Firebase**.
- **Tests Automatisés avec `mocktail`** : Une couverture de tests unitaires garantissant qu'aucune régression ne s'infiltre dans le code.

---

## 3. Feuille de route du parcours d'apprentissage

Le tutoriel est divisé en **6 journées progressives** (+ un **module complet Firebase**) :
- **Jour 1 (Étapes 00 à 06)** : Fondations, dépendances (`flutter_dotenv` inclus), architecture, `Result`/`ServerException`, entités `Profile` et `PairingCode`.
- **Jour 2 (Étapes 07 à 11)** : Entités `Position`, `Turbine`, `Telemetry`/`TelemetryHourly`, contrats des Repositories et Services abstraits.
- **Jour 3 (Étapes 12 à 14)** : Gestion de `Session` avec `GetIt`, implémentations réelles des Repositories et tests unitaires avec `mocktail`.
- **Jour 4 (Étapes 15 à 16)** : Setup Supabase, décryptage de `windenergy.sql`, modèles DTO Supabase et `SupabaseService`.
- **Jour 5 (Étapes 17 à 21)** : Moteur d'état `StateNotifier`, palette `DefaultColors` & `UiUtils`, et construction complète du Design System (19 widgets réutilisables dont formulaires, compte à rebours `Timer` et boussole `CustomPainter`).
- **Jour 6 (Étapes 22 à 27)** : ViewModels MVVM, configuration `.env` & `service_locator.dart`, écrans (`SigninPage`, `SignupPage`, `TurbinesPage`, `AddTurbinePage`, `PairingCodePage`, `TurbineDetailPage`) et assemblage final du routage dans `main.dart`.

---

## 4. Attendu final de cette étape

À la fin de cette lecture d'introduction, vous devez :
1. Avoir une vision claire du rôle de l'application **WindEnergy** et des défis d'ingénierie qu'elle résout.
2. Connaître la structure en 6 journées de notre progression pédagogique.
3. Être prêt à débuter par la pratique avec l'[Étape 1 : Création du projet et anatomie des fichiers](file:///d:/PROJECT2026/windenergy/tutoriel/jour%201/01_creation_projet_flutter.md).
