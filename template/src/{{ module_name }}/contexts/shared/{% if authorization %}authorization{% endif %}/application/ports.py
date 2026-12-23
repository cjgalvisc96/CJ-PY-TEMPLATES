"""What the rest of the application expects from an authorization engine."""

from typing import Protocol


class Authorizer(Protocol):
    def require(self, role: str, permission: str) -> None:
        """Raise ``PermissionDeniedError`` unless the role grants the permission."""
        ...
