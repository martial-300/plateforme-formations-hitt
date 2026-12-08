-- Schéma MVP HIT-T Reco : 4 tables (cf. docs/modele-donnees.md)
-- MariaDB 10.6 (o2switch et Docker). Identifiants CHAR(36) via UUID().
-- Exécuté avant 02_catalogue_hitt.sql. En développement, le backend crée aussi
-- les tables au démarrage (SQLAlchemy create_all, pas d'Alembic dans le MVP) :
-- ce script doit rester aligné avec les modèles ORM.

CREATE TABLE IF NOT EXISTS utilisateurs (
    id                 CHAR(36)     NOT NULL PRIMARY KEY DEFAULT (UUID()),
    nom                VARCHAR(100) NOT NULL,
    prenom             VARCHAR(100) NOT NULL,
    email              VARCHAR(255) NOT NULL UNIQUE,
    mot_de_passe_hash  VARCHAR(255),              -- NULL pour un compte Google (RF-13)
    google_id          VARCHAR(255) UNIQUE,       -- identifiant « sub » Google, NULL pour un compte email
    role               VARCHAR(20)  NOT NULL DEFAULT 'apprenant',
    date_creation      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT utilisateurs_role_check CHECK (role IN ('apprenant', 'administrateur')),
    CONSTRAINT utilisateurs_check CHECK (mot_de_passe_hash IS NOT NULL OR google_id IS NOT NULL)
);

CREATE TABLE IF NOT EXISTS profils_apprenants (
    id                      CHAR(36)     NOT NULL PRIMARY KEY DEFAULT (UUID()),
    utilisateur_id          CHAR(36)     NOT NULL UNIQUE,
    niveau_etudes           VARCHAR(50)  NOT NULL,
    competences             TEXT         NOT NULL,
    centres_interet         TEXT         NOT NULL,
    objectif_professionnel  TEXT         NOT NULL,
    type_souhaite           VARCHAR(20)  NOT NULL,
    budget_max_fcfa         INTEGER      NOT NULL,
    date_maj                TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT profils_apprenants_utilisateur_id_fk
        FOREIGN KEY (utilisateur_id) REFERENCES utilisateurs(id) ON DELETE CASCADE,
    CONSTRAINT profils_apprenants_type_souhaite_check
        CHECK (type_souhaite IN ('carte', 'modulaire')),
    CONSTRAINT profils_apprenants_budget_max_fcfa_check CHECK (budget_max_fcfa >= 0)
);

-- Même définition que dans 02_catalogue_hitt.sql (IF NOT EXISTS : pas de conflit).
CREATE TABLE IF NOT EXISTS formations (
    id               CHAR(36)     NOT NULL PRIMARY KEY DEFAULT (UUID()),
    intitule         VARCHAR(200) NOT NULL,
    description      TEXT         NOT NULL,
    domaine          VARCHAR(20)  NOT NULL,
    type             VARCHAR(20)  NOT NULL,
    duree_valeur     DECIMAL(4,1) NOT NULL,
    duree_unite      VARCHAR(10)  NOT NULL,
    cout_fcfa        INTEGER      NOT NULL,
    cout_promo_fcfa  INTEGER,
    mots_cles        JSON         NOT NULL,
    date_creation    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT formations_domaine_check
        CHECK (domaine IN ('SISG', 'IA-Data', 'TRIT', 'TREB')),
    CONSTRAINT formations_type_check CHECK (type IN ('carte', 'modulaire')),
    CONSTRAINT formations_duree_unite_check
        CHECK (duree_unite IN ('heure', 'jour', 'semaine', 'mois'))
);

CREATE TABLE IF NOT EXISTS recommandations (
    id                CHAR(36)     NOT NULL PRIMARY KEY DEFAULT (UUID()),
    utilisateur_id    CHAR(36)     NOT NULL,
    formation_id      CHAR(36)     NOT NULL,
    score             DECIMAL(5,4) NOT NULL,
    mots_cles_communs JSON         NOT NULL DEFAULT (JSON_ARRAY()),
    retour            VARCHAR(20)  NOT NULL DEFAULT 'aucun',
    date_generation   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT recommandations_utilisateur_id_fk
        FOREIGN KEY (utilisateur_id) REFERENCES utilisateurs(id) ON DELETE CASCADE,
    CONSTRAINT recommandations_formation_id_fk
        FOREIGN KEY (formation_id) REFERENCES formations(id) ON DELETE CASCADE,
    CONSTRAINT recommandations_score_check CHECK (score BETWEEN 0 AND 1),
    CONSTRAINT recommandations_retour_check
        CHECK (retour IN ('pertinent', 'non_pertinent', 'aucun'))
);

CREATE INDEX IF NOT EXISTS idx_recommandations_utilisateur ON recommandations(utilisateur_id);
CREATE INDEX IF NOT EXISTS idx_recommandations_formation   ON recommandations(formation_id);
CREATE INDEX IF NOT EXISTS idx_formations_domaine_type     ON formations(domaine, type);
