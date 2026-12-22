"""Contract of the dummy context — everything another context may know about it.

Like a ``.proto`` file: the messages that cross the boundary and the operations
on offer. The dummy context implements it; consumers depend on this module only,
never on ``contexts.dummy``.
"""

from dataclasses import dataclass
from typing import Protocol


@dataclass(frozen=True, slots=True)
class DummySummary:
    """Message: the public view of a dummy."""

    id: str
    name: str


class DummyService(Protocol):
    """Service: what other contexts may ask the dummy context."""

    async def get_dummy(self, dummy_id: str) -> DummySummary | None:
        """Return the dummy with that id, or ``None`` when there is none."""
        ...
