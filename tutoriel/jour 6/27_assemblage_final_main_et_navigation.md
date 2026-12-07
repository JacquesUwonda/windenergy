# Étape 27 : Assemblage Final dans `main.dart` et Navigation par Routes Nommées

Nous arrivons à la dernière étape du parcours actuel : **allumer le moteur !**
À l'Étape 1, nous avions vidé `lib/main.dart`. Aujourd'hui, nous allons le connecter à notre Service Locator (`initSl()`) et configurer la table de **navigation par routes nommées** vers tous nos écrans.

---

## 1. Le code source : `lib/main.dart`

Ouvrez et mettez à jour [lib/main.dart](file:///d:/PROJECT2026/windenergy/lib/main.dart) :

```dart
import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/pages/pairing_code/pairing_code_page.dart';
import 'package:windenergy/features/ui/pages/signin/signin_page.dart';
import 'package:windenergy/features/ui/pages/signup/signup_page.dart';
import 'package:windenergy/features/ui/pages/tubine_detail/turbine_detail_page.dart';
import 'package:windenergy/features/ui/pages/turbines/turbines_page.dart';
import 'package:windenergy/config/service_locator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initSl();
  runApp(
    MaterialApp(
      title: "windenergy",
      routes: {
        "/": (BuildContext context) => SigninPage(),
        "/signup": (BuildContext context) => SignupPage(),
        "/turbines": (BuildContext context) => TurbinesPage(),
        "/turbine_detail": (BuildContext context) => TurbineDetailPage(),
        "/pairing_code": (BuildContext context) => PairingCodePage(),
        "/profile": (BuildContext context) => Container(),
      },
    ),
  );
}
```

---

## 2. Explications détaillées pour débutant

### A. Pourquoi `void main() async` et `await initSl()` ?
- `initSl()` effectue deux opérations asynchrones avant que l'application ne puisse afficher le moindre écran :
  1. Lire le fichier `.env` sur le disque (`await dotenv.load()`).
  2. Initialiser le SDK Supabase (`await Supabase.initialize(...)`).
- Le mot-clé `await` garantit que `GetIt` est **100% prêt** avant que `SigninPage` n'exécute `sl.get<SigninPageViewModel>()` !
- `WidgetsFlutterBinding.ensureInitialized();` initialise le pont natif Flutter dès qu'on utilise des plugins asynchrones avant `runApp(...)`.

### B. Comment fonctionnent les Routes Nommées (`routes: { ... }`) ?
Dans `MaterialApp`, au lieu de spécifier `home: SigninPage()`, nous définissons un dictionnaire associant une adresse (route) à un constructeur de page :

| Route | Écran affiché | Rôle |
| :--- | :--- | :--- |
| `"/"` | `SigninPage` | Route racine lancée par défaut à l'ouverture de l'app. |
| `"/signup"` | `SignupPage` | Création d'un nouveau compte technicien. |
| `"/turbines"` | `TurbinesPage` | Tableau de bord de supervision des éoliennes. |
| `"/turbine_detail"` | `TurbineDetailPage` | Vue détaillée des métriques et de la boussole d'orientation. |
| `"/pairing_code"` | `PairingCodePage` | Affichage et régénération du code d'appairage 10 caractères. |
| `"/profile"` | `Container()` | Emplacement réservé pour la future page de profil. |

### C. Différence entre `pushNamed` et `pushReplacementNamed`
Dans nos écrans, vous avez vu :
```dart
Navigator.of(context).pushReplacementNamed("/turbines");
```
- **`pushNamed`** empile le nouvel écran au-dessus de l'ancien (l'utilisateur peut utiliser le bouton retour pour revenir en arrière).
- **`pushReplacementNamed`** **remplace** l'écran courant dans la pile de navigation : ainsi, une fois connecté sur `"/turbines"`, appuyer sur le bouton Retour du téléphone ne ramène pas accidentellement sur l'écran de connexion !

---

## 3. Attendu final (Validation globale du projet)

Pour valider l'ensemble des 6 journées :
1. Vérifiez que votre fichier `.env` contient vos identifiants Supabase valides (`supabase_url` et `supabase_key`).
2. Lancez tous les tests unitaires :
   ```bash
   flutter test
   ```
   **Attendu :** Tous les tests de la couche Données passent au vert (`All tests passed!`).
3. Lancez l'application sur votre émulateur, téléphone ou navigateur :
   ```bash
   flutter run
   ```
4. **Ce que vous devez observer :**
   - L'application démarre sur `SigninPage` avec le logo WindEnergy, la police Inter et la palette vert-bleu industriel.
   - Vous pouvez naviguer vers `SignupPage`, créer un compte ou vous connecter avec un compte Supabase existant.
   - Une fois authentifié, l'application charge vos turbines depuis Supabase et affiche le tableau de bord `TurbinesPage` !

🎉 **Félicitations !** Vous avez reproduit et compris de bout en bout une véritable application Flutter professionnelle en Clean Architecture + MVVM, de la base de données PostgreSQL Supabase jusqu'aux composants graphiques avancés et au routage !
