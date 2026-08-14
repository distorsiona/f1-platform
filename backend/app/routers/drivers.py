from typing import Optional

from fastapi import (
    APIRouter,
    HTTPException,
    Query,
)

from app.db.supabase import supabase

from app.services.driver_sync import (
    sync_drivers_jolpica
    as sync_drivers_jolpica_service,

    sync_drivers_openf1
    as sync_drivers_openf1_service,

    sync_driver_seasons
    as sync_driver_seasons_service,

    sync_driver_standings
    as sync_driver_standings_service,
)


router = APIRouter(
    prefix="/api/drivers",
    tags=["Drivers"],
)


# =========================================================
# GET DRIVERS
# Búsqueda + filtros + paginación
# =========================================================

@router.get("")
def get_all_drivers(
    search: Optional[str] = Query(
        default=None,
        description=(
            "Buscar por nombre, apellido, "
            "nombre completo o código"
        ),
    ),
    active_only: bool = Query(
        default=False,
        description=(
            "Mostrar solo pilotos "
            "marcados como activos"
        ),
    ),
    limit: int = Query(
        default=50,
        ge=1,
        le=200,
    ),
    offset: int = Query(
        default=0,
        ge=0,
    ),
):

    query = (
        supabase
        .table("Driver")
        .select(
            """
            id,
            jolpica_id,
            given_name,
            family_name,
            full_name,
            code,
            permanent_number,
            nationality,
            country_code,
            date_of_birth,
            url,
            is_active,
            openf1_driver_number
            """,
            count="exact",
        )
    )

    if active_only:
        query = query.eq(
            "is_active",
            True,
        )

    if search:

        clean_search = (
            search.strip()
        )

        if clean_search:

            query = query.or_(
                ",".join([
                    (
                        "full_name.ilike."
                        f"%{clean_search}%"
                    ),
                    (
                        "given_name.ilike."
                        f"%{clean_search}%"
                    ),
                    (
                        "family_name.ilike."
                        f"%{clean_search}%"
                    ),
                    (
                        "code.ilike."
                        f"%{clean_search}%"
                    ),
                ])
            )

    response = (
        query
        .order("family_name")
        .range(
            offset,
            offset + limit - 1,
        )
        .execute()
    )

    return {
        "total":
            response.count or 0,

        "count":
            len(response.data),

        "limit":
            limit,

        "offset":
            offset,

        "drivers":
            response.data,
    }


# =========================================================
# SYNC ENDPOINTS
# La lógica real vive en services/driver_sync.py
# =========================================================

@router.post("/sync/jolpica")
def sync_drivers_jolpica_endpoint():
    return sync_drivers_jolpica_service()


@router.post("/sync/openf1")
def sync_drivers_openf1_endpoint():
    return sync_drivers_openf1_service()


@router.post("/sync/seasons/{year}")
def sync_driver_seasons_endpoint(
    year: int,
):
    return sync_driver_seasons_service(
        year
    )


@router.post("/sync/standings/{year}")
def sync_driver_standings_endpoint(
    year: int,
):
    return sync_driver_standings_service(
        year
    )


# =========================================================
# GET DRIVER RACES
# Ruta específica antes de /{driver_id}
# =========================================================

@router.get("/{driver_id}/races")
def get_driver_races(
    driver_id: str,
):

    # -----------------------------------------------------
    # 1. Driver
    # -----------------------------------------------------

    driver_response = (
        supabase
        .table("Driver")
        .select(
            """
            id,
            full_name,
            code
            """
        )
        .eq(
            "id",
            driver_id
        )
        .limit(1)
        .execute()
    )

    if not driver_response.data:
        raise HTTPException(
            status_code=404,
            detail="Driver not found",
        )

    driver = (
        driver_response.data[0]
    )

    # -----------------------------------------------------
    # 2. Results
    # -----------------------------------------------------

    results_response = (
        supabase
        .table("Race_Result")
        .select(
            """
            race_id,
            constructor_id,
            driver_number,
            grid_position,
            finish_position,
            finish_position_text,
            points,
            laps_completed,
            status,
            fastest_lap_rank,
            fastest_lap_number,
            average_speed,
            positions_gained,
            is_winner,
            is_podium,
            is_dnf,
            is_dns,
            is_dsq
            """
        )
        .eq(
            "driver_id",
            driver_id
        )
        .execute()
    )

    results = (
        results_response.data
    )

    if not results:
        return {
            "driver": driver,
            "total_races": 0,
            "races": [],
        }

    # -----------------------------------------------------
    # 3. Race map
    # -----------------------------------------------------

    race_ids = list({
        result["race_id"]
        for result in results
        if result.get("race_id")
    })

    races_response = (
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
            status
            """
        )
        .in_(
            "id",
            race_ids
        )
        .execute()
    )

    races_data = (
        races_response.data
    )

    race_map = {
        race["id"]: race
        for race in races_data
    }

    # -----------------------------------------------------
    # 4. Seasons
    # -----------------------------------------------------

    season_ids = list({
        race["season_id"]
        for race in races_data
        if race.get(
            "season_id"
        )
    })

    season_map = {}

    if season_ids:

        seasons_response = (
            supabase
            .table("Season")
            .select("id,year")
            .in_(
                "id",
                season_ids
            )
            .execute()
        )

        season_map = {
            season["id"]:
                season["year"]
            for season
            in seasons_response.data
        }

    # -----------------------------------------------------
    # 5. Constructors
    # -----------------------------------------------------

    constructor_ids = list({
        result["constructor_id"]
        for result in results
        if result.get(
            "constructor_id"
        )
    })

    constructor_map = {}

    if constructor_ids:

        constructors_response = (
            supabase
            .table("Constructor")
            .select(
                """
                id,
                name,
                short_name
                """
            )
            .in_(
                "id",
                constructor_ids
            )
            .execute()
        )

        constructor_map = {
            constructor["id"]:
                constructor
            for constructor
            in constructors_response.data
        }

    # -----------------------------------------------------
    # 6. Circuits
    # -----------------------------------------------------

    circuit_ids = list({
        race["circuit_id"]
        for race in races_data
        if race.get(
            "circuit_id"
        )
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
                locality,
                country
                """
            )
            .in_(
                "id",
                circuit_ids
            )
            .execute()
        )

        circuit_map = {
            circuit["id"]:
                circuit
            for circuit
            in circuits_response.data
        }

    # -----------------------------------------------------
    # 7. Response
    # -----------------------------------------------------

    races = []

    for result in results:

        race = race_map.get(
            result["race_id"]
        )

        if not race:
            continue

        races.append({
            "race_id":
                race["id"],

            "season":
                season_map.get(
                    race["season_id"]
                ),

            "round":
                race["round"],

            "race":
                race["name"],

            "race_date":
                race["race_date"],

            "race_time":
                race["race_time"],

            "race_status":
                race["status"],

            "circuit":
                circuit_map.get(
                    race["circuit_id"]
                ),

            "constructor":
                constructor_map.get(
                    result[
                        "constructor_id"
                    ]
                ),

            "result": {
                "driver_number":
                    result.get(
                        "driver_number"
                    ),

                "grid_position":
                    result.get(
                        "grid_position"
                    ),

                "finish_position":
                    result.get(
                        "finish_position"
                    ),

                "finish_position_text":
                    result.get(
                        "finish_position_text"
                    ),

                "points":
                    result.get("points"),

                "laps_completed":
                    result.get(
                        "laps_completed"
                    ),

                "status":
                    result.get("status"),

                "positions_gained":
                    result.get(
                        "positions_gained"
                    ),

                "fastest_lap_rank":
                    result.get(
                        "fastest_lap_rank"
                    ),

                "fastest_lap_number":
                    result.get(
                        "fastest_lap_number"
                    ),

                "average_speed":
                    result.get(
                        "average_speed"
                    ),

                "is_winner":
                    result.get(
                        "is_winner"
                    ),

                "is_podium":
                    result.get(
                        "is_podium"
                    ),

                "is_dnf":
                    result.get(
                        "is_dnf"
                    ),

                "is_dns":
                    result.get(
                        "is_dns"
                    ),

                "is_dsq":
                    result.get(
                        "is_dsq"
                    ),
            },
        })

    races.sort(
        key=lambda item: (
            item["season"] or 0,
            item["round"] or 0,
        ),
        reverse=True,
    )

    return {
        "driver": driver,
        "total_races": len(races),
        "races": races,
    }


# =========================================================
# GET DRIVER PROFILE
# Ruta dinámica genérica al final
# =========================================================

@router.get("/{driver_id}")
def get_driver_profile(
    driver_id: str,
):

    # -----------------------------------------------------
    # 1. Driver
    # -----------------------------------------------------

    driver_response = (
        supabase
        .table("Driver")
        .select("*")
        .eq(
            "id",
            driver_id
        )
        .limit(1)
        .execute()
    )

    if not driver_response.data:
        raise HTTPException(
            status_code=404,
            detail="Driver not found",
        )

    driver = (
        driver_response.data[0]
    )

    # -----------------------------------------------------
    # 2. Career Race_Result
    # -----------------------------------------------------

    results_response = (
        supabase
        .table("Race_Result")
        .select(
            """
            points,
            is_winner,
            is_podium,
            is_dnf,
            fastest_lap_rank
            """
        )
        .eq(
            "driver_id",
            driver_id
        )
        .execute()
    )

    results = (
        results_response.data
    )

    starts = len(results)

    wins = sum(
        1
        for result in results
        if result.get("is_winner")
    )

    podiums = sum(
        1
        for result in results
        if result.get("is_podium")
    )

    dnfs = sum(
        1
        for result in results
        if result.get("is_dnf")
    )

    fastest_laps = sum(
        1
        for result in results
        if (
            result.get(
                "fastest_lap_rank"
            )
            == 1
        )
    )

    race_points_recorded = sum(
        float(
            result.get("points")
            or 0
        )
        for result in results
    )

    # -----------------------------------------------------
    # 3. Driver Seasons
    # -----------------------------------------------------

    driver_seasons_response = (
        supabase
        .table("Driver_Season")
        .select("*")
        .eq(
            "driver_id",
            driver_id
        )
        .execute()
    )

    driver_seasons = (
        driver_seasons_response.data
    )

    season_ids = list({
        row["season_id"]
        for row in driver_seasons
        if row.get(
            "season_id"
        )
    })

    constructor_ids = list({
        row["constructor_id"]
        for row in driver_seasons
        if row.get(
            "constructor_id"
        )
    })

    season_map = {}

    if season_ids:

        season_response = (
            supabase
            .table("Season")
            .select("id,year")
            .in_(
                "id",
                season_ids
            )
            .execute()
        )

        season_map = {
            season["id"]:
                season
            for season
            in season_response.data
        }

    constructor_map = {}

    if constructor_ids:

        constructor_response = (
            supabase
            .table("Constructor")
            .select(
                """
                id,
                name,
                short_name,
                nationality
                """
            )
            .in_(
                "id",
                constructor_ids
            )
            .execute()
        )

        constructor_map = {
            constructor["id"]:
                constructor
            for constructor
            in constructor_response.data
        }

    seasons = []

    for row in driver_seasons:

        seasons.append({
            "season":
                season_map.get(
                    row["season_id"]
                ),

            "constructor":
                constructor_map.get(
                    row[
                        "constructor_id"
                    ]
                ),

            "stats": {
                "starts":
                    row.get("starts"),

                "wins":
                    row.get("wins"),

                "podiums":
                    row.get("podiums"),

                "poles":
                    row.get("poles"),

                "fastest_laps":
                    row.get(
                        "fastest_laps"
                    ),

                "dnfs":
                    row.get("dnfs"),

                "points":
                    row.get("points"),

                "championship_position":
                    row.get(
                        "championship_position"
                    ),

                "average_grid_position":
                    row.get(
                        "average_grid_position"
                    ),

                "average_finish_position":
                    row.get(
                        "average_finish_position"
                    ),
            },
        })

    seasons.sort(
        key=lambda item: (
            item["season"]["year"]
            if item["season"]
            else 0
        ),
        reverse=True,
    )

    positions = [
        item["stats"][
            "championship_position"
        ]
        for item in seasons
        if item["stats"][
            "championship_position"
        ] is not None
    ]

    best_championship_position = (
        min(positions)
        if positions
        else None
    )

    return {
        "driver": driver,

        "career": {
            "starts":
                starts,

            "wins":
                wins,

            "podiums":
                podiums,

            "fastest_laps":
                fastest_laps,

            "dnfs":
                dnfs,

            "race_points_recorded":
                race_points_recorded,

            "best_championship_position":
                best_championship_position,
        },

        "seasons":
            seasons,
    }