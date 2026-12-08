import os
import uuid
from collections.abc import Iterator
from pathlib import Path

import pymysql.converters
import pytest
from fastapi.testclient import TestClient
from pymysql.constants import CLIENT
from sqlalchemy import create_engine
from sqlalchemy.engine import Connection, Engine
from sqlalchemy.exc import OperationalError
from sqlalchemy.orm import Session

# pymysql ne sait pas lier un uuid.UUID : les scripts de test en passent encore.
pymysql.converters.encoders[uuid.UUID] = (
    lambda valeur, charset, mapping=None: "'" + str(valeur) + "'"
)

# Valeurs factices pour les tests : aucune base réelle n'est contactée tant que
# l'application n'est pas démarrée (lifespan non déclenché par TestClient sans `with`).
os.environ.setdefault(
    "DATABASE_URL", "mysql+pymysql://test:test@127.0.0.1:3306/test?charset=utf8mb4"
)
os.environ.setdefault("JWT_SECRET", "secret-de-test-uniquement-0123456789abcdef")
os.environ.setdefault("CORS_ORIGINS", "http://localhost:5173")

CATALOGUE_SQL = Path(__file__).resolve().parents[2] / "database" / "02_catalogue_hitt.sql"

# Base jetable du service `db-test` de docker-compose.yml (identifiants de test, non secrets).
URL_BASE_TEST = os.environ.get(
    "TEST_DATABASE_URL",
    "mysql+pymysql://test:test@127.0.0.1:33306/hitt_test?charset=utf8mb4",
)


def executer_script(connexion: Connection, script: str) -> None:
    """Exécute un fichier SQL (plusieurs requêtes). pymysql exige MULTI_STATEMENTS."""
    curseur = connexion.connection.driver_connection.cursor()
    try:
        curseur.execute(script)
        while curseur.nextset():
            pass
    finally:
        curseur.close()


@pytest.fixture(scope="session")
def moteur_test() -> Iterator[Engine]:
    from app import models  # noqa: F401  (enregistre les modèles dans Base.metadata)
    from app.database import Base

    moteur = create_engine(URL_BASE_TEST, connect_args={"client_flag": CLIENT.MULTI_STATEMENTS})
    # Les tables sont supprimées puis recréées : jamais sur une base qui n'est pas de test.
    if not (moteur.url.database or "").endswith("_test"):
        pytest.fail(
            f"Refus : {moteur.url.database!r} n'est pas une base de test (nom en « _test »)",
            pytrace=False,
        )
    try:
        moteur.connect().close()
    except OperationalError:
        pytest.fail(
            "Base de test injoignable : lancer `docker compose --profile test up -d db-test` "
            f"(ou définir TEST_DATABASE_URL). URL essayée : {moteur.url!r}",
            pytrace=False,
        )
    Base.metadata.drop_all(moteur)
    Base.metadata.create_all(moteur)
    yield moteur
    Base.metadata.drop_all(moteur)
    moteur.dispose()


@pytest.fixture
def db(moteur_test: Engine) -> Iterator[Session]:
    """Session isolée : tout ce que le test écrit est annulé à la fin.

    MariaDB valide un DDL (ALTER, CREATE) tout de suite, ce qui casse la transaction
    du test. Dans ce cas les tables sont reconstruites pour le test suivant.
    """
    from app.database import Base

    connexion = moteur_test.connect()
    transaction = connexion.begin()
    session = Session(
        bind=connexion, expire_on_commit=False, join_transaction_mode="create_savepoint"
    )
    yield session
    session.close()
    # Un DDL MariaDB (ALTER, CREATE) valide la transaction tout de suite.
    # Le retour arrière ne peut plus l'annuler : on reconstruit les tables.
    if transaction.is_active:
        transaction.rollback()
        connexion.close()
    else:
        connexion.close()
        with moteur_test.begin() as remise_a_zero:
            Base.metadata.drop_all(remise_a_zero)
            Base.metadata.create_all(remise_a_zero)


@pytest.fixture
def client(db: Session) -> Iterator[TestClient]:
    """Client de l'API dont `get_db` pointe sur la session isolée du test."""
    from app.database import get_db
    from app.main import app

    app.dependency_overrides[get_db] = lambda: db
    yield TestClient(app)
    app.dependency_overrides.clear()


@pytest.fixture
def catalogue(db):
    """Les 96 formations de `database/02_catalogue_hitt.sql`, annulées à la fin du test."""
    # Script statique du dépôt, sans paramètre : il vérifie aussi que le modèle ORM accepte
    # exactement les lignes chargées dans MariaDB au premier démarrage.
    script = CATALOGUE_SQL.read_text(encoding="utf-8")
    # CREATE TABLE est un DDL : MariaDB le validerait hors transaction et annulerait
    # l'isolation du test. Les tables existent déjà (create_all). On ne rejoue que l'INSERT.
    db.connection().exec_driver_sql(script[script.index("INSERT INTO formations") :])
    return db
