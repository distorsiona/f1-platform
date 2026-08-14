from typing import Any, Optional

import httpx


class OpenF1Client:
    BASE_URL = "https://api.openf1.org/v1"

    def __init__(self) -> None:
        self.timeout = 30.0

    async def _get(
        self,
        endpoint: str,
        params: Optional[dict[str, Any]] = None,
    ) -> list[dict[str, Any]]:
        url = f"{self.BASE_URL}/{endpoint}"

        async with httpx.AsyncClient(timeout=self.timeout) as client:
            response = await client.get(
                url,
                params=params or {},
            )

            response.raise_for_status()

            data = response.json()

            if isinstance(data, list):
                return data

            return []

    async def get_sessions(
        self,
        year: int,
        session_name: str = "Race",
    ) -> list[dict[str, Any]]:
        return await self._get(
            "sessions",
            {
                "year": year,
                "session_name": session_name,
            },
        )

    async def get_drivers(
        self,
        session_key: int,
    ) -> list[dict[str, Any]]:
        return await self._get(
            "drivers",
            {
                "session_key": session_key,
            },
        )

    async def get_laps(
        self,
        session_key: int,
        driver_number: Optional[int] = None,
    ) -> list[dict[str, Any]]:
        params: dict[str, Any] = {
            "session_key": session_key,
        }

        if driver_number is not None:
            params["driver_number"] = driver_number

        return await self._get(
            "laps",
            params,
        )

    async def get_stints(
        self,
        session_key: int,
        driver_number: Optional[int] = None,
    ) -> list[dict[str, Any]]:
        params: dict[str, Any] = {
            "session_key": session_key,
        }

        if driver_number is not None:
            params["driver_number"] = driver_number

        return await self._get(
            "stints",
            params,
        )

    async def get_pit(
        self,
        session_key: int,
        driver_number: Optional[int] = None,
    ) -> list[dict[str, Any]]:
        params: dict[str, Any] = {
            "session_key": session_key,
        }

        if driver_number is not None:
            params["driver_number"] = driver_number

        return await self._get(
            "pit",
            params,
        )

    async def get_positions(
        self,
        session_key: int,
        driver_number: Optional[int] = None,
    ) -> list[dict[str, Any]]:
        params: dict[str, Any] = {
            "session_key": session_key,
        }

        if driver_number is not None:
            params["driver_number"] = driver_number

        return await self._get(
            "position",
            params,
        )

    async def get_intervals(
        self,
        session_key: int,
        driver_number: Optional[int] = None,
    ) -> list[dict[str, Any]]:
        params: dict[str, Any] = {
            "session_key": session_key,
        }

        if driver_number is not None:
            params["driver_number"] = driver_number

        return await self._get(
            "intervals",
            params,
        )

    async def get_weather(
        self,
        session_key: int,
    ) -> list[dict[str, Any]]:
        return await self._get(
            "weather",
            {
                "session_key": session_key,
            },
        )

    async def get_race_control(
        self,
        session_key: int,
    ) -> list[dict[str, Any]]:
        return await self._get(
            "race_control",
            {
                "session_key": session_key,
            },
        )


openf1_client = OpenF1Client()