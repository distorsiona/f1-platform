from datetime import date


from app.db.supabase import supabase, supabase_admin
from app.services.jolpica import get_seasons

from fastapi import APIRouter, HTTPException


router = APIRouter(
    prefix="/api/seasons",
    tags=["Seasons"]
)


# GET /api/seasons
# Lee las temporadas guardadas en nuestra base de datos
@router.get("")
def get_all_seasons():
    response = (
        supabase
        .table("Season")
        .select("*")
        .order("year", desc=True)
        .execute()
    )

    return response.data


# POST /api/seasons/sync
# Busca las temporadas en Jolpica y las guarda en Supabase
@router.post("/sync")
def sync_seasons():
    jolpica_seasons = get_seasons()

    current_year = date.today().year

    rows = []

    for item in jolpica_seasons:
        year = int(item["season"])

        rows.append({
            "year": year,
            "is_current": year == current_year,
            "is_completed": year < current_year,
        })

    response = (
        supabase_admin
        .table("Season")
        .upsert(
            rows,
            on_conflict="year"
        )
        .execute()
    )

    return {
        "synced": len(rows),
        "data": response.data,
    }

@router.get("/current")
def get_current_season():

    current_year = date.today().year

    # Primero intentamos encontrar la temporada del año actual
    response = (
        supabase
        .table("Season")
        .select("*")
        .eq("year", current_year)
        .limit(1)
        .execute()
    )

    if response.data:
        season = response.data[0]

        return {
            "season": season,
            "is_current_year": True,
        }

    # Si todavía no tenemos cargada la temporada actual,
    # devolvemos la temporada más reciente disponible
    latest_response = (
        supabase
        .table("Season")
        .select("*")
        .order("year", desc=True)
        .limit(1)
        .execute()
    )

    if not latest_response.data:
        raise HTTPException(
            status_code=404,
            detail="No seasons found"
        )

    season = latest_response.data[0]

    return {
        "season": season,
        "is_current_year": False,
    }

@router.get("/{year}")
def get_season_detail(year: int):

    # --------------------------------------------------
    # 1. Season
    # --------------------------------------------------

    season_response = (
        supabase
        .table("Season")
        .select("*")
        .eq("year", year)
        .limit(1)
        .execute()
    )

    if not season_response.data:
        raise HTTPException(
            status_code=404,
            detail=f"Season {year} not found"
        )

    season = season_response.data[0]
    season_id = season["id"]

    # --------------------------------------------------
    # 2. Driver standings
    # --------------------------------------------------

    driver_seasons_response = (
        supabase
        .table("Driver_Season")
        .select("*")
        .eq("season_id", season_id)
        .execute()
    )

    driver_seasons = driver_seasons_response.data

    driver_ids = list({
        row["driver_id"]
        for row in driver_seasons
    })

    constructor_ids_from_drivers = list({
        row["constructor_id"]
        for row in driver_seasons
    })

    driver_map = {}

    if driver_ids:
        drivers_response = (
            supabase
            .table("Driver")
            .select(
                "id,full_name,code,permanent_number,nationality"
            )
            .in_("id", driver_ids)
            .execute()
        )

        driver_map = {
            driver["id"]: driver
            for driver in drivers_response.data
        }

    constructor_map = {}

    if constructor_ids_from_drivers:
        constructors_response = (
            supabase
            .table("Constructor")
            .select(
                "id,name,short_name,nationality"
            )
            .in_("id", constructor_ids_from_drivers)
            .execute()
        )

        constructor_map = {
            constructor["id"]: constructor
            for constructor in constructors_response.data
        }

    driver_standings = []

    for ds in driver_seasons:

        driver_standings.append({
            "position":
                ds.get("championship_position"),

            "points":
                ds.get("points"),

            "driver":
                driver_map.get(ds["driver_id"]),

            "constructor":
                constructor_map.get(
                    ds["constructor_id"]
                ),

            "stats": {
                "starts": ds.get("starts"),
                "wins": ds.get("wins"),
                "podiums": ds.get("podiums"),
                "poles": ds.get("poles"),
                "fastest_laps":
                    ds.get("fastest_laps"),
                "dnfs": ds.get("dnfs"),
                "average_grid_position":
                    ds.get("average_grid_position"),
                "average_finish_position":
                    ds.get("average_finish_position"),
            }
        })

    driver_standings.sort(
        key=lambda item: (
            item["position"]
            if item["position"] is not None
            else 999
        )
    )

    # --------------------------------------------------
    # 3. Constructor standings
    # --------------------------------------------------

    constructor_seasons_response = (
        supabase
        .table("Constructor_Season")
        .select("*")
        .eq("season_id", season_id)
        .execute()
    )

    constructor_seasons = (
        constructor_seasons_response.data
    )

    constructor_ids = list({
        row["constructor_id"]
        for row in constructor_seasons
    })

    season_constructor_map = {}

    if constructor_ids:
        constructors_response = (
            supabase
            .table("Constructor")
            .select(
                "id,name,short_name,nationality"
            )
            .in_("id", constructor_ids)
            .execute()
        )

        season_constructor_map = {
            constructor["id"]: constructor
            for constructor in constructors_response.data
        }

    constructor_standings = []

    for cs in constructor_seasons:

        constructor_standings.append({
            "position":
                cs.get("championship_position"),

            "points":
                cs.get("points"),

            "constructor":
                season_constructor_map.get(
                    cs["constructor_id"]
                ),

            "stats": {
                "starts": cs.get("starts"),
                "wins": cs.get("wins"),
                "podiums": cs.get("podiums"),
                "fastest_laps":
                    cs.get("fastest_laps"),
                "dnfs": cs.get("dnfs"),
            }
        })

    constructor_standings.sort(
        key=lambda item: (
            item["position"]
            if item["position"] is not None
            else 999
        )
    )

    # --------------------------------------------------
    # 4. Carreras
    # --------------------------------------------------

    races_response = (
        supabase
        .table("Race")
        .select(
            """
            id,
            circuit_id,
            round,
            name,
            race_date,
            race_time,
            status
            """
        )
        .eq("season_id", season_id)
        .order("round")
        .execute()
    )

    races_data = races_response.data

    circuit_ids = list({
        race["circuit_id"]
        for race in races_data
        if race.get("circuit_id")
    })

    circuit_map = {}

    if circuit_ids:
        circuits_response = (
            supabase
            .table("Circuit")
            .select(
                "id,name,locality,country"
            )
            .in_("id", circuit_ids)
            .execute()
        )

        circuit_map = {
            circuit["id"]: circuit
            for circuit in circuits_response.data
        }

    race_ids = [
        race["id"]
        for race in races_data
    ]

    winners_map = {}

    if race_ids:
        winners_response = (
            supabase
            .table("Race_Result")
            .select(
                "race_id,driver_id,constructor_id"
            )
            .in_("race_id", race_ids)
            .eq("is_winner", True)
            .execute()
        )

        winner_driver_ids = list({
            row["driver_id"]
            for row in winners_response.data
        })

        winner_constructor_ids = list({
            row["constructor_id"]
            for row in winners_response.data
        })

        winner_driver_map = {}

        if winner_driver_ids:
            drivers_response = (
                supabase
                .table("Driver")
                .select("id,full_name,code")
                .in_("id", winner_driver_ids)
                .execute()
            )

            winner_driver_map = {
                driver["id"]: driver
                for driver in drivers_response.data
            }

        winner_constructor_map = {}

        if winner_constructor_ids:
            constructors_response = (
                supabase
                .table("Constructor")
                .select("id,name")
                .in_("id", winner_constructor_ids)
                .execute()
            )

            winner_constructor_map = {
                constructor["id"]: constructor
                for constructor in constructors_response.data
            }

        for winner in winners_response.data:

            winners_map[winner["race_id"]] = {
                "driver":
                    winner_driver_map.get(
                        winner["driver_id"]
                    ),

                "constructor":
                    winner_constructor_map.get(
                        winner["constructor_id"]
                    ),
            }

    races = []

    for race in races_data:

        races.append({
            "id": race["id"],
            "round": race["round"],
            "name": race["name"],
            "race_date": race["race_date"],
            "race_time": race["race_time"],
            "status": race["status"],

            "circuit":
                circuit_map.get(
                    race["circuit_id"]
                ),

            "winner":
                winners_map.get(
                    race["id"]
                ),
        })

    # --------------------------------------------------
    # 5. Campeones
    # --------------------------------------------------

    driver_champion = (
        driver_standings[0]
        if driver_standings
        and driver_standings[0]["position"] == 1
        else None
    )

    constructor_champion = (
        constructor_standings[0]
        if constructor_standings
        and constructor_standings[0]["position"] == 1
        else None
    )

    # --------------------------------------------------
    # 6. Respuesta
    # --------------------------------------------------

    return {
        "season": season,

        "champions": {
            "driver": driver_champion,
            "constructor": constructor_champion,
        },

        "driver_standings": driver_standings,

        "constructor_standings":
            constructor_standings,

        "races": races,
    }