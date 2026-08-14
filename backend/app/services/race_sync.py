from datetime import date

from fastapi import HTTPException

from app.db.supabase import supabase_admin
from app.services.jolpica import (
    get_races_by_year,
    get_race_results_by_year,
)
from app.services.openf1 import get_meetings


def sync_races_jolpica(year: int):

    # -----------------------------------------------------
    # 1. Season
    # -----------------------------------------------------

    season_response = (
        supabase_admin
        .table("Season")
        .select("id")
        .eq("year", year)
        .limit(1)
        .execute()
    )

    if not season_response.data:
        raise HTTPException(
            status_code=404,
            detail=f"Season {year} no existe"
        )

    season_id = season_response.data[0]["id"]

    # -----------------------------------------------------
    # 2. Circuitos
    # -----------------------------------------------------

    circuits_response = (
        supabase_admin
        .table("Circuit")
        .select("id,jolpica_id")
        .execute()
    )

    circuit_map = {
        circuit["jolpica_id"]: circuit["id"]
        for circuit in circuits_response.data
        if circuit.get("jolpica_id")
    }

    # -----------------------------------------------------
    # 3. Carreras desde Jolpica
    # -----------------------------------------------------

    races = get_races_by_year(year)

    rows = []
    unmatched_circuits = []

    for race in races:

        circuit_data = race.get("Circuit", {})
        jolpica_circuit_id = circuit_data.get("circuitId")

        circuit_id = circuit_map.get(
            jolpica_circuit_id
        )

        if not circuit_id:
            unmatched_circuits.append({
                "race": race.get("raceName"),
                "circuit": jolpica_circuit_id,
            })
            continue

        race_date_str = race.get("date")

        race_status = "scheduled"

        if race_date_str:
            race_date_value = date.fromisoformat(
                race_date_str
            )

            if race_date_value < date.today():
                race_status = "completed"

        rows.append({
            "season_id": season_id,
            "circuit_id": circuit_id,
            "round": int(race["round"]),
            "name": race.get("raceName"),
            "race_date": race_date_str,
            "race_time": (
                race.get("time", "").replace("Z", "")
                if race.get("time")
                else None
            ),
            "status": race_status,
        })

    # -----------------------------------------------------
    # 4. Upsert
    # -----------------------------------------------------

    data = []

    if rows:
        response = (
            supabase_admin
            .table("Race")
            .upsert(
                rows,
                on_conflict="season_id,round"
            )
            .execute()
        )

        data = response.data

    return {
        "year": year,
        "received": len(races),
        "synced": len(rows),
        "unmatched_circuits": unmatched_circuits,
        "data": data,
    }


def sync_race_results(year: int):

    # -----------------------------------------------------
    # 1. Season
    # -----------------------------------------------------

    season_response = (
        supabase_admin
        .table("Season")
        .select("id")
        .eq("year", year)
        .limit(1)
        .execute()
    )

    if not season_response.data:
        raise HTTPException(
            status_code=404,
            detail=f"Season {year} no existe",
        )

    season_id = season_response.data[0]["id"]

    # -----------------------------------------------------
    # 2. Races
    # -----------------------------------------------------

    races_response = (
        supabase_admin
        .table("Race")
        .select("id,round")
        .eq("season_id", season_id)
        .execute()
    )

    race_map = {
        int(race["round"]): race["id"]
        for race in races_response.data
    }

    # -----------------------------------------------------
    # 3. Drivers
    # -----------------------------------------------------

    drivers_response = (
        supabase_admin
        .table("Driver")
        .select("id,jolpica_id")
        .execute()
    )

    driver_map = {
        driver["jolpica_id"]: driver["id"]
        for driver in drivers_response.data
        if driver.get("jolpica_id")
    }

    # -----------------------------------------------------
    # 4. Constructors
    # -----------------------------------------------------

    constructors_response = (
        supabase_admin
        .table("Constructor")
        .select("id,jolpica_id")
        .execute()
    )

    constructor_map = {
        constructor["jolpica_id"]: constructor["id"]
        for constructor in constructors_response.data
        if constructor.get("jolpica_id")
    }

    # -----------------------------------------------------
    # 5. Resultados Jolpica
    # -----------------------------------------------------

    race_data = get_race_results_by_year(year)

    rows = []
    unmatched = []

    for race in race_data:

        round_number = int(race["round"])

        race_id = race_map.get(
            round_number
        )

        if not race_id:
            unmatched.append({
                "round": round_number,
                "race": race.get("raceName"),
                "reason": "Race not found",
            })
            continue

        for result in race.get("Results", []):

            driver_data = result.get(
                "Driver",
                {},
            )

            constructor_data = result.get(
                "Constructor",
                {},
            )

            jolpica_driver_id = (
                driver_data.get("driverId")
            )

            jolpica_constructor_id = (
                constructor_data.get(
                    "constructorId"
                )
            )

            driver_id = driver_map.get(
                jolpica_driver_id
            )

            constructor_id = constructor_map.get(
                jolpica_constructor_id
            )

            if not driver_id:
                unmatched.append({
                    "round": round_number,
                    "driver": jolpica_driver_id,
                    "reason": "Driver not found",
                })
                continue

            if not constructor_id:
                unmatched.append({
                    "round": round_number,
                    "constructor": jolpica_constructor_id,
                    "reason": "Constructor not found",
                })
                continue

            finish_position = (
                int(result["position"])
                if result.get(
                    "position",
                    "",
                ).isdigit()
                else None
            )

            grid_position = (
                int(result["grid"])
                if result.get(
                    "grid",
                    "",
                ).isdigit()
                else None
            )

            fastest_lap = result.get(
                "FastestLap",
                {},
            )

            fastest_lap_rank = (
                int(fastest_lap["rank"])
                if fastest_lap.get(
                    "rank",
                    "",
                ).isdigit()
                else None
            )

            fastest_lap_number = (
                int(fastest_lap["lap"])
                if fastest_lap.get(
                    "lap",
                    "",
                ).isdigit()
                else None
            )

            average_speed_data = (
                fastest_lap.get(
                    "AverageSpeed",
                    {},
                )
            )

            average_speed = (
                float(
                    average_speed_data["speed"]
                )
                if average_speed_data.get(
                    "speed"
                )
                else None
            )

            status = result.get(
                "status",
                "",
            )

            is_dns = (
                status == "Did not start"
            )

            is_dsq = (
                status == "Disqualified"
            )

            finished_statuses = {
                "Finished",
                "Lapped",
            }

            is_dnf = (
                status not in finished_statuses
                and not status.startswith("+")
                and not is_dns
                and not is_dsq
            )

            rows.append({
                "race_id": race_id,
                "driver_id": driver_id,
                "constructor_id": constructor_id,

                "driver_number": (
                    int(result["number"])
                    if result.get(
                        "number",
                        "",
                    ).isdigit()
                    else None
                ),

                "grid_position":
                    grid_position,

                "finish_position":
                    finish_position,

                "finish_position_text":
                    result.get("positionText"),

                "points": float(
                    result.get(
                        "points",
                        0,
                    )
                ),

                "laps_completed": int(
                    result.get(
                        "laps",
                        0,
                    )
                ),

                "status": status,

                "fastest_lap_rank":
                    fastest_lap_rank,

                "fastest_lap_number":
                    fastest_lap_number,

                "average_speed":
                    average_speed,

                "positions_gained": (
                    grid_position - finish_position
                    if (
                        grid_position is not None
                        and finish_position is not None
                    )
                    else None
                ),

                "is_winner":
                    finish_position == 1,

                "is_podium": (
                    finish_position is not None
                    and finish_position <= 3
                ),

                "is_dnf": is_dnf,
                "is_dns": is_dns,
                "is_dsq": is_dsq,
            })

    # -----------------------------------------------------
    # 6. Upsert
    # -----------------------------------------------------

    if rows:
        (
            supabase_admin
            .table("Race_Result")
            .upsert(
                rows,
                on_conflict="race_id,driver_id",
            )
            .execute()
        )

    return {
        "year": year,
        "races_received": len(race_data),
        "synced_results": len(rows),
        "unmatched": unmatched,
    }


def sync_races_openf1(year: int):

    # -----------------------------------------------------
    # 1. Season
    # -----------------------------------------------------

    season_response = (
        supabase_admin
        .table("Season")
        .select("id")
        .eq("year", year)
        .limit(1)
        .execute()
    )

    if not season_response.data:
        raise HTTPException(
            status_code=404,
            detail=f"Season {year} no existe",
        )

    season_id = season_response.data[0]["id"]

    # -----------------------------------------------------
    # 2. Races
    # -----------------------------------------------------

    races_response = (
        supabase_admin
        .table("Race")
        .select(
            """
            id,
            round,
            name,
            race_date,
            circuit_id
            """
        )
        .eq("season_id", season_id)
        .execute()
    )

    races = races_response.data

    # -----------------------------------------------------
    # 3. Circuits
    # -----------------------------------------------------

    circuits_response = (
        supabase_admin
        .table("Circuit")
        .select(
            "id,openf1_circuit_key"
        )
        .execute()
    )

    circuit_map = {
        circuit["id"]:
            circuit["openf1_circuit_key"]
        for circuit in circuits_response.data
        if circuit.get(
            "openf1_circuit_key"
        ) is not None
    }

    # -----------------------------------------------------
    # 4. Meetings OpenF1
    # -----------------------------------------------------

    meetings = get_meetings(year)

    matched = []
    unmatched = []

    for race in races:

        openf1_circuit_key = (
            circuit_map.get(
                race["circuit_id"]
            )
        )

        if openf1_circuit_key is None:
            unmatched.append({
                "race": race["name"],
                "round": race["round"],
                "reason":
                    "Circuit has no OpenF1 circuit_key",
            })
            continue

        candidates = []

        for meeting in meetings:

            if (
                meeting.get("circuit_key")
                != openf1_circuit_key
            ):
                continue

            meeting_name = (
                meeting.get(
                    "meeting_name"
                )
                or ""
            ).lower()

            official_name = (
                meeting.get(
                    "meeting_official_name"
                )
                or ""
            ).lower()

            # Excluir testing
            if (
                "test" in meeting_name
                or "test" in official_name
            ):
                continue

            candidates.append(
                meeting
            )

        if not candidates:
            unmatched.append({
                "race": race["name"],
                "round": race["round"],
                "circuit_key":
                    openf1_circuit_key,
                "reason":
                    "No OpenF1 meeting found",
            })
            continue

        # Si existe más de un candidato,
        # elegir el más cercano por fecha.
        if (
            len(candidates) > 1
            and race.get("race_date")
        ):

            race_date_value = (
                date.fromisoformat(
                    race["race_date"]
                )
            )

            candidates.sort(
                key=lambda meeting: abs(
                    (
                        date.fromisoformat(
                            meeting[
                                "date_start"
                            ][:10]
                        )
                        -
                        race_date_value
                    ).days
                )
            )

        meeting = candidates[0]

        meeting_key = (
            meeting["meeting_key"]
        )

        # -------------------------------------------------
        # 5. Guardar relación
        # -------------------------------------------------

        (
            supabase_admin
            .table("Race")
            .update({
                "openf1_meeting_key":
                    meeting_key
            })
            .eq(
                "id",
                race["id"]
            )
            .execute()
        )

        matched.append({
            "race_id": race["id"],
            "round": race["round"],
            "race": race["name"],

            "openf1_meeting_name":
                meeting.get(
                    "meeting_name"
                ),

            "openf1_meeting_key":
                meeting_key,

            "openf1_circuit_key":
                openf1_circuit_key,
        })

    return {
        "year": year,
        "races": len(races),
        "matched_count": len(matched),
        "unmatched_count": len(unmatched),
        "matched": matched,
        "unmatched": unmatched,
    }