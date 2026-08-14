from fastapi import HTTPException

from app.db.supabase import supabase_admin
from app.services.jolpica import (
    get_constructors,
    get_constructor_standings,
)


# =========================================================
# SYNC CONSTRUCTORS FROM JOLPICA
# =========================================================

def sync_constructors_jolpica():

    constructors = get_constructors()

    rows = [
        {
            "jolpica_id": item.get("constructorId"),
            "name": item.get("name"),
            "nationality": item.get("nationality"),
            "url": item.get("url"),
        }
        for item in constructors
    ]

    if not rows:
        return {
            "synced": 0,
            "data": [],
        }

    response = (
        supabase_admin
        .table("Constructor")
        .upsert(
            rows,
            on_conflict="jolpica_id",
        )
        .execute()
    )

    return {
        "synced": len(rows),
        "data": response.data,
    }


# =========================================================
# BUILD CONSTRUCTOR_SEASON FROM RACE_RESULT
# =========================================================

def sync_constructor_seasons(year: int):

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
        .select("id")
        .eq("season_id", season_id)
        .execute()
    )

    race_ids = [
        race["id"]
        for race in races_response.data
    ]

    if not race_ids:
        raise HTTPException(
            status_code=404,
            detail=f"No hay carreras para {year}",
        )

    # -----------------------------------------------------
    # 3. Results
    # -----------------------------------------------------

    results_response = (
        supabase_admin
        .table("Race_Result")
        .select(
            """
            race_id,
            constructor_id,
            fastest_lap_rank,
            is_winner,
            is_podium,
            is_dnf
            """
        )
        .in_("race_id", race_ids)
        .execute()
    )

    results = results_response.data

    if not results:
        return {
            "year": year,
            "constructors": 0,
            "rows": [],
        }

    # -----------------------------------------------------
    # 4. Aggregate by constructor
    # -----------------------------------------------------

    grouped = {}

    for result in results:

        constructor_id = result.get(
            "constructor_id"
        )

        if not constructor_id:
            continue

        if constructor_id not in grouped:
            grouped[constructor_id] = {
                "season_id": season_id,
                "constructor_id": constructor_id,
                "wins": 0,
                "podiums": 0,
                "fastest_laps": 0,
                "dnfs": 0,
                "_race_ids": set(),
            }

        data = grouped[constructor_id]

        data["_race_ids"].add(
            result["race_id"]
        )

        if result.get("is_winner"):
            data["wins"] += 1

        if result.get("is_podium"):
            data["podiums"] += 1

        if (
            result.get("fastest_lap_rank")
            == 1
        ):
            data["fastest_laps"] += 1

        if result.get("is_dnf"):
            data["dnfs"] += 1

    # -----------------------------------------------------
    # 5. Prepare rows
    # -----------------------------------------------------

    rows = []

    for data in grouped.values():

        race_ids_for_constructor = data.pop(
            "_race_ids"
        )

        data["starts"] = len(
            race_ids_for_constructor
        )

        rows.append(data)

    # -----------------------------------------------------
    # 6. Bulk upsert
    # -----------------------------------------------------

    if rows:
        (
            supabase_admin
            .table("Constructor_Season")
            .upsert(
                rows,
                on_conflict=(
                    "season_id,"
                    "constructor_id"
                ),
            )
            .execute()
        )

    return {
        "year": year,
        "constructors": len(rows),
        "rows": rows,
    }


# =========================================================
# OFFICIAL CONSTRUCTOR STANDINGS FROM JOLPICA
# =========================================================

def sync_constructor_standings(year: int):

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
    # 2. Jolpica standings
    # -----------------------------------------------------

    standings = get_constructor_standings(
        year
    )

    if not standings:
        raise HTTPException(
            status_code=404,
            detail=(
                "No hay constructor standings "
                f"para {year}"
            ),
        )

    # -----------------------------------------------------
    # 3. Constructor map
    # -----------------------------------------------------

    constructors_response = (
        supabase_admin
        .table("Constructor")
        .select("id,jolpica_id")
        .execute()
    )

    constructor_map = {
        constructor["jolpica_id"]:
            constructor["id"]
        for constructor
        in constructors_response.data
        if constructor.get("jolpica_id")
    }

    # -----------------------------------------------------
    # 4. Constructor_Season map
    # Avoid query per constructor
    # -----------------------------------------------------

    constructor_seasons_response = (
        supabase_admin
        .table("Constructor_Season")
        .select(
            """
            id,
            constructor_id
            """
        )
        .eq("season_id", season_id)
        .execute()
    )

    constructor_season_map = {
        row["constructor_id"]: row["id"]
        for row
        in constructor_seasons_response.data
    }

    updated = []
    unmatched = []

    # -----------------------------------------------------
    # 5. Apply standings
    # -----------------------------------------------------

    for standing in standings:

        constructor_data = standing.get(
            "Constructor",
            {},
        )

        jolpica_constructor_id = (
            constructor_data.get(
                "constructorId"
            )
        )

        constructor_id = (
            constructor_map.get(
                jolpica_constructor_id
            )
        )

        if not constructor_id:

            unmatched.append({
                "constructor":
                    jolpica_constructor_id,

                "reason":
                    "Constructor not found",
            })

            continue

        constructor_season_id = (
            constructor_season_map.get(
                constructor_id
            )
        )

        if not constructor_season_id:

            unmatched.append({
                "constructor":
                    jolpica_constructor_id,

                "reason":
                    "Constructor_Season not found",
            })

            continue

        position = standing.get(
            "position"
        )

        championship_position = (
            int(position)
            if position
            else None
        )

        official_points = float(
            standing.get(
                "points",
                0,
            )
        )

        official_wins = int(
            standing.get(
                "wins",
                0,
            )
        )

        (
            supabase_admin
            .table("Constructor_Season")
            .update({
                "championship_position":
                    championship_position,

                "points":
                    official_points,

                "wins":
                    official_wins,
            })
            .eq(
                "id",
                constructor_season_id
            )
            .execute()
        )

        updated.append({
            "constructor":
                jolpica_constructor_id,

            "championship_position":
                championship_position,

            "points":
                official_points,

            "wins":
                official_wins,
        })

    return {
        "year":
            year,

        "standings_received":
            len(standings),

        "updated_count":
            len(updated),

        "unmatched_count":
            len(unmatched),

        "updated":
            updated,

        "unmatched":
            unmatched,
    }