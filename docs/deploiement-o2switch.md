# Déployer HIT-T Reco sur o2switch — guide pour débutant

*Rédigé le 8 décembre 2026, d'après le code du dépôt et la [FAQ o2switch](https://faq.o2switch.fr/cpanel/logiciels/hebergement-python-multi-version/).*

Ce guide suppose que vous n'avez jamais déployé de site. Chaque étape dit **où cliquer**, **quoi coller** et **ce que vous devez voir** si ça a marché.

Le projet a été conçu pour un VPS avec Docker ([deploiement.md](deploiement.md)). o2switch est un hébergement mutualisé : pas de Docker, pas de Nginx à configurer, pas de compte administrateur Linux. On n'utilise donc pas `docker-compose.yml`, `deploy/nginx.conf` ni `lancer.sh`. Chaque brique du projet est remplacée par un outil de cPanel.

---

## Les mots utiles

| Mot | Ça veut dire |
|---|---|
| **cPanel** | Le tableau de bord de l'hébergement. Une barre de recherche en haut : tapez le nom d'un outil pour le trouver. |
| **DNS** | L'annuaire d'Internet. Il dit « ce nom de site = ce serveur ». Après un changement, comptez de quelques minutes à 24 heures. |
| **HTTPS** | L'adresse commence par `https://` et le navigateur montre un cadenas. Obligatoire ici (connexion Google, navigateurs). |
| **API** | Le programme Python qui répond au site : formations, comptes, recommandations. |
| **Build** | Transformer le code React en fichiers HTML, CSS et JS prêts à être envoyés. Ça se fait **sur votre ordinateur**, pas sur o2switch. |
| **Variable d'environnement** | Un réglage (mot de passe, secret) lu par le programme au démarrage. Il reste dans cPanel, jamais dans GitHub. |

Dans tout le guide, remplacez les exemples par vos vraies valeurs :

| Exemple | Vous mettez |
|---|---|
| `exemple.com` | votre domaine, par ex. `hittechnologie.com` |
| `orientation.exemple.com` | l'adresse du **site** |
| `api-orientation.exemple.com` | l'adresse de l'**API** |
| `cpuser` | votre identifiant cPanel (en haut à droite une fois connecté) |

Prévoyez **2 à 4 heures** une fois la version de PostgreSQL confirmée, plus l'attente du DNS.

---

## Sommaire

0. [Vérifier PostgreSQL avant toute chose](#0-vérifier-postgresql-avant-toute-chose)
1. [Comprendre les trois morceaux](#1-comprendre-les-trois-morceaux)
2. [Préparer votre ordinateur](#2-préparer-votre-ordinateur)
3. [Créer les deux adresses](#3-créer-les-deux-adresses)
4. [Activer le cadenas HTTPS](#4-activer-le-cadenas-https)
5. [Créer la base et y mettre les 96 formations](#5-créer-la-base-et-y-mettre-les-96-formations)
6. [Mettre le code sur le serveur](#6-mettre-le-code-sur-le-serveur)
7. [Lancer l'API Python](#7-lancer-lapi-python)
8. [Construire le site et l'envoyer](#8-construire-le-site-et-lenvoyer)
9. [Connexion Google (facultatif)](#9-connexion-google-facultatif)
10. [Comptes de démonstration](#10-comptes-de-démonstration)
11. [Vérifier que tout marche](#11-vérifier-que-tout-marche)
12. [Mettre à jour plus tard](#12-mettre-à-jour-plus-tard)
13. [Sauvegardes](#13-sauvegardes)
14. [Être trouvé sur Google (après le déploiement)](#14-être-trouvé-sur-google-après-le-déploiement)
15. [Quand quelque chose échoue](#15-quand-quelque-chose-échoue)

---

## 0. Vérifier PostgreSQL avant toute chose

Faites **uniquement** cette étape aujourd'hui si vous n'êtes pas sûr de la version. Le reste du guide ne sert à rien si la base est trop ancienne.

Le code a besoin de **PostgreSQL 13 ou plus** :

- `database/01_schema.sql` utilise `gen_random_uuid()` pour créer les identifiants. Cette fonction est fournie directement par PostgreSQL à partir de la version 13. Les modèles Python (`server_default=gen_random_uuid()`) font la même chose.
- `backend/requirements.txt` installe `psycopg` version 3. Ce pilote parle à PostgreSQL **à partir de la version 10**.

La FAQ o2switch dit autre chose : la base proposée est en **version 9.6**, cPanel ne permet pas de la mettre à jour, et o2switch envisage d'arrêter PostgreSQL ([page officielle](https://faq.o2switch.fr/cpanel/bases-de-donnees/postgresql/)). La version peut varier d'un serveur à l'autre : **vérifiez la vôtre**, ne vous fiez pas seulement à la FAQ.

### 0.1 Ouvrir cPanel

1. Ouvrez l'e-mail de bienvenue d'o2switch. Il contient l'adresse de cPanel, l'identifiant et le mot de passe.
2. Connectez-vous.
3. Dans la barre de recherche, tapez `PostgreSQL`.

### 0.2 Lire la version

1. Ouvrez **Bases de données PostgreSQL**. Si l'outil est absent, passez au message pour le support ci-dessous : sans cet outil, ce guide s'arrête.
2. Créez une base de test si vous n'en avez aucune (un nom court, par exemple `test`). Vous pourrez la supprimer après.
3. Ouvrez **phpPgAdmin** (la recherche cPanel). À gauche : votre base → schéma `public` → onglet **SQL**.
4. Collez ceci, puis **Exécuter** :

   ```sql
   SELECT version();
   ```

5. Lisez le nombre au début du texte, par exemple `PostgreSQL 9.6.something` ou `PostgreSQL 15.something`.

### 0.3 Décider

| Ce que vous lisez | Quoi faire |
|---|---|
| **13, 14, 15 ou 16** | Continuez à l'étape 1. Gardez cette base si vous voulez, ou recréez-en une propre à l'étape 5. |
| **9.x, 10, 11 ou 12** | Arrêtez ce guide. 10 à 12 suffiraient au pilote Python, pas à `gen_random_uuid()` tel que le projet l'utilise. Envoyez le message ci-dessous au support. |
| L'outil PostgreSQL n'existe pas | Même message. |

Message à coller dans un ticket (espace client o2switch) :

> Bonjour, je dois héberger une application Python (FastAPI) avec PostgreSQL. Le schéma SQL utilise `gen_random_uuid()` (PostgreSQL 13 minimum) et le pilote Python est psycopg 3 (PostgreSQL 10 minimum). `SELECT version();` sur mon compte renvoie : [collez le résultat]. Pouvez-vous fournir PostgreSQL 13 ou plus récent sur cet hébergement ? Merci.

S'ils répondent que seule la 9.6 est possible, **o2switch ne peut pas héberger cette application telle qu'elle est**. Le déploiement qui correspond au projet est le VPS décrit dans [deploiement.md](deploiement.md) : Docker y installe PostgreSQL 15. Inutile de copier le code, de créer les sous-domaines ou de construire le site avant cette réponse.

---

## 1. Comprendre les trois morceaux

L'application a trois morceaux. Chacun va à un endroit différent.

| Morceau | Dans le projet | Chez o2switch |
|---|---|---|
| **Le site** | dossier `frontend/` | fichiers du dossier `orientation.exemple.com` |
| **L'API** | dossier `backend/` | application Python, dossier `hitt/backend`, adresse `api-orientation.exemple.com` |
| **La base** | `database/01_schema.sql` puis `database/02_catalogue_hitt.sql` | base PostgreSQL cPanel |

```mermaid
flowchart LR
    V[Navigateur] -->|https://orientation.exemple.com| F[Fichiers du site]
    V -->|https://api-orientation.exemple.com/api/v1/...| A[API Python<br/>Setup Python App]
    A --> B[(PostgreSQL)]
```

Le site et l'API sont deux adresses. Le navigateur appelle l'API depuis le site : c'est autorisé par la variable `CORS_ORIGINS` (étape 7).

Le code Python reste dans `/home/cpuser/hitt`, **en dehors** du dossier visible du site. o2switch le recommande : si l'application Python est arrêtée, les fichiers du dossier du domaine redeviennent téléchargeables. Un visiteur ne doit pas pouvoir télécharger le code.

L'API ne lit **pas** un fichier `.env` sur le serveur. Dans le code (`backend/app/config.py`), elle lit seulement les variables d'environnement. Sur o2switch, ces variables se saisissent dans Setup Python App. En local, c'est le fichier `.env` qui les fournit au terminal : ce fichier ne sert pas ici.

---

## 2. Préparer votre ordinateur

Sur la machine où vous travaillez (pas sur o2switch) :

| Outil | Version | À quoi ça sert |
|---|---|---|
| Git | une version récente | Récupérer le projet |
| Node.js | **20** (18 au minimum : Vite 5) | Construire le site. [nodejs.org](https://nodejs.org), bouton LTS |
| Un navigateur | le vôtre | Tester |
| Un gestionnaire de mots de passe | Bitwarden, le trousseau du téléphone, etc. | Ranger les secrets |

Vérifiez dans un terminal :

```bash
git --version
node --version
```

`node --version` doit afficher `v18` ou `v20` (ou plus).

Récupérez le projet si ce n'est pas déjà fait :

```bash
git clone https://github.com/martial-300/plateforme-formations-hitt.git
cd plateforme-formations-hitt
```

---

## 3. Créer les deux adresses

### 3.1 Où est géré le domaine

| Situation | Action |
|---|---|
| Le domaine est **chez o2switch** | Passez à 3.2 |
| Le domaine est **ailleurs** (le site HIT-T est peut-être déjà en ligne) | Ne transférez pas tout le domaine : le site actuel cesserait de s'afficher. Demandez à la personne qui gère `hittechnologie.com` deux enregistrements **A** : `orientation` et `api-orientation`, tous les deux vers l'**Adresse IP partagée** affichée à droite dans cPanel. Détail des liens à poser sur le site existant : [integration-plateforme.md](integration-plateforme.md). |

Contrôle : sur [dnschecker.org](https://dnschecker.org), tapez `orientation.exemple.com`. L'IP affichée doit être celle d'o2switch.

### 3.2 Créer les domaines dans cPanel

1. Recherchez **Domaines**.
2. **Créer un nouveau domaine**.
3. Domaine : `orientation.exemple.com`.
4. Décochez « partager la racine du document avec le domaine principal » si la case est là.
5. Notez le dossier proposé (souvent `orientation.exemple.com`). Validez.
6. Recommencez pour `api-orientation.exemple.com`. Notez son dossier aussi.

Ces deux dossiers sont les « racines de document ». Le code Python n'ira dans **aucun** des deux.

---

## 4. Activer le cadenas HTTPS

Attendez que le DNS des deux noms réponde (étape 3.1).

1. Recherchez **Let's Encrypt** (outil « Let's Encrypt™ SSL »). À défaut : **État SSL/TLS**.
2. Demandez un certificat pour `orientation.exemple.com` et pour `api-orientation.exemple.com`.
3. Ouvrez `https://orientation.exemple.com`. Le cadenas doit être là. La page peut être vide ou montrer la page par défaut d'o2switch : c'est normal.

Le certificat se renouvelle seul. cPanel envoie un e-mail si un renouvellement échoue.

---

## 5. Créer la base et y mettre les 96 formations

### 5.1 Base, utilisateur, droits

1. **Bases de données PostgreSQL**.
2. Créez une base nommée `hitt`. cPanel ajoute votre identifiant devant : le vrai nom est `cpuser_hitt`. **Écrivez-le.**
3. Créez un utilisateur `hitt`. Il devient aussi `cpuser_hitt`.
4. Mot de passe : le générateur de cPanel, **lettres et chiffres seulement**, au moins 24 caractères. Un caractère `@`, `:`, `/`, `#` ou `?` casserait l'adresse de connexion de l'étape 7. Rangez ce mot de passe dans le gestionnaire.
5. **Ajouter l'utilisateur à la base** : utilisateur `cpuser_hitt`, base `cpuser_hitt`, **tous les privilèges**. Validez.

### 5.2 Envoyer le schéma, puis le catalogue

Sur votre ordinateur, ouvrez avec un éditeur de texte :

1. `database/01_schema.sql` — les 4 tables
2. `database/02_catalogue_hitt.sql` — les 96 formations

Dans **phpPgAdmin** :

1. Base `cpuser_hitt` → schéma `public` → onglet **SQL**.
2. Collez **tout** `01_schema.sql`. Exécutez. Le message doit être un succès, sans bandeau rouge.
3. Collez **tout** `02_catalogue_hitt.sql`, jusqu'au dernier `;`. Exécutez.
4. Vérifiez :

   ```sql
   SELECT count(*) FROM formations;
   ```

   Résultat attendu : **96**.

`01_schema.sql` peut être relancé (les tables ont `IF NOT EXISTS`). `02_catalogue_hitt.sql` **une seule fois** : le relancer insère une deuxième fois les formations.

Une base neuve chargée avec ces deux fichiers contient déjà les formations TREB. Le script `database/maj/2026-11-09_domaine_treb.sql` sert à une base **ancienne** créée avant ce domaine. Inutile sur cette première installation.

L'hôte de la base, pour l'étape 7, est `127.0.0.1` (la FAQ o2switch déconseille `localhost` : il peut partir vers IPv6 et la connexion est alors refusée). Le port est `5432`.

---

## 6. Mettre le code sur le serveur

1. Recherchez **Terminal**. Une fenêtre noire s'ouvre, vous êtes dans `/home/cpuser`.
2. Collez, puis Entrée :

   ```bash
   git clone https://github.com/martial-300/plateforme-formations-hitt.git hitt
   ls hitt/backend
   ```

3. Vous devez voir `app`, `requirements.txt`, et d'autres fichiers.

Si `git` est refusé, utilisez **Git™ Version Control** : *Create*, URL `https://github.com/martial-300/plateforme-formations-hitt.git`, chemin `hitt`.

---

## 7. Lancer l'API Python

o2switch lance Python avec **Passenger**, qui parle le protocole WSGI. FastAPI parle ASGI. Le paquet `a2wsgi` fait le lien. Passenger ne lance pas non plus le démarrage prévu dans `backend/app/main.py` (la fonction `lifespan`, qui crée les tables manquantes et le compte administrateur). Le fichier `passenger_wsgi.py` refait ces deux actions.

La FAQ o2switch décrit l'outil : [Déployer une application Python](https://faq.o2switch.fr/cpanel/logiciels/hebergement-python-multi-version/). Les boutons y sont en anglais.

### 7.1 Créer l'application

Recherchez **Setup Python App** → **Create Application**.

| Champ | Valeur |
|---|---|
| Python version | **3.11** (3.12 convient aussi ; le projet est testé en 3.11) |
| Application root | `hitt/backend` |
| Application URL | le domaine `api-orientation.exemple.com`, chemin vide |
| Application startup file | `passenger_wsgi.py` |
| Application Entry point | `application` |
| Passenger log file | `/home/cpuser/hitt/passenger.log` |

**Create**. En haut de la page suivante, cPanel montre une commande qui commence par `source` et contient `virtualenv`. **Copiez-la entière.** Elle sert à entrer dans le Python de cette application. Elle ressemble à :

```bash
source /home/cpuser/virtualenv/hitt/backend/3.11/bin/activate && cd /home/cpuser/hitt/backend
```

Le chemin exact est celui affiché par **votre** cPanel. Utilisez le vôtre, pas cet exemple.

cPanel crée aussi un `.htaccess` dans le dossier de `api-orientation.exemple.com`. Laissez-le : c'est lui qui envoie les visites vers Python. N'y déposez pas le site React.

### 7.2 Fabriquer le secret de connexion

Dans le **Terminal** :

```bash
python3 -c "import secrets; print(secrets.token_hex(32))"
```

La longue ligne affichée est `JWT_SECRET`. Mettez-la dans le gestionnaire de mots de passe. Elle doit faire au moins 32 caractères et être différente de `generer-avec-openssl-rand-hex-32` (la valeur de `.env.example`) : sinon l'API refuse de démarrer.

Choisissez aussi le mot de passe administrateur : 8 caractères minimum, 72 octets maximum, différent de `changer-moi`.

### 7.3 Variables d'environnement

Sur la page de l'application, **Environment variables** → **Add variable** pour chaque ligne, puis **Save**.

| Nom | Valeur |
|---|---|
| `DATABASE_URL` | `postgresql+psycopg://cpuser_hitt:MOT_DE_PASSE@127.0.0.1:5432/cpuser_hitt` |
| `JWT_SECRET` | la ligne de l'étape 7.2 |
| `JWT_EXPIRE_MINUTES` | `120` |
| `CORS_ORIGINS` | `https://orientation.exemple.com` |
| `ADMIN_EMAIL` | l'adresse du futur administrateur |
| `ADMIN_PASSWORD` | le mot de passe choisi en 7.2 |
| `ADMIN_NOM` | `Admin` |
| `ADMIN_PRENOM` | `HIT-T` |
| `GOOGLE_CLIENT_ID` | vide pour l'instant, ou l'identifiant de l'étape 9 |

`CORS_ORIGINS` est l'adresse du **site**, en `https`, sans `/` à la fin. Le code autorise cette origine, les méthodes GET, POST, PUT et DELETE, et les en-têtes `Authorization` et `Content-Type` seulement.

`DATABASE_URL` commence par `postgresql+psycopg://` (le `+psycopg` est obligatoire : c'est le pilote du projet). Remplacez `MOT_DE_PASSE`, `cpuser` et le nom de la base par les valeurs notées à l'étape 5.

Les variables `POSTGRES_*`, `DOMAINE`, `CERTBOT_EMAIL`, `HTTP_PORT`, `VITE_*` du fichier `.env.example` servent à Docker ou au build du site. On ne les met pas ici. `VITE_API_URL` se règle à l'étape 8, sur votre ordinateur.

### 7.4 Remplacer `passenger_wsgi.py`

1. **Gestionnaire de fichiers** → dossier `hitt/backend`.
2. Ouvrez `passenger_wsgi.py` (cPanel en a créé un d'exemple). **Modifier**.
3. Effacez tout et collez :

```python
"""Point d'entrée Passenger (o2switch) : adapte l'API FastAPI (ASGI) au serveur WSGI."""

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))

from a2wsgi import ASGIMiddleware  # noqa: E402

from app.config import parametres  # noqa: E402
from app.database import Base, SessionLocal, engine  # noqa: E402
from app.main import app  # noqa: E402
from app.services.comptes import creer_admin_si_absent  # noqa: E402

# Passenger ne lance pas le lifespan de FastAPI : mêmes étapes qu'au démarrage normal.
Base.metadata.create_all(engine)
with SessionLocal() as db:
    creer_admin_si_absent(db, parametres)

application = ASGIMiddleware(app)
```

4. Enregistrez.

Ce fichier n'est pas dans le dépôt Git. `git pull` ne l'écrase donc pas, tant que vous ne le commitez pas. Il ne contient aucun mot de passe : les secrets restent dans les variables de l'étape 7.3.

Le nom `application` à la dernière ligne doit être exactement l'**Application Entry point** de l'étape 7.1.

### 7.5 Installer les bibliothèques

Dans le **Terminal**, collez d'abord la commande `source` copiée en 7.1, Entrée, puis :

```bash
pip install --upgrade pip
pip install -r requirements.txt
pip install "a2wsgi==1.10.10"
```

Comptez plusieurs minutes : `scikit-learn` est gros. `requirements.txt` contient déjà FastAPI, SQLAlchemy, `psycopg[binary]` (une version précompilée, rien à compiler), le moteur de recommandation et les paquets de connexion. `a2wsgi` n'y est pas encore : d'où la troisième ligne. La version 1.10.10 est celle prévue pour ce fichier de démarrage.

Si le terminal affiche `Killed` ou une erreur de mémoire, ouvrez **Utilisation des ressources** dans cPanel et écrivez au support : l'import de scikit-learn demande de la RAM au premier lancement.

La commande `pip` doit être celle de l'environnement (le début de ligne affiche `(hitt` ou le nom du virtualenv). Une installation faite sans la commande `source` met les paquets au mauvais endroit : l'API ne les verra pas.

### 7.6 Démarrer et tester

1. Setup Python App → votre application → **Restart**.
2. Dans le navigateur : `https://api-orientation.exemple.com/api/v1/formations`

Attendu : une longue page de texte entre accolades (du JSON), avec les formations. La première ouverture peut prendre **5 à 20 secondes** : Python et scikit-learn démarrent. Les visites suivantes sont plus rapides.

Ouvrez aussi `https://api-orientation.exemple.com/docs` : la documentation interactive de l'API.

Si la page est une erreur, ouvrez `/home/cpuser/hitt/passenger.log` dans le Gestionnaire de fichiers et allez à la section 15.

Le compte `ADMIN_EMAIL` est créé à ce redémarrage, avec le mot de passe `ADMIN_PASSWORD`.

---

## 8. Construire le site et l'envoyer

Le site est une application React (`BrowserRouter`). Toutes les adresses (`/formations`, `/questionnaire`…) doivent renvoyer `index.html`, sinon un rechargement affiche une erreur 404. Le fichier `.htaccess` ci-dessous fait ce travail. Apache / LiteSpeed d'o2switch le lit tout seul.

L'adresse de l'API est **écrite dans les fichiers au moment du build** (`VITE_API_URL` dans `frontend/src/api/client.ts`). La changer ensuite demande un nouveau build et un nouvel envoi.

### 8.1 Construire

Sur **votre ordinateur**, à la racine du projet :

```bash
cd frontend
npm ci
VITE_API_URL=https://api-orientation.exemple.com/api/v1 \
VITE_GOOGLE_CLIENT_ID= \
npm run build
```

Laissez `VITE_GOOGLE_CLIENT_ID` vide si vous sautez l'étape 9. Sinon, mettez le même identifiant que `GOOGLE_CLIENT_ID`.

Sous Windows PowerShell :

```powershell
cd frontend
npm ci
$env:VITE_API_URL="https://api-orientation.exemple.com/api/v1"
$env:VITE_GOOGLE_CLIENT_ID=""
npm run build
```

`npm run build` lance TypeScript puis Vite. À la fin, le dossier `frontend/dist/` contient `index.html`, `assets/`, `illustrations/`.

### 8.2 Ajouter `.htaccess`

Dans `frontend/dist/`, créez un fichier nommé exactement `.htaccess` :

```apache
RewriteEngine On

RewriteCond %{HTTPS} off
RewriteRule ^ https://%{HTTP_HOST}%{REQUEST_URI} [L,R=301]

RewriteCond %{REQUEST_FILENAME} -f [OR]
RewriteCond %{REQUEST_FILENAME} -d
RewriteRule ^ - [L]
RewriteRule ^ index.html [L]

<IfModule mod_headers.c>
  <FilesMatch "\.(js|css|webp|svg|woff2?)$">
    Header set Cache-Control "public, max-age=31536000, immutable"
  </FilesMatch>
  <Files "index.html">
    Header set Cache-Control "no-cache"
  </Files>
</IfModule>
```

### 8.3 Envoyer

1. Compressez **le contenu** de `dist` (les fichiers, pas le dossier `dist` lui-même) en `site.zip`. Le fichier `.htaccess` est caché : vérifiez qu'il est dans le zip.
2. Gestionnaire de fichiers → dossier de `orientation.exemple.com` (étape 3.2).
3. Supprimez la page par défaut (`index.html` d'o2switch) si elle est là. Laissez `cgi-bin` s'il est présent.
4. **Charger** `site.zip` → clic droit → **Extract** → supprimez le zip.
5. En haut à droite, **Paramètres** → cochez **Afficher les fichiers cachés**. `.htaccess` doit apparaître à côté de `index.html`.

Ouvrez `https://orientation.exemple.com`. L'accueil s'affiche, et le catalogue liste les formations. Si le catalogue est vide, la console du navigateur (touche F12, onglet Console) montre en général une erreur CORS ou une adresse `localhost` : section 15.

---

## 9. Connexion Google (facultatif)

Sans cette étape, l'inscription par e-mail fonctionne.

1. [console.cloud.google.com](https://console.cloud.google.com) → *API et services* → *Identifiants* → votre client OAuth de type **Application Web**.
2. **Origines JavaScript autorisées** : ajoutez `https://orientation.exemple.com` (sans `/` à la fin). Enregistrez.
3. Le même identifiant (`xxxx.apps.googleusercontent.com`) va à deux endroits :
   - variable `GOOGLE_CLIENT_ID` (étape 7.3), puis **Restart** ;
   - `VITE_GOOGLE_CLIENT_ID` au build (étape 8.1), puis nouvel envoi des fichiers.

La prise en compte côté Google peut prendre quelques minutes.

---

## 10. Comptes de démonstration

Utile pour la soutenance. Le script `backend/app/outils/comptes_demo.py` appelle l'API comme un vrai visiteur (inscription, connexion, questionnaire). Il n'a besoin d'aucune bibliothèque : le Python de votre ordinateur suffit. Il crée :

| E-mail | Profil |
|---|---|
| `afi.kossi@hitt.demo` | développement web, formation à la carte |
| `kodjo.mensah@hitt.demo` | secrétariat, parcours modulaire |

Sur votre ordinateur, depuis le dossier `backend` :

```bash
cd backend
DEMO_MOT_DE_PASSE='UnMotDePasseDemo1' \
  python3 -m app.outils.comptes_demo \
  https://api-orientation.exemple.com/api/v1
```

Le mot de passe fait 8 caractères au minimum, 72 octets au maximum, et il est différent de `changer-moi-aussi`. Choisissez-en un et notez-le : c'est le mot de passe des deux comptes. Le script affiche une ligne par compte, avec le nombre de recommandations.

L'administrateur n'est pas créé par ce script. C'est le compte `ADMIN_EMAIL` de l'étape 7.3.

---

## 11. Vérifier que tout marche

Parcourez ceci sur ordinateur, puis sur téléphone.

| # | Action | Vous devez voir |
|---|---|---|
| 1 | `https://orientation.exemple.com` | Accueil, cadenas |
| 2 | Catalogue | 96 formations, filtres par domaine |
| 3 | Ouvrir une formation, puis F5 | La fiche reste affichée |
| 4 | « Essayer sans compte » | 3 formations proposées |
| 5 | Créer un compte de test | Vous êtes connecté |
| 6 | Questionnaire | « Mes recommandations » en moins de 3 secondes |
| 7 | Avis « Elle me correspond » | L'avis est encore là après F5 |
| 8 | Déconnexion, puis `ADMIN_EMAIL` | Page Administration |
| 9 | Une adresse inventée, par ex. `/abc` | « Cette page n'existe pas » |
| 10 | La même adresse en `http://` | Bascule vers `https://` |
| 11 | Comptes de l'étape 10 | Leurs recommandations s'affichent |

---

## 12. Mettre à jour plus tard

Quand une nouvelle version est sur GitHub.

**API**, dans le Terminal cPanel :

```bash
cd ~/hitt
git pull
```

Puis la commande `source` de l'étape 7.1, puis :

```bash
pip install -r requirements.txt
```

Ensuite **Restart** dans Setup Python App. `passenger_wsgi.py` reste en place : il n'est pas dans Git.

**Site** : refaire l'étape 8 (build, zip, envoi) en remplaçant les anciens fichiers, `.htaccess` compris.

**Base** : `01_schema.sql` et `02_catalogue_hitt.sql` ne se rejouent pas sur une base déjà remplie. Une formation se modifie depuis la page Administration. Un changement de schéma livré plus tard dans `database/maj/` s'exécute **une fois** dans l'onglet SQL de phpPgAdmin (coller le fichier, Exécuter).

---

## 13. Sauvegardes

- Outil **JetBackup** dans cPanel : vérifiez qu'il inclut les bases PostgreSQL, et faites un essai de restauration sur une copie avant d'en avoir besoin.
- Avant une grosse mise à jour : phpPgAdmin → la base → **Exporter** (SQL). Gardez le fichier **hors** du dépôt Git. Il contient des comptes et des empreintes de mots de passe.

| À faire | À éviter |
|---|---|
| Secrets dans un gestionnaire de mots de passe | Les coller dans le code, un commit, une issue, un e-mail ou une capture |
| Code dans `/home/cpuser/hitt` | Déposer `backend/` dans le dossier du site |
| `CORS_ORIGINS` = l'adresse exacte du site | La valeur `*` |
| Double authentification sur cPanel et sur l'espace client | Partager l'accès cPanel dans une messagerie |
| Changer `JWT_SECRET` si vous pensez qu'il a fuité (tout le monde sera déconnecté), puis Restart | Réutiliser le mot de passe de la base pour autre chose |

---

## 14. Être trouvé sur Google (après le déploiement)

À faire une fois le site en ligne. Comptez plusieurs semaines avant de voir un effet.

Le HTTPS (étapes 4 et 8), les titres de pages déjà présents dans le code, et un essai sur téléphone couvrent l'essentiel technique. Pour aller plus loin, dans le dépôt puis en refaisant le build :

Dans `frontend/index.html`, juste après `<title>`, une description :

```html
<meta name="description" content="Trouvez la formation HIT-T Institute adaptée à votre projet : catalogue de 96 formations en secrétariat, gestion, IA, data, informatique, électricité et bâtiment à Lomé, et recommandations personnalisées gratuites." />
<link rel="canonical" href="https://orientation.exemple.com/" />
```

Deux fichiers dans `frontend/public/` (Vite les copie dans `dist/` au build) :

`robots.txt`

```text
User-agent: *
Disallow: /admin
Disallow: /questionnaire
Disallow: /recommandations
Disallow: /connexion
Disallow: /inscription

Sitemap: https://orientation.exemple.com/sitemap.xml
```

`sitemap.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url><loc>https://orientation.exemple.com/</loc></url>
  <url><loc>https://orientation.exemple.com/formations</loc></url>
  <url><loc>https://orientation.exemple.com/essai</loc></url>
</urlset>
```

Ensuite [Google Search Console](https://search.google.com/search-console) : propriété de type préfixe d'URL `https://orientation.exemple.com`, vérification par balise HTML ou par enregistrement DNS, envoi de `sitemap.xml`, demande d'indexation pour `/` et `/formations`.

Le levier le plus utile : un lien depuis `hittechnologie.com` (menu « Trouver ma formation »). Le catalogue est affiché par JavaScript : Google le lit, plus lentement qu'une page HTML classique. Un pré-rendu des fiches serait une évolution hors MVP.

---

## 15. Quand quelque chose échoue

Où lire l'erreur :

- API : `/home/cpuser/hitt/passenger.log`
- Site : F12 → Console, et l'onglet Réseau

| Ce que vous voyez | Cause habituelle | Quoi faire |
|---|---|---|
| `function gen_random_uuid() does not exist` | PostgreSQL plus vieux que 13 | Étape 0. Ce guide s'arrête là |
| `Variable d'environnement manquante : DATABASE_URL` | Variables non enregistrées | Étape 7.3, Save, Restart |
| `JWT_SECRET trop faible` | Secret trop court, ou recopié de `.env.example` | Refaire 7.2 |
| `ADMIN_PASSWORD invalide` | Moins de 8 caractères, plus de 72 octets, ou égal à `changer-moi` | Changer la variable, Restart |
| `password authentication failed` ou `connection refused` | Adresse de base incorrecte | `127.0.0.1`, noms préfixés `cpuser_hitt`, mot de passe alphanumérique, utilisateur ajouté à la base (étape 5) |
| `No module named 'a2wsgi'` ou `'fastapi'` | `pip` lancé hors de l'environnement | Refaire 7.5 en commençant par `source` |
| Catalogue vide, mot **CORS** dans la console | `CORS_ORIGINS` différent de l'adresse du site | `https://orientation.exemple.com` sans `/` final, Restart |
| Le site appelle `localhost` | Build sans `VITE_API_URL` | Refaire 8.1 puis 8.3 |
| 404 en rechargeant `/formations` ou une autre page | `.htaccess` absent du dossier du site | Étape 8.2, afficher les fichiers cachés |
| Bouton Google en erreur | Origine non autorisée, ou identifiant absent du build | Étape 9 |
| Première page très lente, les suivantes rapides | Démarrage de Python | Normal |
| `Killed` pendant `pip install` | Mémoire du compte insuffisante | Support o2switch, outil Utilisation des ressources |

Collez au support ou à l'équipe le message du log **sans** mot de passe, sans `JWT_SECRET` et sans `DATABASE_URL`.
