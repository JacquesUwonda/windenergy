# Étape 5 : Couche Domaine — L'Entité Profile

Nous entrons maintenant au cœur de la **Clean Architecture** avec la couche **Domaine (Domain Layer)**. Dans cette étape, nous allons créer l'entité représentant le technicien ou opérateur du parc éolien : le `Profile`.

---

## 1. Qu'est-ce qu'une "Entité" dans le Domain ?

Une **Entité (Entity)** est un objet qui encapsule les données et règles métier fondamentales de notre application. 

### Règle d'or de l'Entité :
- L'entité doit être **purement Dart**. Elle ne doit importer aucun paquet de base de données (pas de Supabase, pas de Firebase, pas de SQLite) et aucun widget graphique (`material.dart`).
- Elle représente la vérité métier, peu importe d'où proviennent les données.
- Elle doit être **immuable** (`immutable`) : ses propriétés sont déclarées `final`. Pour modifier une information, on crée une nouvelle instance de l'objet plutôt que de muter l'objet existant.

---

## 2. Conception de l'entité `Profile`

Pour gérer notre parc éolien, chaque utilisateur connecté possède :
- Un identifiant unique (`id` sous forme d'UUID provenant du système d'authentification).
- Une adresse email (`email`).
- Son nom complet (`fullName`).
- La date de création de son compte (`createdAt`).
- Une propriété calculée (`initials`) permettant d'extraire automatiquement les initiales du technicien (ex: `"Jean Dupont"` -> `"JD"`) pour les afficher dans son avatar circulaire !

---

## 3. Création du fichier `lib/features/domain/entities/profile.dart`

Créez le fichier [lib/features/domain/entities/profile.dart](file:///d:/PROJECT2026/windenergy/lib/features/domain/entities/profile.dart) et insérez le code suivant :

```dart
import "package:equatable/equatable.dart";

class Profile extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final DateTime? createdAt;

  const Profile({
    this.id = "",
    this.email = "",
    this.fullName = "",
    this.createdAt,
  });

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  List<Object?> get props => [id];
}
```

---

## 4. Explications détaillées du code

### 1. `class Profile extends Equatable` et `const Profile(...)`
- `Equatable` gère automatiquement la comparaison par valeur (`==` et `hashCode`) sur la base de `props => [id]`.
- Le mot-clé `const` permet à Dart de réutiliser la même instance mémoire immuable et d'optimiser les performances de l'application.
- Les paramètres nommés avec valeurs par défaut (`this.id = ""`) rendent le code plus lisible et protègent contre les valeurs nulles inattendues.

### 2. Pourquoi placer le getter `initials` directement dans l'Entité ?
Examinons attentivement cette logique :
```dart
String get initials {
  final parts = fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}
```
- `fullName.trim()` : Supprime les espaces inutiles au début et à la fin.
- `.split(RegExp(r'\s+'))` : Découpe le nom sur un ou plusieurs espaces consécutifs (expression régulière `\s+`).
- `.where((p) => p.isNotEmpty).toList()` : Élimine les éléments vides.
- **Gestion défensive des cas limites** :
  - Si `fullName` est vide (`""`), on renvoie `'?'` (aucun risque d'erreur `RangeError`).
  - S'il n'y a qu'un seul mot (`"Jacques"`), on renvoie `"J"`.
  - S'il y a plusieurs mots (`"Jacques Mbuyi"` ou `"Jean Luc Picard"`), on prend la première lettre du premier mot et la première lettre du dernier mot en majuscules (`"JM"` ou `"JP"`).

**Pourquoi ici et pas dans le widget d'avatar ?**  
Parce que calculer les initiales d'un profil est une règle de domaine réutilisable partout (avatar dans le header, page de profil, liste de techniciens) et très facile à tester unitairement sans lancer l'interface graphique !

---

## 5. Attendu final

Pour valider cette étape :
1. Vérifiez que le fichier [lib/features/domain/entities/profile.dart](file:///d:/PROJECT2026/windenergy/lib/features/domain/entities/profile.dart) est bien créé et contient le getter `initials`.
2. Lancez l'analyse statique :
   ```bash
   flutter analyze
   ```
3. **Ce que vous devez observer :**
   - Aucune erreur de compilation n'est levée.
   - Votre entité `Profile` est prête à être manipulée par nos repositories et nos widgets UI.

Passons maintenant à la modélisation de l'enregistrement de l'éolienne dans l'[Étape 6 : Couche Domaine — L'Entité PairingCode](file:///d:/PROJECT2026/windenergy/tutoriel/jour%201/06_couche_domaine_entite_pairing_code.md).
