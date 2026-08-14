from fastapi import APIRouter, HTTPException

from app.db.supabase import supabase
from app.services.race_sync import (
    sync_races_jolpica as sync_races_jolpica_service,
    sync_race_results as sync_race_results_service,
    sync_races_openf1 as sync_races_openf1_service,
)


router = APIRouter(
    prefix="/api/races",
    tags=["Races"],
)


# =========================================================
# GET ALL RACES
# =========================================================

@router.get("")
def get_all_races():

    response = (
        supabase
        .table("Race")
        .select(
            """
            id,
            season_id,
            circuit_id,
            round,
            name,
            race_date,
            race_time,
            status,
            openf1_meeting_key
            """
        )
        .order("race_date")
        .execute()
    )

    return response.data


# =========================================================
# GET RACES BY SEASON
# =========================================================

@router.get("/season/{year}")
def get_races_by_season(year: int):

    # -----------------------------------------------------
    # 1. Season
    # -----------------------------------------------------

    season_response = (
        supabase
        .table("Season")
        .select("id")
        .eq("year", year)
        .limit(1)
        .execute()
    )

    if not season_response.data:
        raise HTTPException(
            status_code=404,
            detail=f"Season {year} not found",
        )

    season_id = season_response.data[0]["id"]

    # -----------------------------------------------------
    # 2. Races
    # -----------------------------------------------------

    races_response = (
        supabase
        .table("Race")
        .select(
            """
            id,
            round,
            name,
            race_date,
            race_time,
            status,
            circuit_id,
            openf1_meeting_key
            """
        )
        .eq("season_id", season_id)
        .order("round")
        .execute()
    )

    races = races_response.data

    if not races:
        return []

    # -----------------------------------------------------
    # 3. Circuits
    # -----------------------------------------------------

    circuit_ids = list({
        race["circuit_id"]
        for race in races
        if race.get("circuit_id")
    })

    circuit_map = {}

    if circuit_ids:
        circuits_response = (
            supabase
            .table("Circuit")
            .select(
                """
                id,
                name,
                country,
                locality
                """
            )
            .in_("id", circuit_ids)
            .execute()
        )

        circuit_map = {
            circuit["id"]: circuit
            for circuit in circuits_response.data
        }

    # -----------------------------------------------------
    # 4. Winners
    # -----------------------------------------------------

    race_ids = [
        race["id"]
        for race in races
    ]

    winners_response = (
        supabase
        .table("Race_Result")
        .select(
            """
            race_id,
            driver_id,
            constructor_id
            """
        )
        .in_("race_id", race_ids)
        .eq("is_winner", True)
        .execute()
    )

    winners = winners_response.data

    driver_ids = list({
        winner["driver_id"]
        for winner in winners
        if winner.get("driver_id")
    })

    constructor_ids = list({
        winner["constructor_id"]
        for winner in winners
        if winner.get("constructor_id")
    })

    driver_map = {}

    if driver_ids:
        drivers_response = (
            supabase
            .table("Driver")
            .select(
                """
                id,
                full_name,
                code
                """
            )
            .in_("id", driver_ids)
            .execute()
        )

        driver_map = {
            driver["id"]: driver
            for driver in drivers_response.data
        }

    constructor_map = {}

    if constructor_ids:
        constructors_response = (
            supabase
            .table("Constructor")
            .select(
                """
                id,
                name
                """
            )
            .in_("id", constructor_ids)
            .execute()
        )

        constructor_map = {
            constructor["id"]: constructor
            for constructor in constructors_response.data
        }

    winner_map = {
        winner["race_id"]: {
            "driver": driver_map.get(
                winner["driver_id"]
            ),
            "constructor": constructor_map.get(
                winner["constructor_id"]
            ),
        }
        for winner in winners
    }

    # -----------------------------------------------------
    # 5. Respuesta
    # -----------------------------------------------------

    return [
        {
            "id": race["id"],
            "round": race["round"],
            "name": race["name"],
            "race_date": race["race_date"],
            "race_time": race["race_time"],
            "status": race["status"],
            "openf1_meeting_key":
                race.get("openf1_meeting_key"),

            "circuit":
                circuit_map.get(
                    race["circuit_id"]
                ),

            "winner":
                winner_map.get(
                    race["id"]
                ),
        }
        for race in races
    ]


# =========================================================
# SYNC ENDPOINTS
# La lógica real vive en app/services/race_sync.py
# =========================================================

@router.post("/sync/jolpica/{year}")
def sync_races_jolpica_endpoint(year: int):
    return sync_races_jolpica_service(year)


@router.post("/sync/results/{year}")
def sync_race_results_endpoint(year: int):
    return sync_race_results_service(year)


@router.post("/sync/openf1/{year}")
def sync_races_openf1_endpoint(year: int):
    return sync_races_openf1_service(year)


# =========================================================
# GET RACE DETAIL
# Ruta dinámica al final
# =========================================================

@router.get("/{race_id}")
def get_race_detail(race_id: str):

    # -----------------------------------------------------
    # 1. Race
    # -----------------------------------------------------

    race_response = (
        supabase
        .table("Race")
        .select("*")
        .eq("id", race_id)
        .limit(1)
        .execute()
    )

    if not race_response.data:
        raise HTTPException(
            status_code=404,
            detail="Race not found",
        )

    race = race_response.data[0]

    # -----------------------------------------------------
    # 2. Circuit
    # -----------------------------------------------------

    circuit = None

    if race.get("circuit_id"):

        circuit_response = (
            supabase
            .table("Circuit")
            .select("*")
            .eq(
                "id",
                race["circuit_id"],
            )
            .limit(1)
            .execute()
        )

        if circuit_response.data:
            circuit = circuit_response.data[0]

    # -----------------------------------------------------
    # 3. Results
    # -----------------------------------------------------

    results_response = (
        supabase
        .table("Race_Result")
        .select("*")
        .eq("race_id", race_id)
        .execute()
    )

    raw_results = results_response.data

    if not raw_results:
        return {
            "race": race,
            "circuit": circuit,
            "podium": [],
            "fastest_lap": None,
            "results": [],
        }

    # -----------------------------------------------------
    # 4. Drivers y Constructors
    # -----------------------------------------------------

    driver_ids = list({
        result["driver_id"]
        for result in raw_results
        if result.get("driver_id")
    })

    constructor_ids = list({
        result["constructor_id"]
        for result in raw_results
        if result.get("constructor_id")
    })

    driver_map = {}

    if driver_ids:

        drivers_response = (
            supabase
            .table("Driver")
            .select(
                """
                id,
                full_name,
                code,
                permanent_number,
                nationality
                """
            )
            .in_("id", driver_ids)
            .execute()
        )

        driver_map = {
            driver["id"]: driver
            for driver in drivers_response.data
        }

    constructor_map = {}

    if constructor_ids:

        constructors_response = (
            supabase
            .table("Constructor")
            .select(
                """
                id,
                name,
                nationality
                """
            )
            .in_("id", constructor_ids)
            .execute()
        )

        constructor_map = {
            constructor["id"]: constructor
            for constructor in constructors_response.data
        }

    # -----------------------------------------------------
    # 5. Enriquecer resultados
    # -----------------------------------------------------

    results = []

    for result in raw_results:

        results.append({
            **result,

            "driver":
                driver_map.get(
                    result["driver_id"]
                ),

            "constructor":
                constructor_map.get(
                    result["constructor_id"]
                ),
        })

    # Orden seguro.
    # Los finish_position None quedan al final.
    results.sort(
        key=lambda result: (
            result.get("finish_position")
            if result.get("finish_position") is not None
            else 999
        )
    )

    podium = [
        result
        for result in results
        if result.get("finish_position")
        in (1, 2, 3)
    ]

    fastest_lap = next(
        (
            result
            for result in results
            if result.get(
                "fastest_lap_rank"
            ) == 1
        ),
        None,
    )

    # -----------------------------------------------------
    # 6. Respuesta
    # -----------------------------------------------------

    return {
        "race": race,
        "circuit": circuit,
        "podium": podium,
        "fastest_lap": fastest_lap,
        "results": results,
    }