# FoldScanner

Application Flutter pour ordinateur (Windows ou Linux) qui **scanne les dossiers d'installation des logiciels** et détecte ceux qui sont **vulnérables**, en comparant la structure de chaque dossier à des **signatures**.

Une signature est la liste des fichiers et sous-dossiers attendus dans le dossier d'installation d'une version précise d'un logiciel. Les signatures sont stockées dans une base **Supabase** en ligne ; l'application en garde une **copie locale**, mise à jour sur demande, qui lui permet de scanner même sans connexion.

## Principe de détection

1. L'application liste les sous-dossiers du dossier choisi : ce sont les logiciels candidats.
2. Pour chaque candidat, elle relève tous ses chemins (fichiers et dossiers, relatifs, séparés par `/`).
3. Elle calcule, pour chaque signature, le pourcentage de chemins de la signature retrouvés dans le dossier. Les fichiers en plus ne comptent pas.
4. Une signature correspond à partir de **90 %**. S'il y en a plusieurs, on garde le meilleur pourcentage, puis, à égalité, celle qui a le plus de chemins.
5. Logiciel reconnu avec des failles liées à sa version : **vulnérable**. Reconnu sans faille : **sain**. Aucune correspondance : **inconnu** (ignoré, simplement compté).

Un dossier qui ne peut pas être lu (permission refusée) est compté à part et signalé, sans arrêter le scan.

## Prérequis

- Flutter (canal stable) avec le support desktop activé.
- **Windows** : Visual Studio avec la charge de travail « Développement Desktop en C++ » (voir `flutter doctor`).
- Un compte Supabase gratuit (https://supabase.com).

## Mise en route

### 1. La base de données Supabase

1. Créer un projet Supabase.
2. Dans **SQL Editor**, exécuter `database/schema.sql` (tables, sécurité, déclencheurs).
3. Dans **SQL Editor**, exécuter `database/seed.sql` (trois logiciels fictifs et leurs failles, pour tester).
4. Relever l'**URL du projet** et la **clé publiable** (Project Settings > API Keys). Ne jamais utiliser la clé secrète / `service_role` dans l'application.

### 2. La configuration de l'application

Copier `.env.example` en `.env` à la racine du projet et renseigner les deux valeurs :

```
supabase_url=https://xxxxxxxx.supabase.co
supabase_key=sb_publishable_xxxxxxxx
```

L'URL est celle du projet, sans `/rest/v1/` à la fin.

### 3. Lancer l'application

```
flutter pub get
flutter run -d windows
```

(sous Linux : `flutter run -d linux`)

### 4. Créer des dossiers de test

Aucun vrai logiciel n'est nécessaire : de simples dossiers contenant des sous-dossiers et des fichiers suffisent. Le script `database/create_test_folders.ps1` en fabrique :

```
.\database\create_test_folders.ps1
```

Dans l'application : page **Scan** > **Mettre à jour** (télécharge les signatures) > **Parcourir** (choisir le dossier créé) > **Lancer le scan**.

Résultat attendu avec `seed.sql` :

| Dossier         | Logiciel reconnu  | Correspondance | Statut                                   |
| --------------- | ----------------- | -------------- | ---------------------------------------- |
| `Apache24`      | FakeApache 2.4.49 | 100 %          | Vulnérable (2 failles critiques)         |
| `ApacheAbime`   | FakeApache 2.4.49 | 90 %           | Vulnérable                               |
| `Nginx`         | FakeNginx 1.18    | 100 %          | Vulnérable (1 faille élevée)             |
| `ApacheNouveau` | FakeApache 2.4.51 | 100 %          | Sain (la signature la plus longue gagne) |
| `Zip`           | FakeZip 19.00     | 100 %          | Sain                                     |
| `Documents`     | aucun             |                | Inconnu                                  |

## Ajouter ou modifier des signatures

Il n'y a pas d'interface d'édition : tout se fait dans le **Table Editor** de Supabase (ou en SQL). Ordre de saisie :

1. `softwares` : le logiciel (nom, éditeur).
2. `software_versions` : sa version.
3. `signatures` : une ligne pour cette version (l'activation et la date se remplissent seules).
4. `signature_entries` : **une ligne par chemin** (`path` relatif avec des `/`, `type` = `file` ou `folder`). L'import d'un fichier CSV (colonnes `signature_id,path,type`) est possible.
5. `vulnerabilities` : la faille (identifiant CVE, gravité `low` / `medium` / `high` / `critical`, description).
6. `version_vulnerabilities` : le lien entre la version et la faille.

La base refuse les chemins qui commencent par `/` ou contiennent `\`. Des déclencheurs mettent à jour automatiquement la date de la signature dès qu'un chemin, une faille ou un lien change : il n'y a rien d'autre à faire pour que les ordinateurs récupèrent la modification à leur prochaine synchronisation.

**Pour retirer une signature, ne pas la supprimer : mettre `is_active` à `false`.** C'est ce qui permet aux ordinateurs de la retirer de leur copie locale (une ligne supprimée serait invisible pour la synchronisation).

Pour qu'une version vulnérable soit distinguable de sa version corrigée, leurs signatures doivent différer par au moins un chemin.

## Synchronisation et copie locale

- Au démarrage, puis avec le bouton **Mettre à jour**, l'application demande à Supabase les signatures modifiées depuis sa dernière synchronisation (colonne `updated_at`).
- Elle fusionne le résultat dans un fichier local `signatures.json` (signatures actives uniquement), écrit de façon atomique pour ne jamais rester à moitié écrit.
- Hors ligne, ou si Supabase ne répond pas dans les 20 secondes, la copie existante est utilisée et une bannière l'indique.
- Emplacement de la copie : dossier de données de l'application (sous Windows, `%APPDATA%\com.example\folder_scanner`).

## Architecture (MVVM)

```
lib/
├── config/service_locator.dart      injection des dépendances (get_it)
├── main.dart
├── utils/                           Result / Success / Error, exceptions
└── features/
    ├── domain/
    │   ├── entities/                Signature, SignatureEntry, Vulnerability,
    │   │                            ScanResult, ScanReport, ScanProgress
    │   └── repositories/            contrats (SignatureRepository, ScanRepository)
    ├── data/
    │   ├── repositories/            implémentations
    │   └── services/
    │       ├── supabase/            lecture des signatures en ligne (+ models)
    │       ├── local/               copie locale JSON (+ models)
    │       └── ...                  contrats DbService, LocalService, FileSystemService
    └── ui/
        ├── core/                    thème, widgets, session et navigation
        └── page/                    pages Scan et Résultats et leurs ViewModels
```

Chaque couche ne connaît que le contrat de la couche du dessous. Les repositories renvoient un `Result` : les ViewModels n'ont aucun `try/catch`.

## Sécurité

- Les tables sont protégées par la sécurité au niveau des lignes (RLS) : l'application (clé publique) a un accès en **lecture seule**.
- Seul l'administrateur, depuis le tableau de bord Supabase, peut ajouter ou modifier des signatures.

## Limites connues

- La comparaison des chemins est sensible à la casse (`Bin` et `bin` sont différents).
- Un sous-dossier protégé à l'intérieur d'un logiciel est ignoré (il fait baisser légèrement le pourcentage) ; seul un dossier candidat entièrement illisible est signalé.
- Supabase limite une requête à 1000 lignes principales : au-delà de 1000 signatures modifiées d'un coup, il faudrait lire par pages.
- Un projet Supabase gratuit est mis en pause après une période d'inactivité : le relancer depuis le tableau de bord avant une démonstration.
- Les identifiants CVE de `seed.sql` sont des exemples attachés à des logiciels fictifs.
