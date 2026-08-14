from typing import Optional

from fastapi import (
    APIRouter,
    HTTPException,
    Query,
)

from app.db.supabase import supabase
from app.services.constructor_sync import (
    sync_constructors_jolpica
    as sync_constructors_jolpica_service,

    sync_constructor_seasons
    as sync_constructor_seasons_service,

    sync_constructor_standings
    as sync_constructor_standings_service,
)


router = APIRouter(
    prefix="/api/constructors",
    tags=["Constructors"],
)


# =========================================================
# GET CONSTRUCTORS
# =========================================================

@router.get("")
def get_all_constructors(
    search: Optional[str] = Query(
        default=None,
        description=(
            "Buscar constructor por nombre "
            "o nombre corto"
        ),
    ),
    active_only: bool = Query(
        default=False,
        description=(
            "Mostrar solo constructores activos"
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
        .table("Constructor")
        .select(
            """
            id,
            jolpica_id,
            name,
            short_name,
            nationality,
            country_code,
            url,
            is_active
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
                        "name.ilike."
                        f"%{clean_search}%"
                    ),
                    (
                        "short_name.ilike."
                        f"%{clean_search}%"
                    ),
                ])
            )

    response = (
        query
        .order("name")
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

        "constructors":
            response.data,
    }


# =========================================================
# SYNC ENDPOINTS
# =========================================================

@router.post("/sync/jolpica")
def sync_constructors_jolpica_endpoint():
    return (
        sync_constructors_jolpica_service()
    )


@router.post("/sync/seasons/{year}")
def sync_constructor_seasons_endpoint(
    year: int,
):
    return (
        sync_constructor_seasons_service(
            year
        )
    )


@router.post("/sync/standings/{year}")
def sync_constructor_standings_endpoint(
    year: int,
):
    return (
        sync_constructor_standings_service(
            year
        )
    )


# =========================================================
# GET CONSTRUCTOR RACES
# Specific route before /{constructor_id}
# =========================================================

@router.get("/{constructor_id}/races")
def get_constructor_races(
    constructor_id: str,
):

    # -----------------------------------------------------
    # 1. Constructor
    # -----------------------------------------------------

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
        .eq(
            "id",
            constructor_id
        )
        .limit(1)
        .execute()
    )

    if not constructor_response.data:
        raise HTTPException(
            status_code=404,
            detail="Constructor not found",
        )

    constructor = (
        constructor_response.data[0]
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
            driver_id,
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
            "constructor_id",
            constructor_id
        )
        .execute()
    )

    results = (
        results_response.data
    )

    if not results:
        return {
            "constructor":
                constructor,

            "total_races":
                0,

            "races":
                [],
        }

    # -----------------------------------------------------
    # 3. Races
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
        .in_("id", race_ids)
        .execute()
    )

    races_data = (
        races_response.data
    )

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
    # 5. Circuits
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
    # 6. Drivers
    # -----------------------------------------------------

    driver_ids = list({
        result["driver_id"]
        for result in results
        if result.get("driver_id")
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
            .in_(
                "id",
                driver_ids
            )
            .execute()
        )

        driver_map = {
            driver["id"]:
                driver
            for driver
            in drivers_response.data
        }

    # -----------------------------------------------------
    # 7. Results grouped by race
    # -----------------------------------------------------

    results_by_race = {}

    for result in results:

        race_id = result.get(
            "race_id"
        )

        if not race_id:
            continue

        results_by_race.setdefault(
            race_id,
            [],
        )

        results_by_race[
            race_id
        ].append({
            "driver":
                driver_map.get(
                    result["driver_id"]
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

    # -----------------------------------------------------
    # 8. Build response
    # -----------------------------------------------------

    races = []

    for race in races_data:

        driver_results = (
            results_by_race.get(
                race["id"],
                [],
            )
        )

        driver_results.sort(
            key=lambda item: (
                item["result"].get(
                    "finish_position"
                )
                if item[
                    "result"
                ].get(
                    "finish_position"
                ) is not None
                else 999
            )
        )

        constructor_points = sum(
            float(
                item["result"].get(
                    "points"
                )
                or 0
            )
            for item
            in driver_results
        )

        valid_finishes = [
            item["result"][
                "finish_position"
            ]
            for item
            in driver_results
            if item["result"].get(
                "finish_position"
            ) is not None
        ]

        best_finish = (
            min(valid_finishes)
            if valid_finishes
            else None
        )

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

            "summary": {
                "points":
                    constructor_points,

                "best_finish":
                    best_finish,

                "win":
                    any(
                        item["result"].get(
                            "is_winner"
                        )
                        for item
                        in driver_results
                    ),

                "podium":
                    any(
                        item["result"].get(
                            "is_podium"
                        )
                        for item
                        in driver_results
                    ),
            },

            "drivers":
                driver_results,
        })

    races.sort(
        key=lambda item: (
            item["season"] or 0,
            item["round"] or 0,
        ),
        reverse=True,
    )

    return {
        "constructor":
            constructor,

        "total_races":
            len(races),

        "races":
            races,
    }


# =========================================================
# GET CONSTRUCTOR SEASON PROFILE
# Specific route before /{constructor_id}
#
# GET /api/constructors/{constructor_id}/profile?year=2026
# =========================================================

@router.get("/{constructor_id}/profile")
def get_constructor_season_profile(
    constructor_id: str,
    year: int = Query(
        default=2026,
        ge=1950,
        le=2100,
        description="Temporada del perfil del constructor",
    ),
):

    # -----------------------------------------------------
    # 1. Constructor
    # -----------------------------------------------------

    constructor_response = (
        supabase
        .table("Constructor")
        .select(
            """
            id,
            jolpica_id,
            name,
            short_name,
            nationality,
            country_code,
            url,
            is_active
            """
        )
        .eq(
            "id",
            constructor_id,
        )
        .limit(1)
        .execute()
    )

    if not constructor_response.data:
        raise HTTPException(
            status_code=404,
            detail="Constructor not found",
        )

    constructor = constructor_response.data[0]

    # -----------------------------------------------------
    # 2. Season
    # -----------------------------------------------------

    season_response = (
        supabase
        .table("Season")
        .select(
            """
            id,
            year,
            is_current,
            is_completed
            """
        )
        .eq(
            "year",
            year,
        )
        .limit(1)
        .execute()
    )

    if not season_response.data:
        raise HTTPException(
            status_code=404,
            detail=f"Season {year} not found",
        )

    season = season_response.data[0]
    season_id = season["id"]

    # -----------------------------------------------------
    # 3. Constructor_Season
    # -----------------------------------------------------

    constructor_season_response = (
        supabase
        .table("Constructor_Season")
        .select(
            """
            id,
            constructor_id,
            season_id,
            starts,
            wins,
            podiums,
            fastest_laps,
            dnfs,
            points,
            championship_position,
            power_unit,
            chassis,
            weight,
            tyres,
            top_speed
            """
        )
        .eq(
            "constructor_id",
            constructor_id,
        )
        .eq(
            "season_id",
            season_id,
        )
        .limit(1)
        .execute()
    )

    constructor_season = (
        constructor_season_response.data[0]
        if constructor_season_response.data
        else None
    )

    # -----------------------------------------------------
    # 4. Driver_Season del constructor
    # -----------------------------------------------------

    driver_seasons_response = (
        supabase
        .table("Driver_Season")
        .select(
            """
            driver_id,
            championship_position,
            points
            """
        )
        .eq(
            "season_id",
            season_id,
        )
        .eq(
            "constructor_id",
            constructor_id,
        )
        .execute()
    )

    driver_season_rows = (
        driver_seasons_response.data
        or []
    )

    # -----------------------------------------------------
    # 5. Datos de pilotos
    # -----------------------------------------------------

    driver_ids = list({
        row["driver_id"]
        for row in driver_season_rows
        if row.get("driver_id")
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
            .in_(
                "id",
                driver_ids,
            )
            .execute()
        )

        driver_map = {
            driver["id"]: driver
            for driver in (
                drivers_response.data
                or []
            )
        }

    # -----------------------------------------------------
    # 6. Build drivers
    # -----------------------------------------------------

    drivers = []

    for row in driver_season_rows:

        driver_id = row.get("driver_id")

        if not driver_id:
            continue

        driver = driver_map.get(driver_id)

        if not driver:
            continue

        drivers.append({
            "id":
                driver.get("id"),

            "full_name":
                driver.get("full_name"),

            "code":
                driver.get("code"),

            "permanent_number":
                driver.get("permanent_number"),

            "nationality":
                driver.get("nationality"),

            "position":
                row.get(
                    "championship_position"
                ),

            "points":
                row.get("points", 0),
        })

    drivers.sort(
        key=lambda item: (
            item["position"]
            if item["position"] is not None
            else 999
        )
    )

    # -----------------------------------------------------
    # 7. Histórico Constructor_Season
    # -----------------------------------------------------

    all_constructor_seasons_response = (
        supabase
        .table("Constructor_Season")
        .select(
            """
            wins,
            podiums,
            championship_position
            """
        )
        .eq(
            "constructor_id",
            constructor_id,
        )
        .execute()
    )

    all_constructor_seasons = (
        all_constructor_seasons_response.data
        or []
    )

    total_wins = sum(
        row.get("wins") or 0
        for row in all_constructor_seasons
    )

    total_podiums = sum(
        row.get("podiums") or 0
        for row in all_constructor_seasons
    )

    constructor_titles = sum(
        1
        for row in all_constructor_seasons
        if row.get(
            "championship_position"
        ) == 1
    )

    # -----------------------------------------------------
    # 8. Títulos de pilotos con este constructor
    # -----------------------------------------------------

    driver_titles_response = (
        supabase
        .table("Driver_Season")
        .select(
            """
            id,
            driver_id,
            season_id
            """
        )
        .eq(
            "constructor_id",
            constructor_id,
        )
        .eq(
            "championship_position",
            1,
        )
        .execute()
    )

    driver_titles = len(
        driver_titles_response.data
        or []
    )

    # -----------------------------------------------------
    # 9. Standing de la temporada
    # -----------------------------------------------------

    standing = {
        "position": (
            constructor_season.get(
                "championship_position"
            )
            if constructor_season
            else None
        ),

        "points": (
            constructor_season.get(
                "points"
            )
            if constructor_season
            else 0
        ),

        "starts": (
            constructor_season.get(
                "starts"
            )
            if constructor_season
            else 0
        ),

        "wins": (
            constructor_season.get(
                "wins"
            )
            if constructor_season
            else 0
        ),

        "podiums": (
            constructor_season.get(
                "podiums"
            )
            if constructor_season
            else 0
        ),

        "fastest_laps": (
            constructor_season.get(
                "fastest_laps"
            )
            if constructor_season
            else 0
        ),

        "dnfs": (
            constructor_season.get(
                "dnfs"
            )
            if constructor_season
            else 0
        ),
    }

    # -----------------------------------------------------
    # 10. Datos técnicos de la temporada
    # -----------------------------------------------------

    technical = {
        "power_unit": (
            constructor_season.get(
                "power_unit"
            )
            if constructor_season
            else None
        ),

        "chassis": (
            constructor_season.get(
                "chassis"
            )
            if constructor_season
            else None
        ),

        "weight": (
            constructor_season.get(
                "weight"
            )
            if constructor_season
            else None
        ),

        "tyres": (
            constructor_season.get(
                "tyres"
            )
            if constructor_season
            else None
        ),

        "top_speed": (
            constructor_season.get(
                "top_speed"
            )
            if constructor_season
            else None
        ),
    }

    # -----------------------------------------------------
    # 11. Response
    # -----------------------------------------------------

    return {
        "constructor":
            constructor,

        "season":
            season,

        "standing":
            standing,

        "drivers":
            drivers,

        "legacy": {
            "constructor_titles":
                constructor_titles,

            "driver_titles":
                driver_titles,

            "grand_prix_wins":
                total_wins,

            "podiums":
                total_podiums,
        },

        "technical":
            technical,
    }
# =========================================================
# GET CONSTRUCTOR PROFILE
# Dynamic generic route at end
# =========================================================

@router.get("/{constructor_id}")
def get_constructor_profile(
    constructor_id: str,
):

    # -----------------------------------------------------
    # 1. Constructor
    # -----------------------------------------------------

    constructor_response = (
        supabase
        .table("Constructor")
        .select("*")
        .eq(
            "id",
            constructor_id
        )
        .limit(1)
        .execute()
    )

    if not constructor_response.data:
        raise HTTPException(
            status_code=404,
            detail="Constructor not found",
        )

    constructor = (
        constructor_response.data[0]
    )

    # -----------------------------------------------------
    # 2. Constructor seasons
    # -----------------------------------------------------

    constructor_seasons_response = (
        supabase
        .table("Constructor_Season")
        .select("*")
        .eq(
            "constructor_id",
            constructor_id
        )
        .execute()
    )

    constructor_seasons = (
        constructor_seasons_response.data
    )

    if not constructor_seasons:

        return {
            "constructor":
                constructor,

            "career": {
                "wins": 0,
                "podiums": 0,
                "fastest_laps": 0,
                "championships": 0,
                "best_championship_position":
                    None,
            },

            "seasons":
                [],
        }

    # -----------------------------------------------------
    # 3. Seasons bulk
    # -----------------------------------------------------

    season_ids = list({
        row["season_id"]
        for row
        in constructor_seasons
        if row.get("season_id")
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
                season
            for season
            in seasons_response.data
        }

    # -----------------------------------------------------
    # 4. Driver_Season bulk
    # -----------------------------------------------------

    driver_seasons_response = (
        supabase
        .table("Driver_Season")
        .select(
            """
            season_id,
            driver_id
            """
        )
        .eq(
            "constructor_id",
            constructor_id
        )
        .in_(
            "season_id",
            season_ids
        )
        .execute()
    )

    driver_seasons = (
        driver_seasons_response.data
    )

    driver_ids = list({
        row["driver_id"]
        for row
        in driver_seasons
        if row.get("driver_id")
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
            .in_(
                "id",
                driver_ids
            )
            .execute()
        )

        driver_map = {
            driver["id"]:
                driver
            for driver
            in drivers_response.data
        }

    drivers_by_season = {}

    for row in driver_seasons:

        season_id = row[
            "season_id"
        ]

        driver = driver_map.get(
            row["driver_id"]
        )

        if not driver:
            continue

        drivers_by_season.setdefault(
            season_id,
            [],
        )

        drivers_by_season[
            season_id
        ].append(driver)

    # -----------------------------------------------------
    # 5. Build seasons
    # -----------------------------------------------------

    seasons = []

    for row in constructor_seasons:

        season_id = row[
            "season_id"
        ]

        seasons.append({
            "season":
                season_map.get(
                    season_id
                ),

            "stats": {
                "starts":
                    row.get("starts"),

                "wins":
                    row.get("wins"),

                "podiums":
                    row.get(
                        "podiums"
                    ),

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
            },

            "drivers":
                drivers_by_season.get(
                    season_id,
                    [],
                ),
        })

    seasons.sort(
        key=lambda item: (
            item["season"]["year"]
            if item["season"]
            else 0
        ),
        reverse=True,
    )

    # -----------------------------------------------------
    # 6. Career summary
    # -----------------------------------------------------

    championship_positions = [
        item["stats"][
            "championship_position"
        ]
        for item in seasons
        if item["stats"][
            "championship_position"
        ] is not None
    ]

    return {
        "constructor":
            constructor,

        "career": {
            "wins":
                sum(
                    item["stats"]["wins"]
                    or 0
                    for item in seasons
                ),

            "podiums":
                sum(
                    item["stats"][
                        "podiums"
                    ]
                    or 0
                    for item in seasons
                ),

            "fastest_laps":
                sum(
                    item["stats"][
                        "fastest_laps"
                    ]
                    or 0
                    for item in seasons
                ),

            "championships":
                sum(
                    1
                    for position
                    in championship_positions
                    if position == 1
                ),

            "best_championship_position":
                (
                    min(
                        championship_positions
                    )
                    if championship_positions
                    else None
                ),
        },

        "seasons":
            seasons,
    }