# Plan de migration PostgreSQL 15 → MariaDB 10.6

*Exécuté le 8 décembre 2026, après validation. Aucune base PostgreSQL locale n'existait : le catalogue a été rechargé depuis les scripts SQL (96 formations). Les comptes de démo se recréent par l'API.*

*Brouillon du 8 décembre 2026. À relire et à approuver avant toute modification du code ou de Docker. Rien de ce plan n'est exécuté tant que cette approbation n'est pas donnée.*

Cible : **MariaDB 10.6**, la base compatible MySQL fournie par o2switch (l'outil cPanel s'appelle « Bases de données MySQL »). Le moteur de recommandation, l'API publique et le site ne changent pas de contrat. Seul le stockage change.

Le cahier des charges fixe aujourd'hui « PostgreSQL 15 » (`docs/cahier-des-charges-mvp.md`). La migration n'est pas dans le périmètre validé : la ligne du cahier doit être mise à jour et acceptée par les encadrreurs **avant** l'étape 2.

## Ce qui ne change pas

| Élément | Raison |
|---|---|
| Les 4 tables `utilisateurs`, `profils_apprenants`, `formations`, `recommandations` | Même métier, mêmes liens |
| `backend/app/services/recommandation.py` | Le moteur reçoit déjà des listes Python, pas du SQL |
| Schémas Pydantic, routes `/api/v1`, pages React | L'API continue d'exposer des UUID et des listes de mots-clés |
| JWT, CORS, connexion Google, Nginx | Indépendants du moteur de base |

## Correspondance des types

| PostgreSQL 15 | MariaDB 10.6 |
|---|---|
| `UUID` + `gen_random_uuid()` | `CHAR(36)` + `DEFAULT (UUID())`. Côté Python, la valeur reste un `uuid.UUID` |
| `TEXT[]` (`mots_cles`, `mots_cles_communs`) | `JSON`, par exemple `["excel","tableur"]`. Défaut `'[]'` |
| `INSERT … ON CONFLICT (utilisateur_id) DO UPDATE` | `INSERT … ON DUPLICATE KEY UPDATE` |
| `NUMERIC(4,1)`, `NUMERIC(5,4)` | `DECIMAL` de mêmes précisions |
| `TIMESTAMP`, `VARCHAR`, `TEXT`, `INTEGER`, `CHECK`, clés étrangères, `ON DELETE CASCADE` | Conservés. MariaDB 10.6 applique les `CHECK` |

Encodage de la base et des tables : `utf8mb4`. Les descriptions et les mots-clés sont en français.

URL SQLAlchemy : `mysql+pymysql://utilisateur:mot_de_passe@hôte:3306/base?charset=utf8mb4`. Pilote `pymysql` (Python pur, installable sur o2switch sans compilation). `psycopg` est retiré.

`UUID()` renvoie 36 caractères avec tirets. Le type Python ne doit pas utiliser le `Uuid` de SQLAlchemy tel quel : sans type UUID natif, il stocke 32 caractères hexadécimaux, ce qui casserait les `UUID()` du SQL. Un petit type maison (`CHAR(36)` ↔ `uuid.UUID`) sera posé dans les modèles.

## Données déjà dans le dépôt

Il n'y a pas de dump de comptes ni de fichier d'utilisateurs à rejouer.

| Fichier | Rôle | Devenir |
|---|---|---|
| `database/01_schema.sql` | 4 tables | Réécrit en MariaDB. Source du schéma |
| `database/02_catalogue_hitt.sql` | 96 formations | Réécrit. Chaque `ARRAY[...]` devient `JSON_ARRAY(...)`. Source du catalogue |
| `database/maj/2026-11-09_domaine_treb.sql` | Mise à jour d'une base ancienne (10 formations TREB) | Réécrit dans la même syntaxe, pour rester aligné avec le catalogue. Inutile sur une base neuve |
| `backend/tests/evaluation/profils_test.json` | Profils de l'évaluation précision@5 | Inchangé. Ce n'est pas une donnée de la base |

Les comptes de démo (`afi.kossi@hitt.demo`, `kodjo.mensah@hitt.demo`) et l'administrateur ne sont pas dans un SQL : ils sont créés par l'API (`ADMIN_*` au démarrage, `python -m app.outils.comptes_demo`).

Au moment de l'exécution, une base PostgreSQL de développement peut contenir des comptes en plus du catalogue. L'étape 1 tranche.

---

## Étape 0 — Accord

Rien n'est modifié dans Docker, le schéma ou les dépendances avant un « oui » explicite sur ce document, et avant l'accord des encadrreurs sur le cahier des charges.

## Étape 1 — Voir ce que contient la base PostgreSQL locale

Fichiers : aucun.

```bash
docker compose ps
docker compose exec -T db psql -U hitt -d hitt -c \
  "SELECT 'formations' AS t, count(*) FROM formations
   UNION ALL SELECT 'utilisateurs', count(*) FROM utilisateurs
   UNION ALL SELECT 'profils_apprenants', count(*) FROM profils_apprenants
   UNION ALL SELECT 'recommandations', count(*) FROM recommandations;"
```

| Résultat | Suite |
|---|---|
| Docker arrêté, ou seulement les 96 formations (et éventuellement l'admin créé au démarrage) | Pas de conversion de dump. Le catalogue rechargé vient des SQL réécrits. L'admin et les comptes de démo sont recréés par l'API (étape 8) |
| Des comptes autres que l'admin et les deux `@hitt.demo` | Dump des données, conversion, import (étape 6). Le schéma, lui, vient quand même de nos SQL, pas d'un `CREATE TABLE` automatique |

Les sauvegardes `sauvegarde_*.sql` restent hors du dépôt (déjà ignorées par Git).

## Étape 2 — Cahier des charges et modèle

| Fichier | Modification |
|---|---|
| `docs/cahier-des-charges-mvp.md` | Ligne « Base de données » : MariaDB 10.6. Marquer l'ajout avec la date, comme les ajouts déjà faits dans ce document |
| `docs/modele-donnees.md` | Types du diagramme : `char(36)` et `json` à la place de `uuid` et des tableaux. Phrase sur `ON DUPLICATE KEY UPDATE` |
| `docs/architecture.md` | PostgreSQL 15 → MariaDB 10.6 dans le schéma et le tableau |
| `docs/uml.md`, `docs/uml/08-deploiement.puml`, `docs/uml/outils/statiques.py` | Base du diagramme de déploiement. Régénérer SVG et PNG par les scripts du dépôt, ne pas retoucher les images à la main |

## Étape 3 — Modèles, upsert, pilote

| Fichier | Modification |
|---|---|
| `backend/requirements.txt` | Retirer `psycopg[binary]`. Ajouter `pymysql` avec une version figée |
| `backend/app/models/utilisateur.py` | Identifiant `CHAR(36)`, défaut Python `uuid.uuid4`, défaut SQL `UUID()` |
| `backend/app/models/profil.py` | Idem |
| `backend/app/models/formation.py` | Idem. `mots_cles` : colonne `JSON` lue comme `list[str]` |
| `backend/app/models/recommandation.py` | Idem. `mots_cles_communs` : `JSON`, défaut `[]` |
| `backend/app/routers/profil.py` | `sqlalchemy.dialects.mysql.insert` et `on_duplicate_key_update` sur `utilisateur_id`. Le calcul des 5 recommandations reste l'appel actuel à `recommander` |
| `backend/app/database.py` | Inchangé : il lit `DATABASE_URL`. `pool_pre_ping=True` reste |

Vérification locale de cette étape, sans lancer toute la pile :

```bash
cd backend && .venv/bin/pip install -r requirements.txt
cd backend && .venv/bin/python -c "import pymysql, sqlalchemy; print('ok')"
```

## Étape 4 — Scripts SQL

| Fichier | Modification |
|---|---|
| `database/01_schema.sql` | 4 tables MariaDB, `utf8mb4`, `CHAR(36)`, `JSON`, `CHECK`, index inchangés dans leur rôle |
| `database/02_catalogue_hitt.sql` | Même contenu métier. `ARRAY['a','b']` → `JSON_ARRAY('a','b')` pour les 96 lignes |
| `database/maj/2026-11-09_domaine_treb.sql` | Même conversion pour les 10 lignes TREB et pour la contrainte de domaine |

Le dossier `database/maj/` ne doit pas être exécuté au premier démarrage du conteneur. L'image MariaDB, comme PostgreSQL, ne lance que les fichiers à la racine de `docker-entrypoint-initdb.d`, pas les sous-dossiers. Le montage reste `./database:/docker-entrypoint-initdb.d:ro`.

Contrôle après réécriture, avant Docker : les 96 formations et les 4 domaines sont encore là.

```bash
grep -c "JSON_ARRAY" database/02_catalogue_hitt.sql
```

Le nombre attendu est le nombre actuel de lignes `ARRAY` (une par formation).

## Étape 5 — Docker et configuration

| Fichier | Modification |
|---|---|
| `docker-compose.yml` | Service `db` : `mariadb:10.6`. Variables `MARIADB_DATABASE`, `MARIADB_USER`, `MARIADB_PASSWORD`, `MARIADB_ROOT_PASSWORD`. Volume nommé neuf (`mariadbdata`), pour ne pas réutiliser `pgdata`. Port `127.0.0.1:3306:3306`. Santé : `healthcheck.sh --connect --innodb_initialized`. Service `db-test` : même image, base `hitt_test`, identifiants `test`/`test`, `tmpfs` sur `/var/lib/mysql`, port `127.0.0.1:33306:3306`. `DATABASE_URL` du backend : `mysql+pymysql://…@db:3306/…?charset=utf8mb4` |
| `.env.example` | `DATABASE_URL` et `TEST_DATABASE_URL` en `mysql+pymysql`. Commentaire : MariaDB 10.6, port 3306 |
| `.claude/rules/base-de-donnees.md`, `.claude/rules/deploiement.md`, `.claude/rules/backend.md`, `CLAUDE.md`, `backend/README.md`, `.claude/agents/testeur-fastapi.md`, `.claude/agents/relecteur-catalogue.md` | PostgreSQL, `psycopg`, port 55432 et `psql` remplacés par MariaDB, `pymysql`, port 33306 et le client `mariadb` |

Commandes, **après** accord, dans une copie ou une fois le volume PostgreSQL laissé intact (ne pas lancer `docker compose down -v` sur le volume `pgdata` : il contient la base actuelle) :

```bash
docker compose up -d db
docker compose ps
docker compose exec -T db mariadb -uhitt -p"$POSTGRES_PASSWORD" hitt \
  -e "SELECT COUNT(*) AS formations FROM formations;"
```

Attendu : **96**.

Le mot de passe est celui de `.env` (`POSTGRES_PASSWORD` peut garder son nom pour ne pas multiplier les variables ; le commentaire de `.env.example` dira qu'il sert à MariaDB).

## Étape 6 — Données déjà saisies, seulement si l'étape 1 en a trouvé

Schéma déjà créé par `01_schema.sql`. On n'importe que les lignes.

1. Dump PostgreSQL, données seules, un fichier par table, dans l'ordre des clés étrangères : `utilisateurs`, `formations`, `profils_apprenants`, `recommandations`.

```bash
docker compose exec -T db pg_dump -U hitt -d hitt --data-only --column-inserts \
  -t utilisateurs -t formations -t profils_apprenants -t recommandations \
  > /tmp/hitt-pg-donnees.sql
```

Cette commande suppose le conteneur PostgreSQL encore présent. S'il a été remplacé par MariaDB, la lancer **avant** le changement d'image, vers un fichier hors du dépôt.

2. Convertir hors du dépôt :
   - tableaux `{a,b}` ou `ARRAY[...]` → JSON `["a","b"]` ;
   - UUID déjà au format 36 caractères : les garder tels quels ;
   - retirer les commandes `SET` et `SELECT pg_catalog` propres à PostgreSQL.
3. Vider les tables MariaDB chargées par `02_catalogue_hitt.sql` si le dump contient déjà ces formations, pour ne pas les doubler. Puis importer :

```bash
docker compose exec -T db mariadb -uhitt -p"$POSTGRES_PASSWORD" hitt \
  < /tmp/hitt-maria-donnees.sql
```

4. Contrôles : les comptes du dump sont là, `SELECT COUNT(*) FROM formations` vaut 96, un profil redonne ses recommandations via l'API.

Si l'étape 1 n'a montré que le catalogue du script, cette étape est sautée.

## Étape 7 — Tests

| Fichier | Modification |
|---|---|
| `backend/tests/conftest.py` | `DATABASE_URL` et `TEST_DATABASE_URL` en `mysql+pymysql`, hôte `127.0.0.1`, port `33306`, base `hitt_test`. La base doit toujours finir par `_test` |
| `backend/tests/evaluation/precision_at_5.py` | Le lecteur du catalogue reconnaît `JSON_ARRAY(...)` |
| `backend/essai_moteur.py` | Non versionné (fichier local temporaire). Ne pas le committer. S'il est relancé à la main, son URL doit viser MariaDB |

```bash
docker compose --profile test up -d db-test
cd backend && .venv/bin/python -m black --check . && .venv/bin/python -m ruff check . && .venv/bin/python -m pytest -q
cd backend && .venv/bin/python -m pytest tests/test_application.py::test_cors_limite_aux_origines_configurees -q
cd backend && .venv/bin/python -m tests.evaluation.precision_at_5
```

En cas d'échec : lire le message, chercher l'erreur exacte (syntaxe MariaDB, JSON renvoyé en chaîne, `CHECK`, upsert), corriger le plus petit endroit possible, relancer le même test. Les pistes déjà prévues :

| Erreur probable | Correction |
|---|---|
| JSON relu comme chaîne, plus comme liste | Le type SQLAlchemy doit désérialiser le JSON. Le moteur ne doit pas recevoir une chaîne |
| `UUID()` refusé comme défaut | Parenthèses : `DEFAULT (UUID())`, forme acceptée par MariaDB 10.6 et MySQL 8 |
| Mot de passe ou accents cassés | `charset=utf8mb4` dans l'URL et dans le `CREATE DATABASE` |
| `ON DUPLICATE KEY UPDATE` qui n'écrase pas le profil | Clé unique sur `profils_apprenants.utilisateur_id`, déjà dans le schéma |
| Test qui suppose le port 55432 | `conftest.py` et `docker-compose.yml` seulement |

Puis le frontend :

```bash
cd frontend && npm run lint && npm run build
```

Aucun changement n'est attendu dans `frontend/`. Un échec ici serait une régression à corriger, pas une adaptation à MariaDB.

## Étape 8 — Lancer la pile et vérifier à l'écran

```bash
docker compose up -d db
# .env chargé, comme aujourd'hui
cd backend && .venv/bin/uvicorn app.main:app --reload --port 8000
cd frontend && npm run dev
```

Contrôles HTTP :

```bash
curl -sS http://127.0.0.1:8000/api/v1/formations | .venv/bin/python -c "import json,sys; d=json.load(sys.stdin); print(len(d))"
```

Attendu : **96**.

Comptes de démo, une fois l'API debout :

```bash
cd backend && DEMO_MOT_DE_PASSE='(valeur de .env, différente de .env.example)' \
  .venv/bin/python -m app.outils.comptes_demo http://127.0.0.1:8000/api/v1
```

Pages à ouvrir dans le navigateur, desktop puis une largeur mobile, et à capturer :

| Page | Adresse | À constater |
|---|---|---|
| Accueil | `http://localhost:5173/` | La page s'affiche |
| Catalogue | `/formations` | 96 formations, filtre d'un domaine |
| Fiche | `/formations/<id>` | La fiche s'ouvre, rechargement F5 inclus |
| Essai sans compte | `/essai` | 3 propositions |
| Inscription et connexion | `/inscription`, `/connexion` | Un compte de test entre |
| Questionnaire | `/questionnaire` | Envoi, puis recommandations en moins de 3 s |
| Recommandations | `/recommandations` | 5 lignes, un avis « pertinent » survit au rechargement |
| Administration | `/admin` | Connexion avec `ADMIN_EMAIL` |

Toute page cassée est corrigée puis revérifiée avant de déclarer l'étape finie.

## Étape 9 — Documentation de déploiement

| Fichier | Modification |
|---|---|
| `docs/deploiement.md` | Image MariaDB, port 3306, commandes `mariadb` à la place de `psql`, sauvegarde `mariadb-dump` |
| `docs/deploiement-o2switch.md` | Étape base : **Bases de données MySQL** et phpMyAdmin. `DATABASE_URL` en `mysql+pymysql`, hôte `127.0.0.1`, port `3306`. Retirer le blocage PostgreSQL 9.6 |
| `docs/integration-plateforme.md` | La phrase sur PostgreSQL 9.6 n'a plus lieu d'être |
| `README.md` | La ligne « Déploiement o2switch » décrit une base MariaDB |

Sur o2switch, après cette migration : créer la base dans cPanel (nom préfixé `cpuser_…`), importer `01_schema.sql` puis `02_catalogue_hitt.sql`, mettre l'URL dans les variables de l'application Python. Le pare-feu qui bloque le port 5432 sortant ne concerne pas cette base : elle est sur le serveur, en local.

## Ordre d'exécution, une fois le plan accepté

1. Étape 1 (inventaire), et dump de l'étape 6 **avant** de changer l'image Docker si des comptes réels existent.
2. Étapes 2, 3, 4, 5 (fichiers).
3. `docker compose up -d db` avec un volume neuf. Ne pas supprimer `pgdata` tant que l'import n'est pas contrôlé.
4. Étape 6 seulement si l'inventaire l'exige.
5. Étape 7, corrections comprises.
6. Étape 8, captures comprises.
7. Étape 9.

## Critères d'acceptation

- `SELECT COUNT(*) FROM formations` = 96, quatre domaines dont TREB.
- `pytest -q` vert, précision@5 relancée et le chiffre obtenu noté dans `docs/evaluation.md` seulement s'il a vraiment été recalculé.
- `npm run lint` et `npm run build` verts.
- Parcours du tableau de l'étape 8 réussi, captures faites.
- Aucun mot de passe ni URL réelle dans Git.
- `pgdata` conservé jusqu'à la vérification, puis suppression seulement sur demande explicite (`docker volume rm`), jamais en même temps que le premier démarrage MariaDB.
