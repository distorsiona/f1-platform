from datetime import date

from fastapi import HTTPException

from app.db.supabase import supabase_admin
from app.services.jolpica import get_seasons

from app.services.race_sync import (
    sync_races_jolpica,
    sync_race_results,
    sync_races_openf1,
)

from app.services.driver_sync import (
    sync_driver_seasons,
    sync_driver_standings,
)

from app.services.constructor_sync import (
    sync_constructor_seasons,
    sync_constructor_standings,
)

from app.services.circuit_sync import (
    sync_circuits_openf1,
)


# =========================================================
# HELPERS
# =========================================================

def ensure_season(year: int):

    current_year = date.today().year

    # -----------------------------------------------------
    # 1. Si ya existe, usarla y corregir flags si hace falta
    # -----------------------------------------------------

    existing_response = (
        supabase_admin
        .table("Season")
        .select(
            """
            id,
            year,
            is_current,
            is_completed
            """
        )
        .eq("year", year)
        .limit(1)
        .execute()
    )

    if existing_response.data:

        season = existing_response.data[0]

        expected_is_current = (
            year == current_year
        )

        expected_is_completed = (
            year < current_year
        )

        updates = {}

        if (
            season.get("is_current")
            != expected_is_current
        ):
            updates["is_current"] = (
                expected_is_current
            )

        if (
            season.get("is_completed")
            != expected_is_completed
        ):
            updates["is_completed"] = (
                expected_is_completed
            )

        if updates:

            update_response = (
                supabase_admin
                .table("Season")
                .update(updates)
                .eq("id", season["id"])
                .execute()
            )

            if update_response.data:
                season = (
                    update_response.data[0]
                )

        return {
            "created": False,
            "season": season,
        }

    # -----------------------------------------------------
    # 2. Confirmar que Jolpica conoce la temporada
    # -----------------------------------------------------

    jolpica_seasons = (
        get_seasons()
    )

    season_data = next(
        (
            item
            for item in jolpica_seasons
            if int(item["season"]) == year
        ),
        None,
    )

    if not season_data:
        raise HTTPException(
            status_code=404,
            detail=(
                f"Season {year} "
                "no existe en Jolpica"
            ),
        )

    # -----------------------------------------------------
    # 3. Crear temporada
    # -----------------------------------------------------

    response = (
        supabase_admin
        .table("Season")
        .insert({
            "year": year,
            "is_current": (
                year == current_year
            ),
            "is_completed": (
                year < current_year
            ),
        })
        .execute()
    )

    if not response.data:
        raise HTTPException(
            status_code=500,
            detail=(
                f"No se pudo crear "
                f"Season {year}"
            ),
        )

    return {
        "created": True,
        "season": response.data[0],
    }


def _run_required_step(
    step_name: str,
    operation,
    steps: dict,
):

    try:
        return operation()

    except HTTPException as exc:

        raise HTTPException(
            status_code=exc.status_code,
            detail={
                "step": step_name,
                "error": exc.detail,
                "completed_steps": steps,
            },
        ) from exc

    except Exception as exc:

        raise HTTPException(
            status_code=500,
            detail={
                "step": step_name,
                "error": str(exc),
                "completed_steps": steps,
            },
        ) from exc


def _run_optional_step(
    step_name: str,
    operation,
    steps: dict,
):

    try:
        return operation()

    except Exception as exc:

        steps[step_name] = {
            "status": "skipped",
            "reason": str(exc),
        }

        return None


# =========================================================
# MASTER SEASON SYNC
# =========================================================

def sync_complete_season(year: int):

    steps = {}

    # -----------------------------------------------------
    # 1. Season
    # -----------------------------------------------------

    season_result = (
        _run_required_step(
            "season",
            lambda: ensure_season(year),
            steps,
        )
    )

    steps["season"] = {
        "status": "ok",
        "created":
            season_result["created"],
        "season":
            season_result["season"],
    }

    # -----------------------------------------------------
    # 2. Races from Jolpica
    # -----------------------------------------------------

    result = (
        _run_required_step(
            "races",
            lambda:
                sync_races_jolpica(
                    year
                ),
            steps,
        )
    )

    steps["races"] = {
        "status": "ok",
        "received":
            result.get("received"),
        "synced":
            result.get("synced"),
        "unmatched_circuits":
            result.get(
                "unmatched_circuits",
                [],
            ),
    }

    # -----------------------------------------------------
    # 3. Race Results
    # -----------------------------------------------------

    result = (
        _run_required_step(
            "race_results",
            lambda:
                sync_race_results(
                    year
                ),
            steps,
        )
    )

    steps["race_results"] = {
        "status": "ok",
        "races_received":
            result.get(
                "races_received"
            ),
        "synced_results":
            result.get(
                "synced_results"
            ),
        "unmatched":
            result.get(
                "unmatched",
                [],
            ),
    }

    # -----------------------------------------------------
    # 4. Driver Season
    # -----------------------------------------------------

    result = (
        _run_required_step(
            "driver_seasons",
            lambda:
                sync_driver_seasons(
                    year
                ),
            steps,
        )
    )

    steps["driver_seasons"] = {
        "status": "ok",
        "synced":
            result.get(
                "driver_seasons_synced"
            ),
    }

    # -----------------------------------------------------
    # 5. Driver Standings
    # -----------------------------------------------------

    result = (
        _run_required_step(
            "driver_standings",
            lambda:
                sync_driver_standings(
                    year
                ),
            steps,
        )
    )

    steps["driver_standings"] = {
        "status": "ok",
        "received":
            result.get(
                "standings_received"
            ),
        "updated":
            result.get(
                "updated_count"
            ),
        "unmatched":
            result.get(
                "unmatched",
                [],
            ),
    }

    # -----------------------------------------------------
    # 6. Constructor Season
    # -----------------------------------------------------

    result = (
        _run_required_step(
            "constructor_seasons",
            lambda:
                sync_constructor_seasons(
                    year
                ),
            steps,
        )
    )

    steps["constructor_seasons"] = {
        "status": "ok",
        "synced":
            result.get(
                "constructors"
            ),
    }

    # -----------------------------------------------------
    # 7. Constructor Standings
    # -----------------------------------------------------

    result = (
        _run_required_step(
            "constructor_standings",
            lambda:
                sync_constructor_standings(
                    year
                ),
            steps,
        )
    )

    steps["constructor_standings"] = {
        "status": "ok",
        "received":
            result.get(
                "standings_received"
            ),
        "updated":
            result.get(
                "updated_count"
            ),
        "unmatched":
            result.get(
                "unmatched",
                [],
            ),
    }

    # -----------------------------------------------------
    # 8. OpenF1 Circuits
    # Optional
    # -----------------------------------------------------

    result = (
        _run_optional_step(
            "openf1_circuits",
            lambda:
                sync_circuits_openf1(
                    year
                ),
            steps,
        )
    )

    if result is not None:

        steps["openf1_circuits"] = {
            "status": "ok",
            "matched":
                result.get(
                    "matched_count",
                    len(
                        result.get(
                            "matched",
                            [],
                        )
                    ),
                ),
            "unmatched":
                result.get(
                    "unmatched",
                    [],
                ),
        }

    # -----------------------------------------------------
    # 9. OpenF1 Races
    # Optional
    # -----------------------------------------------------

    result = (
        _run_optional_step(
            "openf1_races",
            lambda:
                sync_races_openf1(
                    year
                ),
            steps,
        )
    )

    if result is not None:

        steps["openf1_races"] = {
            "status": "ok",
            "matched":
                result.get(
                    "matched_count"
                ),
            "unmatched":
                result.get(
                    "unmatched",
                    [],
                ),
        }

    # -----------------------------------------------------
    # 10. Final
    # -----------------------------------------------------

    return {
        "year": year,
        "status": "completed",
        "steps": steps,
    }