"""Base simulation adapter interface for AdamVLN v0.

v0 intent:
- provide a stable, stub-safe abstraction without importing heavy simulator packages
- return structured dictionaries with explicit status fields
- allow smoke/verify tooling to run before real integration exists
"""

from __future__ import annotations

from abc import ABC, abstractmethod
from typing import Any


class SimAdapter(ABC):
    """Abstract simulator adapter for AdamVLN.

    Implementations in v0 are expected to be lightweight stubs that can operate
    even when underlying simulator packages are unavailable.
    """

    @property
    @abstractmethod
    def name(self) -> str:
        """Human-readable adapter name."""

    @abstractmethod
    def is_available(self) -> bool:
        """Return True if the simulator package appears importable/usable."""

    @abstractmethod
    def startup(self) -> bool:
        """Initialize adapter state for a smoke run. Returns success boolean."""

    @abstractmethod
    def shutdown(self) -> None:
        """Shutdown adapter state. Must be safe to call multiple times."""

    @abstractmethod
    def reset(self, scene_id: str | None = None) -> dict[str, Any]:
        """Reset environment state and return a structured status dictionary."""

    @abstractmethod
    def step(self, action: dict[str, Any] | None = None) -> dict[str, Any]:
        """Advance one step and return a structured status dictionary."""

    @abstractmethod
    def get_observation(self) -> dict[str, Any]:
        """Return a stub-safe observation payload with explicit status fields."""

    @abstractmethod
    def healthcheck(self) -> dict[str, Any]:
        """Return adapter health information for smoke/verify scripts."""
