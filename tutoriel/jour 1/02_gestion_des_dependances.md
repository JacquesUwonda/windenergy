# Étape 2 : Gestion des dépendances avec `pubspec.yaml`

En Flutter et Dart, la gestion des bibliothèques externes se fait via un fichier central nommé `pubspec.yaml`. Dans ce chapitre, nous allons comprendre comment fonctionne l'écosystème de paquets [pub.dev](https://pub.dev), pourquoi nous choisissons chaque dépendance pour **WindEnergy**, et comment les installer proprement.

---

## 1. Qu'est-ce que `pubspec.yaml` ?

Le fichier `pubspec.yaml` est le fichier d'identité et de configuration de votre application. Il utilise le format YAML (indentation par espaces obligatoire, pas de tabulations).

Il contient trois grandes catégories d'informations :
1. **Les métadonnées** : Le nom (`name`), la description, la version (`version: 1.0.0+1`), et la version minimale du SDK Dart (`environment.sdk`).
2. **Les dépendances (`dependencies`)** : Les paquets nécessaires au fonctionnement de l'application en production.
3. **Les dépendances de développement (`dev_dependencies`)** : Les paquets utilisés uniquement pendant le développement et les tests (comme les outils de linting).

---

## 2. Analyse des dépendances du projet WindEnergy

Pourquoi ces dépendances précises ? Dans un projet professionnel, chaque paquet ajouté doit avoir une justification technique claire.

| Dépendance | Catégorie | Pourquoi l'utiliser ? |
| :--- | :--- | :--- |
| **`cupertino_icons`** | UI | Fournit des icônes de style iOS complémentaires aux icônes Material standard. |
| **`equatable`** | Logique métier | En Dart, deux instances d'objets distincts avec les mêmes données ne sont pas égales par défaut (`o1 != o2`). `Equatable` permet la comparaison par valeur sans réécrire manuellement `==` et `hashCode`. |
| **`get_it`** | Architecture | Un conteneur d'inversion de contrôle (Service Locator). Il permet d'enregistrer nos services, repositories et ViewModels une seule fois et de les récupérer partout sans coupler nos classes. |
| **`supabase_flutter`** | Backend | SDK officiel pour interagir avec le cloud Supabase (authentification des techniciens, base PostgreSQL, tables de turbines et mesures). |
| **`flutter_dotenv`** | Sécurité / Config | Permet de charger en Flutter un fichier `.env` contenant les variables d'environnement (`supabase_url`, `supabase_key`) sans exposer les clés en dur dans le code Git. |
| **`dotenv`** | Sécurité (Dart pur) | Utilitaire Dart de lecture de fichiers `.env` (utile côté scripts ou tests Dart purs). |
| **`google_fonts`** | Design UI | Télécharge et met en cache automatiquement la police **Inter** (`GoogleFonts.inter`) utilisée dans tout notre Design System. |
| **`http`** | Réseau | Client HTTP standard pour effectuer des requêtes REST vers des API externes ou des passerelles IoT d'éoliennes. |
| **`mocktail`** | Tests | Bibliothèque de mock moderne pour Dart (sans génération de code), indispensable pour tester nos repositories sans serveur réel. |
| **`mock_supabase_http_client`** | Tests | Permet de simuler les réponses HTTP de Supabase lors des tests automatisés. |
| **`flutter_lints`** | Qualité (Dev) | Ensemble officiel de règles d'analyse statique pour garantir un code propre et conforme aux standards de la communauté Flutter. |

---

## 3. Comment ajouter ces dépendances au projet ?

La méthode recommandée est d'utiliser la commande officielle `flutter pub add` dans votre terminal :

```bash
# 1. Dépendances principales
flutter pub add cupertino_icons equatable get_it google_fonts supabase_flutter flutter_dotenv dotenv http mocktail mock_supabase_http_client

# 2. Dépendance de développement (linter)
flutter pub add dev:flutter_lints
```

Cette commande modifie automatiquement votre `pubspec.yaml` et télécharge les paquets.

---

## 4. Le fichier `pubspec.yaml` complet de référence

Voici la configuration exacte de votre projet dans [pubspec.yaml](file:///d:/PROJECT2026/windenergy/pubspec.yaml) :

```yaml
name: windenergy
description: "A new Flutter project."
publish_to: 'none'

version: 1.0.0+1

environment:
  sdk: ^3.13.1

dependencies:
  flutter:
    sdk: flutter

  cupertino_icons: ^1.0.8
  equatable: ^3.0.0
  get_it: ^9.3.0
  mocktail: ^1.0.5
  google_fonts: ^9.0.0
  supabase_flutter: ^2.18.3
  mock_supabase_http_client: ^0.1.0
  dotenv: ^4.2.0
  http: ^1.6.0
  flutter_dotenv: ^6.0.2

dev_dependencies:
  flutter_test:
    sdk: flutter

  flutter_lints: ^6.0.0

flutter:
  uses-material-design: true
```

> [!TIP]
> **Sécurité Git dès le début !** Pensez à vérifier que `.env` figure bien à la fin de votre fichier [.gitignore](file:///d:/PROJECT2026/windenergy/.gitignore) afin que vos clés Supabase ne soient jamais envoyées par erreur sur GitHub.

Une fois le fichier enregistré, exécutez toujours dans votre terminal :
```bash
flutter pub get
```
Cette commande vérifie la compatibilité des versions, résout l'arbre de dépendances et met à jour le fichier `pubspec.lock`.

---

## 5. Attendu final

Pour valider cette étape :
1. Lancez dans le terminal :
   ```bash
   flutter pub get
   ```
2. **Ce que vous devez observer :**
   - Le terminal affiche : `Got dependencies!` (code de sortie `0`).
   - Aucun message de conflit de dépendance ne s'affiche.
   - Le fichier `pubspec.lock` est présent et à jour à la racine du projet.

Toutes nos briques techniques sont prêtes ! Passons à l'[Étape 3 : Architecture logicielle MVVM et arborescence du projet](file:///d:/PROJECT2026/windenergy/tutoriel/jour%201/03_architecture_mvvm_et_arborescence.md).
