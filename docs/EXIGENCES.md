# Exigences du mini-projet et leur réalisation

Pour chaque exigence de l'énoncé : où elle est réalisée dans l'application, et dans le code.

## Exigences obligatoires

### Firebase : Cloud Firestore

| Collection | Contenu | Code |
| --- | --- | --- |
| `meta/timetable`, `lines`, `stations`, `trains` | Horaires SNCFT : version, 4 lignes, 63 gares, 346 trains. Lecture seule pour l'application. | `lib/data/repositories.dart` (`FirestoreTimetableRemote`), `tools/seed_firestore.py` |
| `users/{uid}` | Profil : nom, gares favorites, jetons FCM, langue | `lib/data/user_data.dart` |
| `users/{uid}/follows` | Trains suivis, avec l'heure du rappel | idem, `lib/features/trains/follow.dart` |
| `users/{uid}/notifications` | Notifications reçues (écrites par le backend) | idem, `backend/src/index.ts` |
| `reports` | Signalements envoyés par le formulaire | idem, `lib/features/report/report_screen.dart` |

Les règles de sécurité (`firestore.rules`) protègent chaque collection : chacun ne lit et
n'écrit que ses propres données, et les horaires ne sont modifiables que par un compte dédié.

### Authentification (FirebaseAuth) : e-mail / mot de passe et Google Sign-In

- Écrans **Connexion**, **Créer un compte**, **Mot de passe oublié** (`lib/features/auth/`).
- Bouton « Continuer avec Google » (`google_sign_in` 7, jeton passé à FirebaseAuth).
- `lib/core/auth.dart` : `FirebaseAuthRepository`. Les erreurs Firebase deviennent des messages
  clairs dans les trois langues.
- Le routeur suit l'état de connexion : splash pendant la vérification, puis connexion ou
  application (`authRedirect` dans `lib/router/app_router.dart`).

### Formulaires avec validation (Form, TextFormField, validateurs)

| Formulaire | Champs validés |
| --- | --- |
| Connexion | e-mail (format), mot de passe (obligatoire) |
| Inscription | nom (2 caractères min.), e-mail, mot de passe (8 caractères, une lettre et un chiffre), confirmation identique |
| Mot de passe oublié | e-mail |
| Signaler un problème | type (liste déroulante obligatoire), n° de train (chiffres seulement, facultatif), description (10 à 1000 caractères) |
| Modifier le profil | nom |

Validateurs : `lib/features/auth/validators.dart`. Les erreurs s'affichent pendant la saisie
(`AutovalidateMode.onUserInteraction`), dans la langue choisie.

### Notifications push (firebase_messaging)

- **Premier plan :** `FirebaseMessaging.onMessage` affiche la notification avec
  `flutter_local_notifications` (Android ne l'affiche pas seul quand l'application est ouverte).
- **Arrière-plan / application fermée :** `firebaseMessagingBackgroundHandler`
  (`lib/core/notifications.dart`) ; Android affiche la notification dans le canal « Trains suivis ».
- **Un appui ouvre l'écran concerné :** chaque notification porte `route`
  (`/train/<id>?station=<id>`) ; `onMessageOpenedApp`, `getInitialMessage` et l'appui sur une
  notification locale ouvrent la fiche du train, après connexion si besoin.
- **Déclenchée par une action dans l'application :** « Suivre ce train » enregistre le suivi dans
  Firestore puis appelle le backend (`POST /follow`), qui envoie aussitôt « Train 161 suivi ».
  Le backend envoie aussi un rappel 10 minutes avant le départ (tâche planifiée chaque minute).
- **Backend :** `backend/`, un Cloudflare Worker gratuit. Il vérifie le jeton Firebase de
  l'utilisateur et utilise l'API FCM HTTP v1. La clé du compte de service reste côté serveur.

### Multilingue : français, anglais, arabe, avec RTL

- `flutter_localizations` + `intl`, fichiers `lib/l10n/app_fr.arb`, `app_en.arb`, `app_ar.arb`
  (193 textes chacun ; le français sert de modèle et de langue par défaut).
- Changement de langue dans **Paramètres** ; le choix est conservé.
- En arabe, toute l'interface passe de droite à gauche (menu latéral à droite, onglets inversés…),
  et les noms de gares sont en arabe.

### Thème clair / sombre conservé

- Bouton dans la barre d'application de chaque onglet, et choix Système / Clair / Sombre dans
  les Paramètres.
- Conservé avec `shared_preferences` et restauré au lancement (`lib/core/theme.dart`).

### Menus : Drawer, BottomNavigationBar, TabBar

- **BottomNavigationBar :** Accueil, Gares, Carte, Mes trains (`lib/features/shell/main_shell.dart`).
- **Drawer :** profil, trains en direct, jours fériés, signaler un problème, paramètres, à
  propos, déconnexion (`lib/features/shell/tab_scaffold.dart`).
- **TabBar :** fiche d'une gare (un onglet par direction) et « Mes trains » (Suivis /
  Notifications).

### Au moins 10 écrans distincts

18 écrans (liste complète dans le README) : splash, connexion, inscription, mot de passe oublié,
accueil, choix de gare, gares, fiche gare, carte, mes trains, fiche train, trains en direct,
jours fériés, signaler un problème, profil, modifier le profil, paramètres, à propos.

### Animations

| Animation | Où |
| --- | --- |
| `Hero` | logo du train, qui vole du splash à l'écran de connexion |
| `AnimatedContainer` | fiche train : la voie se remplit et le point grossit à mesure que le train avance |
| `AnimatedOpacity` | badge « En direct » (retard, à l'heure, supprimé) qui apparaît en fondu |
| `Lottie` | train animé (`assets/lottie/train.json`, dessiné pour le projet) dans les états vides |
| Autres | `AnimatedSwitcher` (bouton thème, favori), `AnimatedSize` (horaires dépliés), `AnimatedDefaultTextStyle` (compte à rebours) |

### Gestion de l'état : Riverpod

`flutter_riverpod` 3 : `Notifier` (thème, langue, gare choisie, jours fériés), `AsyncNotifier`
(horaires), `StreamProvider` (connexion, profil, suivis, notifications), `FutureProvider`
(position, flux en direct). Voir `lib/core/providers.dart`.

### Navigation avancée

- **Routes nommées :** `Routes` dans `lib/router/app_router.dart` (`goNamed`, `pushNamed`).
- **Passage d'arguments :** paramètres de chemin (`/stations/:stationId`, `/train/:trainId`),
  paramètres de requête (`?station=`, `?email=`), et valeur de retour (l'écran « Choisir une
  gare » renvoie la gare choisie à l'accueil avec `context.pop(id)`).
- **Navigation imbriquée :** `StatefulShellRoute` ; chaque onglet a sa propre pile
  (`/stations/:stationId` s'ouvre dans l'onglet Gares).

### API REST : http, FutureBuilder, ListView.builder

- **Trains en direct** (`lib/features/live/live_trains_screen.dart`) : `http` vers le suivi des
  trains de la SNCFT, affiché avec un `FutureBuilder` et un `ListView.builder`.
- Aussi en `http` : le calendrier des jours fériés (Google, format iCalendar), et le backend.

### Gestion des erreurs et du chargement

- `CircularProgressIndicator` : chargements, boutons pendant une requête, calendrier.
- `SnackBar` : erreurs de connexion, succès (suivi, signalement, profil), suppression.
- États vides (Lottie et messages) et états d'erreur avec bouton « Réessayer » : trains en direct,
  mes trains, recherche sans résultat, localisation refusée ou indisponible.

### Publicités : google_mobile_ads, identifiants de test uniquement

- Bannière en bas de l'accueil et de la fiche gare ; interstitiel à l'ouverture de la carte (une
  fois sur trois).
- Identifiants de test de Google uniquement : application `ca-app-pub-3940256099942544~3347511713`,
  bannière `…/9214589741`, interstitiel `…/1033173712` (`lib/core/config.dart`).

## Bonus

- **Base de données locale (Hive) pour le hors-ligne :** les horaires (copie de Firestore) et le
  calendrier des jours fériés sont gardés avec `hive_ce` (`lib/data/local_cache.dart`). Les
  départs et la carte fonctionnent sans réseau.
- Paiement en ligne et IA : non réalisés.

## Tests

71 tests Flutter (`flutter test`) : logique des horaires, jours fériés, flux en direct, dépôt
Firestore/Hive, validateurs, redirections de connexion, et chaque écran (formulaires, erreurs,
états vides, arabe de droite à gauche, petit écran). 4 tests du backend (`cd backend && npm test`).
