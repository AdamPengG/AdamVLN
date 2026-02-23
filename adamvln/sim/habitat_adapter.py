"""Habitat adapter stub for AdamVLN v0.

This module intentionally avoids hard dependencies on Habitat packages.
All availability checks are lazy and return structured stub responses.
"""

from __future__ import annotations

import importlib
from typing import Any

from .base import SimAdapter


class HabitatAdapter(SimAdapter):
    """Stub-safe Habitat adapter.

    v0 behavior:
    - checks Habitat importability lazily
    - always supports stub smoke path
    - does not start real Habitat simulation even if packages are installed
    """

    def __init__(self) -> None:
        self._started = False
        self._available_checked = False
        self._available = False
        self._availability_reason = "not_checked"
        print("HABITAT_ADAPTER_INIT")

    @property
    def name(self) -> str:
        return "habitat"

    def _check_import(self) -> tuple[bool, str]:
        if self._available_checked:
            return self._available, self._availability_reason
        candidates = ("habitat", "habitat_sim", "habitat_simulator")
        for mod_name in candidates:
            try:
                importlib.import_module(mod_name)
                self._available = True
                self._availability_reason = f"importable:{mod_name}"
                print(f"HABITAT_IMPORT_OK module={mod_name}")
                break
            except Exception as exc:  # noqa: BLE001 - stub diagnostics only
                last_exc = exc
        else:
            self._available = False
            self._availability_reason = f"missing:{type(last_exc).__name__}" if 'last_exc' in locals() else "missing:unknown"
            print(f"HABITAT_IMPORT_MISSING reason={self._availability_reason}")
        self._available_checked = True
        return self._available, self._availability_reason

    def is_available(self) -> bool:
        available, _ = self._check_import()
        return available

    def startup(self) -> bool:
        available, reason = self._check_import()
        print(f"HABITAT_SMOKE_STUB_START available={int(available)} reason={reason}")
        self._started = True
        print("HABITAT_SMOKE_STUB_OK")
        return True

    def shutdown(self) -> None:
        if self._started:
            print("HABITAT_SMOKE_STUB_SHUTDOWN")
        self._started = False

    def reset(self, scene_id: str | None = None) -> dict[str, Any]:
        return {
            "status": "ok",
            "adapter": self.name,
            "mode": "stub",
            "op": "reset",
            "scene_id": scene_id,
            "started": self._started,
        }

    def step(self, action: dict[str, Any] | None = None) -> dict[str, Any]:
        return {
            "status": "ok",
            "adapter": self.name,
            "mode": "stub",
            "op": "step",
            "action": action or {},
            "started": self._started,
        }

    def get_observation(self) -> dict[str, Any]:
        return {
            "status": "ok",
            "adapter": self.name,
            "mode": "stub",
            "observation": {
                "rgb": None,
                "depth": None,
                "pose": None,
                "note": "v0 stub observation",
            },
        }

    def healthcheck(self) -> dict[str, Any]:
        available, reason = self._check_import()
        return {
            "status": "ok",
            "adapter": self.name,
            "started": self._started,
            "available": available,
            "availability_reason": reason,
            "stub_mode": True,
        }
