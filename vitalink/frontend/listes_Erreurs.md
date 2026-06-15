# Liste des erreurs — `flutter run -d edge`

> Généré le 08/06/2026  
> Commande : `flutter run -d edge`  
> Résultat : **Échec de la compilation** — 19 erreurs

---

## Erreur 1 — Implémentations manquantes dans `ProfilRepositoryImpl`

**Fichier :** `lib/features/profil/data/repositories/profil_repository_impl.dart:8`

La classe `ProfilRepositoryImpl` implémente `ProfilRepository` mais ne fournit pas les méthodes suivantes :

| Méthode manquante | Définie dans |
|---|---|
| `createProfil` | `profil_repository.dart:14` |
| `deleteProfil` | `profil_repository.dart:20` |
| `getProfilByUserId` | `profil_repository.dart:11` |
| `profilExists` | `profil_repository.dart:23` |
| `profilStream` (getter) | `profil_repository.dart:26` |

**Solution :** Ajouter les implémentations manquantes dans `ProfilRepositoryImpl`.

---

## Erreur 2 — Signature `getProfil()` incorrecte

**Fichier :** `lib/features/profil/data/repositories/profil_repository_impl.dart:14`

```dart
// Défini dans ProfilRepositoryImpl (ERREUR) :
Future<Either<Failure, ProfilEntity?>> getProfil(String userId) async { ... }

// Défini dans ProfilRepository (attendu) :
Future<Either<Failure, ProfilEntity?>> getProfil();
```

La méthode implémentée accepte un paramètre `String userId` alors que l'interface n'en attend pas.

**Solution :** Aligner la signature des deux méthodes.

---

## Erreur 3 — Type de retour `updateProfil()` incorrect

**Fichier :** `lib/features/profil/data/repositories/profil_repository_impl.dart:24`

```dart
// Retour actuel (ERREUR) :
Future<Either<Failure, void>> updateProfil(ProfilEntity profil)

// Retour attendu :
Future<Either<Failure, ProfilEntity>> updateProfil(ProfilEntity profil)
```

**Solution :** Changer le type de retour de `void` vers `ProfilEntity`.

---

## Erreur 4 — Null safety : `profil.prenom`

**Fichier :** `lib/features/sos/presentation/pages/sos_page.dart:135`

```dart
_patientPrenom = profil.prenom;
// 'profil' est ProfilEntity? → propriété inaccessible sans vérification null
```

**Solution :** Utiliser `profil?.prenom` ou `profil!.prenom`.

---

## Erreur 5 — Null safety : `profil.groupeSanguin`

**Fichier :** `lib/features/sos/presentation/pages/sos_page.dart:137`

```dart
_patientGroupeSanguin = profil.groupeSanguin ?? 'O+';
```

**Solution :** Utiliser `profil?.groupeSanguin ?? 'O+'`.

---

## Erreur 6 — Null safety : `profil.allergiesMedicamenteuses`

**Fichier :** `lib/features/sos/presentation/pages/sos_page.dart:139`

```dart
...profil.allergiesMedicamenteuses,
```

**Solution :** Utiliser `profil?.allergiesMedicamenteuses ?? []`.

---

## Erreur 7 — Null safety : `profil.allergiesAlimentaires`

**Fichier :** `lib/features/sos/presentation/pages/sos_page.dart:140`

```dart
...profil.allergiesAlimentaires,
```

**Solution :** Utiliser `profil?.allergiesAlimentaires ?? []`.

---

## Erreur 8 — Null safety : `profil.contactUrgenceTelephone`

**Fichier :** `lib/features/sos/presentation/pages/sos_page.dart:143`

```dart
_patientTelephone = profil.contactUrgenceTelephone ?? '';
```

**Solution :** Utiliser `profil?.contactUrgenceTelephone ?? ''`.

---

## Erreur 9 — Getter `user` introuvable sur `AuthState`

**Fichier :** `lib/features/auth/data/datasources/auth_remote_datasource.dart:71`

```dart
final user = data.user;
// 'data' est de type AuthState → le getter 'user' n'existe pas dans gotrue 2.20.0
```

**Solution :** Vérifier l'API de `AuthState` dans la version 2.20.0 de `gotrue`. L'API a probablement changé (ex. `data.session?.user`).

---

## Erreur 10 — Conflit d'import `AuthException` (multiples occurrences)

**Fichier :** `lib/features/auth/data/datasources/auth_remote_datasource.dart`

`AuthException` est importé de **deux sources** :
- `package:gotrue/src/types/auth_exception.dart`
- `package:vitalink/core/errors/exceptions.dart` (local)

**Occurrences en conflit :** lignes 98, 107, 110, 115, 133, 150, 164, 175, 196, 204

**Solution :** Renommer l'un des deux avec un alias (`hide` / `as` / `show`), ou utiliser le chemin complet.

---

## Erreur 11 — Erreur interne du compilateur Dart

```
Unhandled exception:
Unsupported operation: Unsupported invalid type InvalidType(<invalid>)
```

**Cause probable :** Le compilateur Dart pour le web plante sur les erreurs précédentes. Peut être résolu en corrigeant les 10 erreurs listées ci-dessus.

---

## Résumé

| Catégorie | Nombre |
|---|---|
| Implémentations manquantes (interface) | 5 |
| Signature incorrecte | 1 |
| Type de retour incorrect | 1 |
| Null safety (sos_page.dart) | 5 |
| API gotrue (AuthState.user) | 1 |
| Conflit d'import AuthException | 10 occurrences |
| Erreur compilateur interne | 1 |
| **Total** | **~24 problèmes** |

### Fichiers concernés

1. `lib/features/profil/data/repositories/profil_repository_impl.dart`
2. `lib/features/sos/presentation/pages/sos_page.dart`
3. `lib/features/auth/data/datasources/auth_remote_datasource.dart`
