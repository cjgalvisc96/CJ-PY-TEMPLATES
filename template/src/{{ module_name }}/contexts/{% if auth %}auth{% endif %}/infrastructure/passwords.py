"""Password hashing with Argon2id, on the library's recommended settings."""

import asyncio

from argon2 import PasswordHasher
from argon2.exceptions import InvalidHashError, VerificationError


class Argon2PasswordHasher:
    def __init__(self) -> None:
        self._argon2 = PasswordHasher()
        self._no_user = self._argon2.hash("nobody has this password")

    async def hash(self, password: str) -> str:
        # Slow on purpose, so it runs in a thread and does not hold up other requests.
        return await asyncio.to_thread(self._argon2.hash, password)

    async def verify(self, password: str, password_hash: str | None) -> bool:
        try:
            await asyncio.to_thread(self._argon2.verify, password_hash or self._no_user, password)
        except (VerificationError, InvalidHashError):
            return False
        return password_hash is not None
