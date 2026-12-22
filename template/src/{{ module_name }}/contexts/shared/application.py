"""Shared application building blocks."""

from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class Page[T]:
    """One page of a listing, plus the total across all pages."""

    items: list[T]
    total: int
    limit: int
    offset: int
