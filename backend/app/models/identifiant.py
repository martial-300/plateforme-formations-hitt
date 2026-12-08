"""Identifiant UUID stocké en CHAR(36), forme renvoyée par UUID() de MariaDB."""

import uuid

from sqlalchemy import CHAR, TypeDecorator


class Identifiant(TypeDecorator):
    impl = CHAR(36)
    cache_ok = True

    def process_bind_param(self, value, dialect):
        if value is None:
            return None
        return str(value if isinstance(value, uuid.UUID) else uuid.UUID(str(value)))

    def process_result_value(self, value, dialect):
        if value is None:
            return None
        return uuid.UUID(str(value))
