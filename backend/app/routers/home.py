from datetime import date

from fastapi import APIRouter, HTTPException

from app.db.supabase import supabase


router = APIRouter(
    prefix="/api/home",
    tags=["Home"],
)


@router.get("")
def get_home():

    today = date.today()

    # ==================================================
    # 1. TEMPORADA ACTUAL
    # ==================================================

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
        .eq("year", today.year)
        .limit(1)
        .execute()
    )

    if not season_response.data:
        raise HTTPException(
            status_code=404,
            detail="Current season not found",
        )

    season = season_response.data[0]
    season_id = season["id"]

    # ==================================================
    # 2. CARRERAS DE LA TEMPORADA
    # ==================================================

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
            circuit_id
            """
        )
        .eq("season_id", season_id)
        .order("round")
        .execute()
    )

    races = races_response.data

    # ==================================================
    # 3. PRÓXIMA Y ÚLTIMA CARRERA
    # ==================================================

    future_races = []
    past_races = []

    for race in races:

        race_date_str = race.get("race_date")

        if not race_date_str:
            continue

        race_date_value = date.fromisoformat(
            race_date_str
        )

        if race_date_value >= today:
            future_races.append(race)
        else:
            past_races.append(race)

    next_race = None
    last_race = None

    if future_races:

        future_races.sort(
            key=lambda item:
                item["race_date"]
        )

        next_race = future_races[0]

    if past_races:

        past_races.sort(
            key=lambda item:
                item["race_date"],
            reverse=True,
        )

        last_race = past_races[0]

    # ==================================================
    # 4. CIRCUITOS PARA HOME
    # ==================================================

    relevant_circuit_ids = list({
        race["circuit_id"]
        for race in [
            next_race,
            last_race,
        ]
        if (
            race
            and race.get("circuit_id")
        )
    })

    circuit_map = {}

    if relevant_circuit_ids:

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
                relevant_circuit_ids
            )
            .execute()
        )

        circuit_map = {
            circuit["id"]: circuit
            for circuit
            in circuits_response.data
        }

    # ==================================================
    # 5. GANADOR DE LA ÚLTIMA CARRERA
    # ==================================================

    last_race_winner = None

    if last_race:

        winner_response = (
            supabase
            .table("Race_Result")
            .select(
                """
                driver_id,
                constructor_id
                """
            )
            .eq(
                "race_id",
                last_race["id"]
            )
            .eq(
                "is_winner",
                True
            )
            .limit(1)
            .execute()
        )

        if winner_response.data:

            winner = (
                winner_response.data[0]
            )

            driver_response = (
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
                .eq(
                    "id",
                    winner["driver_id"]
                )
                .limit(1)
                .execute()
            )

            constructor_response = (
                supabase
                .table("Constructor")
                .select(
                    """
                    id,
                    name,
                    nationality
                    """
                )
                .eq(
                    "id",
                    winner["constructor_id"]
                )
                .limit(1)
                .execute()
            )

            last_race_winner = {
                "driver": (
                    driver_response.data[0]
                    if driver_response.data
                    else None
                ),
                "constructor": (
                    constructor_response.data[0]
                    if constructor_response.data
                    else None
                ),
            }

    # ==================================================
    # 6. DRIVER STANDINGS
    # ==================================================

    driver_standings_response = (
        supabase
        .table("Driver_Season")
        .select(
            """
            driver_id,
            constructor_id,
            championship_position,
            points
            """
        )
        .eq(
            "season_id",
            season_id
        )
        .not_.is_(
            "championship_position",
            "null"
        )
        .order(
            "championship_position"
        )
        .execute()
    )

    driver_standing_rows = (
        driver_standings_response.data
    )

    # --------------------------------------------------
    # Drivers necesarios
    # --------------------------------------------------

    standing_driver_ids = list({
        row["driver_id"]
        for row
        in driver_standing_rows
        if row.get("driver_id")
    })

    driver_map = {}

    if standing_driver_ids:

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
                standing_driver_ids
            )
            .execute()
        )

        driver_map = {
            driver["id"]: driver
            for driver
            in drivers_response.data
        }

    # --------------------------------------------------
    # Constructors necesarios
    # --------------------------------------------------

    standing_constructor_ids = list({
        row["constructor_id"]
        for row
        in driver_standing_rows
        if row.get("constructor_id")
    })

    constructor_map = {}

    if standing_constructor_ids:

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
            .in_(
                "id",
                standing_constructor_ids
            )
            .execute()
        )

        constructor_map = {
            constructor["id"]:
                constructor
            for constructor
            in constructors_response.data
        }

    # --------------------------------------------------
    # Top 5 drivers únicos
    # --------------------------------------------------

    driver_standings = []

    processed_drivers = set()

    for row in driver_standing_rows:

        driver_id = row.get(
            "driver_id"
        )

        if not driver_id:
            continue

        if (
            driver_id
            in processed_drivers
        ):
            continue

        processed_drivers.add(
            driver_id
        )

        driver = driver_map.get(
            driver_id
        )

        if not driver:
            continue

        driver_standings.append({
            "position":
                row.get(
                    "championship_position"
                ),

            "points":
                row.get(
                    "points",
                    0,
                ),

            "driver":
                driver,

            "constructor":
                constructor_map.get(
                    row.get(
                        "constructor_id"
                    )
                ),
        })


    # ==================================================
    # 7. CONSTRUCTOR STANDINGS
    # ==================================================

    constructor_standings_response = (
        supabase
        .table("Constructor_Season")
        .select(
            """
            constructor_id,
            championship_position,
            points
            """
        )
        .eq(
            "season_id",
            season_id
        )
        .not_.is_(
            "championship_position",
            "null"
        )
        .order(
            "championship_position"
        )

        .execute()
    )

    constructor_standing_rows = (
        constructor_standings_response.data
    )

    constructor_standing_ids = list({
        row["constructor_id"]
        for row
        in constructor_standing_rows
        if row.get("constructor_id")
    })

    constructor_standing_map = {}

    if constructor_standing_ids:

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
            .in_(
                "id",
                constructor_standing_ids
            )
            .execute()
        )

        constructor_standing_map = {
            constructor["id"]:
                constructor
            for constructor
            in constructors_response.data
        }

    constructor_standings = []

    for row in constructor_standing_rows:

        constructor = (
            constructor_standing_map.get(
                row["constructor_id"]
            )
        )

        if not constructor:
            continue

        constructor_standings.append({
            "position":
                row.get(
                    "championship_position"
                ),

            "points":
                row.get(
                    "points",
                    0,
                ),

            "constructor":
                constructor,
        })

    # ==================================================
    # 8. LÍDER DE PILOTOS
    # ==================================================

    driver_leader = (
        driver_standings[0]
        if driver_standings
        else None
    )

    # ==================================================
    # 9. LÍDER DE CONSTRUCTORES
    # ==================================================

    constructor_leader = (
        constructor_standings[0]
        if constructor_standings
        else None
    )

    # ==================================================
    # 10. RESPUESTA FINAL
    # ==================================================

    return {
        "season":
            season,

        "next_race": (
            {
                **next_race,

                "circuit":
                    circuit_map.get(
                        next_race[
                            "circuit_id"
                        ]
                    ),
            }
            if next_race
            else None
        ),

        "last_race": (
            {
                **last_race,

                "circuit":
                    circuit_map.get(
                        last_race[
                            "circuit_id"
                        ]
                    ),

                "winner":
                    last_race_winner,
            }
            if last_race
            else None
        ),

        "driver_leader":
            driver_leader,

        "constructor_leader":
            constructor_leader,

        "driver_standings":
            driver_standings,

        "constructor_standings":
            constructor_standings,
    }