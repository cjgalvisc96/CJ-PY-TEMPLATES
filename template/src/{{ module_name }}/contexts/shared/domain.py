"""Shared domain building blocks — pure Python: no ORM, no framework."""

from dataclasses import dataclass, field
from datetime import UTC, datetime
from typing import Protocol, Self
from uuid import UUID, uuid4


class DomainError(Exception):
    """Base of every error the domain raises."""


class DomainValidationError(DomainError):
    """A value object or entity invariant was violated."""


class EntityNotFoundError(DomainError):
    def __init__(self, entity: str, identifier: object) -> None:
        self.entity = entity
        self.identifier = identifier
        super().__init__(f"{entity} not found: {identifier}")


class ConflictError(DomainError):
    """An operation conflicts with an existing aggregate (e.g. uniqueness)."""


@dataclass(frozen=True, slots=True)
class EntityId:
    """An immutable UUID identity. Subclass per aggregate for type safety."""

    value: UUID

    def __post_init__(self) -> None:
        if not isinstance(self.value, UUID):
            raise DomainValidationError(f"{type(self).__name__} must wrap a UUID")

    @classmethod
    def generate(cls) -> Self:
        return cls(uuid4())

    @classmethod
    def from_string(cls, raw: str) -> Self:
        try:
            return cls(UUID(str(raw)))
        except ValueError as exc:
            raise DomainValidationError(f"Invalid {cls.__name__}: {raw!r}") from exc

    def __str__(self) -> str:
        return str(self.value)


@dataclass(frozen=True, kw_only=True)
class DomainEvent:
    """A fact that happened in the domain; subclasses add their own payload fields."""

    event_id: UUID = field(default_factory=uuid4)
    occurred_at: datetime = field(default_factory=lambda: datetime.now(UTC))

    @property
    def name(self) -> str:
        return type(self).__name__


class AggregateRoot:
    """Base for aggregate roots; records domain events for later publication."""

    def __init__(self) -> None:
        self._events: list[DomainEvent] = []

    def record_event(self, event: DomainEvent) -> None:
        self._events.append(event)

    def pull_events(self) -> list[DomainEvent]:
        events = list(self._events)
        self._events.clear()
        return events


class EventPublisher(Protocol):
    """Port: publishes domain events to whoever subscribed."""

    async def publish_all(self, events: list[DomainEvent]) -> None: ...
