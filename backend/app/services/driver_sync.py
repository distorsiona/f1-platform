from fastapi import HTTPException

from app.db.supabase import supabase_admin
from app.services.jolpica import (
    get_drivers as get_jolpica_drivers,
    get_driver_standings,
)
from app.services.openf1 import (
    get_drivers as get_openf1_drivers,
)


# =========================================================
# SYNC DRIVERS FROM JOLPICA
# =========================================================

def sync_drivers_jolpica():

    drivers = get_jolpica_drivers()

    rows = []

    for item in drivers:

        given_name = item.get("givenName")
        family_name = item.get("familyName")

        full_name = " ".join(
            value
            for value in [given_name, family_name]
            if value
        )

        permanent_number = item.get(
            "permanentNumber"
        )

        rows.append({
            "jolpica_id":
                item.get("driverId"),

            "given_name":
                given_name,

            "family_name":
                family_name,

            "full_name":
                full_name,

            "code":
                item.get("code"),

            "permanent_number": (
                int(permanent_number)
                if permanent_number
                else None
            ),

            "nationality":
                item.get("nationality"),

            "date_of_birth":
                item.get("dateOfBirth"),

            "url":
                item.get("url"),
        })

    if not rows:
        return {
            "synced": 0,
            "data": [],
        }

    response = (
        supabase_admin
        .table("Driver")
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
# SYNC DRIVERS WITH OPENF1
# =========================================================

def sync_drivers_openf1():

    openf1_drivers = (
        get_openf1_drivers()
    )

    existing_response = (
        supabase_admin
        .table("Driver")
        .select(
            """
            id,
            code,
            given_name,
            family_name
            """
        )
        .execute()
    )

    existing_drivers = (
        existing_response.data
    )

    # -----------------------------------------------------
    # Maps para evitar recorrer todos los drivers
    # en cada iteración
    # -----------------------------------------------------

    code_map = {
        driver["code"].strip().upper():
            driver
        for driver in existing_drivers
        if driver.get("code")
    }

    name_map = {
        (
            (
                driver.get("given_name")
                or ""
            ).strip().lower(),
            (
                driver.get("family_name")
                or ""
            ).strip().lower(),
        ):
            driver
        for driver in existing_drivers
        if (
            driver.get("given_name")
            and driver.get("family_name")
        )
    }

    matched = []
    unmatched = []

    for openf1_driver in openf1_drivers:

        acronym = (
            openf1_driver.get(
                "name_acronym"
            )
        )

        first_name = (
            openf1_driver.get(
                "first_name"
            )
        )

        last_name = (
            openf1_driver.get(
                "last_name"
            )
        )

        driver_number = (
            openf1_driver.get(
                "driver_number"
            )
        )

        match = None

        # -------------------------------------------------
        # 1. Match por código
        # -------------------------------------------------

        if acronym:
            match = code_map.get(
                acronym.strip().upper()
            )

        # -------------------------------------------------
        # 2. Fallback nombre + apellido
        # -------------------------------------------------

        if (
            not match
            and first_name
            and last_name
        ):
            match = name_map.get(
                (
                    first_name
                    .strip()
                    .lower(),

                    last_name
                    .strip()
                    .lower(),
                )
            )

        if not match:

            unmatched.append({
                "driver_number":
                    driver_number,

                "name_acronym":
                    acronym,

                "first_name":
                    first_name,

                "last_name":
                    last_name,
            })

            continue

        (
            supabase_admin
            .table("Driver")
            .update({
                "openf1_driver_number":
                    driver_number,

                "is_active":
                    True,
            })
            .eq(
                "id",
                match["id"]
            )
            .execute()
        )

        matched.append({
            "driver_id":
                match["id"],

            "driver_number":
                driver_number,

            "code":
                acronym,
        })

    return {
        "openf1_total":
            len(openf1_drivers),

        "matched_count":
            len(matched),

        "unmatched_count":
            len(unmatched),

        "matched":
            matched,

        "unmatched":
            unmatched,
    }


# =========================================================
# BUILD DRIVER_SEASON STATS FROM RACE_RESULT
# =========================================================

def sync_driver_seasons(year: int):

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

    season_id = (
        season_response.data[0]["id"]
    )

    # -----------------------------------------------------
    # 2. Races
    # -----------------------------------------------------

    races_response = (
        supabase_admin
        .table("Race")
        .select("id")
        .eq(
            "season_id",
            season_id
        )
        .execute()
    )

    race_ids = [
        race["id"]
        for race
        in races_response.data
    ]

    if not race_ids:
        raise HTTPException(
            status_code=404,
            detail=(
                f"No hay carreras "
                f"cargadas para {year}"
            ),
        )

    # -----------------------------------------------------
    # 3. Race Results
    # -----------------------------------------------------

    results_response = (
        supabase_admin
        .table("Race_Result")
        .select(
            """
            race_id,
            driver_id,
            constructor_id,
            grid_position,
            finish_position,
            fastest_lap_rank,
            is_winner,
            is_podium,
            is_dnf
            """
        )
        .in_(
            "race_id",
            race_ids
        )
        .execute()
    )

    results = (
        results_response.data
    )

    if not results:
        return {
            "year": year,
            "driver_seasons_synced": 0,
            "rows": [],
        }

    # -----------------------------------------------------
    # 4. Agrupar Driver + Constructor
    # -----------------------------------------------------

    grouped = {}

    for result in results:

        driver_id = (
            result.get("driver_id")
        )

        constructor_id = (
            result.get(
                "constructor_id"
            )
        )

        if (
            not driver_id
            or not constructor_id
        ):
            continue

        key = (
            driver_id,
            constructor_id,
        )

        if key not in grouped:

            grouped[key] = {
                "season_id":
                    season_id,

                "driver_id":
                    driver_id,

                "constructor_id":
                    constructor_id,

                "starts":
                    0,

                "wins":
                    0,

                "podiums":
                    0,

                "fastest_laps":
                    0,

                "dnfs":
                    0,

                "_grid_positions":
                    [],

                "_finish_positions":
                    [],
            }

        data = grouped[key]

        data["starts"] += 1

        if result.get("is_winner"):
            data["wins"] += 1

        if result.get("is_podium"):
            data["podiums"] += 1

        if (
            result.get(
                "fastest_lap_rank"
            )
            == 1
        ):
            data["fastest_laps"] += 1

        if result.get("is_dnf"):
            data["dnfs"] += 1

        grid_position = (
            result.get(
                "grid_position"
            )
        )

        finish_position = (
            result.get(
                "finish_position"
            )
        )

        if grid_position is not None:
            data[
                "_grid_positions"
            ].append(
                grid_position
            )

        if finish_position is not None:
            data[
                "_finish_positions"
            ].append(
                finish_position
            )

    # -----------------------------------------------------
    # 5. Preparar rows
    # -----------------------------------------------------

    rows = []

    for data in grouped.values():

        grid_positions = (
            data.pop(
                "_grid_positions"
            )
        )

        finish_positions = (
            data.pop(
                "_finish_positions"
            )
        )

        data[
            "average_grid_position"
        ] = (
            round(
                sum(grid_positions)
                / len(grid_positions),
                2,
            )
            if grid_positions
            else None
        )

        data[
            "average_finish_position"
        ] = (
            round(
                sum(finish_positions)
                / len(finish_positions),
                2,
            )
            if finish_positions
            else None
        )

        # Por ahora todavía no estamos
        # sincronizando qualifying.
        data["poles"] = 0

        rows.append(data)

    # -----------------------------------------------------
    # 6. Upsert
    # -----------------------------------------------------

    if rows:
        (
            supabase_admin
            .table("Driver_Season")
            .upsert(
                rows,
                on_conflict=(
                    "season_id,"
                    "driver_id,"
                    "constructor_id"
                ),
            )
            .execute()
        )

    return {
        "year":
            year,

        "driver_seasons_synced":
            len(rows),

        "rows":
            rows,
    }


# =========================================================
# OFFICIAL DRIVER STANDINGS FROM JOLPICA
# =========================================================

def sync_driver_standings(year: int):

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

    season_id = (
        season_response.data[0]["id"]
    )

    # -----------------------------------------------------
    # 2. Standings Jolpica
    # -----------------------------------------------------

    standings = (
        get_driver_standings(year)
    )

    if not standings:
        raise HTTPException(
            status_code=404,
            detail=(
                f"No hay standings "
                f"para {year}"
            ),
        )

    # -----------------------------------------------------
    # 3. Driver map
    # -----------------------------------------------------

    drivers_response = (
        supabase_admin
        .table("Driver")
        .select(
            "id,jolpica_id"
        )
        .execute()
    )

    driver_map = {
        driver["jolpica_id"]:
            driver["id"]
        for driver
        in drivers_response.data
        if driver.get(
            "jolpica_id"
        )
    }

    # -----------------------------------------------------
    # 4. Constructor map
    # -----------------------------------------------------

    constructors_response = (
        supabase_admin
        .table("Constructor")
        .select(
            "id,jolpica_id"
        )
        .execute()
    )

    constructor_map = {
        constructor["jolpica_id"]:
            constructor["id"]
        for constructor
        in constructors_response.data
        if constructor.get(
            "jolpica_id"
        )
    }

    # -----------------------------------------------------
    # 5. Driver_Season existentes
    # Evitamos una query por piloto
    # -----------------------------------------------------

    existing_response = (
        supabase_admin
        .table("Driver_Season")
        .select(
            """
            id,
            driver_id,
            constructor_id
            """
        )
        .eq(
            "season_id",
            season_id
        )
        .execute()
    )

    driver_season_map = {
        (
            row["driver_id"],
            row["constructor_id"],
        ):
            row["id"]
        for row
        in existing_response.data
    }

    updated = []
    unmatched = []

    # -----------------------------------------------------
    # 6. Aplicar standings oficiales
    # -----------------------------------------------------

    for standing in standings:

        driver_data = (
            standing.get(
                "Driver",
                {},
            )
        )

        constructors = (
            standing.get(
                "Constructors",
                [],
            )
        )

        jolpica_driver_id = (
            driver_data.get(
                "driverId"
            )
        )

        driver_id = (
            driver_map.get(
                jolpica_driver_id
            )
        )

        if not driver_id:

            unmatched.append({
                "driver":
                    jolpica_driver_id,

                "reason":
                    "Driver not found",
            })

            continue

        position = (
            standing.get(
                "position"
            )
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

        for constructor_data in constructors:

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
                    "driver":
                        jolpica_driver_id,

                    "constructor":
                        jolpica_constructor_id,

                    "reason":
                        "Constructor not found",
                })

                continue

            driver_season_id = (
                driver_season_map.get(
                    (
                        driver_id,
                        constructor_id,
                    )
                )
            )

            if not driver_season_id:

                unmatched.append({
                    "driver":
                        jolpica_driver_id,

                    "constructor":
                        jolpica_constructor_id,

                    "reason":
                        "Driver_Season not found",
                })

                continue

            (
                supabase_admin
                .table("Driver_Season")
                .update({
                    "championship_position":
                        championship_position,

                    "points":
                        official_points,
                })
                .eq(
                    "id",
                    driver_season_id
                )
                .execute()
            )

            updated.append({
                "driver":
                    jolpica_driver_id,

                "constructor":
                    jolpica_constructor_id,

                "championship_position":
                    championship_position,

                "points":
                    official_points,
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