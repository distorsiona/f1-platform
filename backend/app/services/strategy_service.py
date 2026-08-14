from fastapi import HTTPException

from app.clients.openf1_client import openf1_client
from app.schemas.strategy import (
    StrategyDriver,
    StrategyInterval,
    StrategyLap,
    StrategyPitStop,
    StrategyPosition,
    StrategyRaceControl,
    StrategyRaceInfo,
    StrategyResponse,
    StrategyStint,
    StrategyWeather,
)


class StrategyService:
    async def get_strategy(
        self,
        year: int,
        circuit: str,
    ) -> StrategyResponse:
        sessions = await openf1_client.get_sessions(
            year=year,
            session_name="Race",
        )

        if not sessions:
            raise HTTPException(
                status_code=404,
                detail="No race sessions found for this year.",
            )

        race_session = self._find_race_session(
            sessions=sessions,
            circuit=circuit,
        )

        if race_session is None:
            raise HTTPException(
                status_code=404,
                detail=f"Race '{circuit}' not found for {year}.",
            )

        session_key = race_session.get("session_key")

        if session_key is None:
            raise HTTPException(
                status_code=500,
                detail="OpenF1 race does not contain session_key.",
            )

        drivers_data = await openf1_client.get_drivers(
            session_key=session_key,
        )

        laps_data = await openf1_client.get_laps(
            session_key=session_key,
        )

        stints_data = await openf1_client.get_stints(
            session_key=session_key,
        )

        pit_data = await openf1_client.get_pit(
            session_key=session_key,
        )

        positions_data = await openf1_client.get_positions(
            session_key=session_key,
        )

        intervals_data = await openf1_client.get_intervals(
            session_key=session_key,
        )

        weather_data = await openf1_client.get_weather(
            session_key=session_key,
        )

        race_control_data = await openf1_client.get_race_control(
            session_key=session_key,
        )

        race = StrategyRaceInfo(
            session_key=session_key,
            year=year,
            name=race_session.get(
                "meeting_name",
                race_session.get(
                    "session_name",
                    circuit,
                ),
            ),
            circuit_short_name=race_session.get(
                "circuit_short_name",
            ),
            country_name=race_session.get(
                "country_name",
            ),
            date_start=race_session.get(
                "date_start",
            ),
            date_end=race_session.get(
                "date_end",
            ),
        )

        drivers = [
            StrategyDriver(
                driver_number=item["driver_number"],
                broadcast_name=item.get("broadcast_name"),
                full_name=item.get("full_name"),
                first_name=item.get("first_name"),
                last_name=item.get("last_name"),
                name_acronym=item.get("name_acronym"),
                team_name=item.get("team_name"),
                team_colour=item.get("team_colour"),
                country_code=item.get("country_code"),
                headshot_url=item.get("headshot_url"),
            )
            for item in drivers_data
            if item.get("driver_number") is not None
        ]

        laps = [
            StrategyLap(
                driver_number=item["driver_number"],
                lap_number=item["lap_number"],
                lap_duration=item.get("lap_duration"),
                duration_sector_1=item.get(
                    "duration_sector_1",
                ),
                duration_sector_2=item.get(
                    "duration_sector_2",
                ),
                duration_sector_3=item.get(
                    "duration_sector_3",
                ),
                i1_speed=item.get("i1_speed"),
                i2_speed=item.get("i2_speed"),
                st_speed=item.get("st_speed"),
                is_pit_out_lap=item.get(
                    "is_pit_out_lap",
                ),
            )
            for item in laps_data
            if item.get("driver_number") is not None
            and item.get("lap_number") is not None
        ]

        stints = [
            StrategyStint(
                driver_number=item["driver_number"],
                stint_number=item.get("stint_number"),
                lap_start=item.get("lap_start"),
                lap_end=item.get("lap_end"),
                compound=item.get("compound"),
                tyre_age_at_start=item.get(
                    "tyre_age_at_start",
                ),
            )
            for item in stints_data
            if item.get("driver_number") is not None
        ]

        pit_stops = [
            StrategyPitStop(
                driver_number=item["driver_number"],
                lap_number=item.get("lap_number"),
                pit_duration=item.get("pit_duration"),
                date=item.get("date"),
            )
            for item in pit_data
            if item.get("driver_number") is not None
        ]

        positions = [
            StrategyPosition(
                driver_number=item["driver_number"],
                position=item.get("position"),
                date=item.get("date"),
            )
            for item in positions_data
            if item.get("driver_number") is not None
        ]

        intervals = [
            StrategyInterval(
                driver_number=item["driver_number"],
                gap_to_leader=item.get(
                    "gap_to_leader",
                ),
                interval=item.get("interval"),
                date=item.get("date"),
            )
            for item in intervals_data
            if item.get("driver_number") is not None
        ]

        weather = [
            StrategyWeather(
                air_temperature=item.get(
                    "air_temperature",
                ),
                track_temperature=item.get(
                    "track_temperature",
                ),
                humidity=item.get("humidity"),
                pressure=item.get("pressure"),
                rainfall=item.get("rainfall"),
                wind_direction=item.get(
                    "wind_direction",
                ),
                wind_speed=item.get("wind_speed"),
                date=item.get("date"),
            )
            for item in weather_data
        ]

        race_control = [
            StrategyRaceControl(
                category=item.get("category"),
                flag=item.get("flag"),
                lap_number=item.get("lap_number"),
                driver_number=item.get(
                    "driver_number",
                ),
                message=item.get("message"),
                scope=item.get("scope"),
                sector=item.get("sector"),
                date=item.get("date"),
            )
            for item in race_control_data
        ]

        return StrategyResponse(
            race=race,
            drivers=drivers,
            laps=laps,
            stints=stints,
            pit_stops=pit_stops,
            positions=positions,
            intervals=intervals,
            weather=weather,
            race_control=race_control,
        )

    def _find_race_session(
        self,
        sessions: list[dict],
        circuit: str,
    ) -> dict | None:
        normalized_circuit = circuit.strip().lower()

        for session in sessions:
            values_to_check = [
                session.get("circuit_short_name"),
                session.get("country_name"),
                session.get("location"),
                session.get("meeting_name"),
            ]

            for value in values_to_check:
                if not value:
                    continue

                normalized_value = str(value).strip().lower()

                if (
                    normalized_circuit in normalized_value
                    or normalized_value in normalized_circuit
                ):
                    return session

        return None


strategy_service = StrategyService()