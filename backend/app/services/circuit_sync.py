import unicodedata

from fastapi import HTTPException

from app.db.supabase import supabase_admin
from app.services.jolpica import get_circuits
from app.services.openf1 import get_meetings


OPENF1_CIRCUIT_OVERRIDES = {
    22: "monaco",
    23: "villeneuve",
    9: "americas",
    12: "sepang",
}


COUNTRY_ALIASES = {
    "united states": "usa",
    "united states of america": "usa",
    "us": "usa",
}


LOCATION_ALIASES = {
    "monaco": "monte carlo",
}


def normalize_text(value: str | None) -> str:

    if not value:
        return ""

    value = value.strip().lower()

    return "".join(
        char
        for char in unicodedata.normalize(
            "NFD",
            value,
        )
        if unicodedata.category(char) != "Mn"
    )


def normalize_country(
    value: str | None,
) -> str:

    normalized = normalize_text(value)

    return COUNTRY_ALIASES.get(
        normalized,
        normalized,
    )


def normalize_location(
    value: str | None,
) -> str:

    normalized = normalize_text(value)

    return LOCATION_ALIASES.get(
        normalized,
        normalized,
    )


# =========================================================
# SYNC CIRCUITS FROM JOLPICA
# =========================================================

def sync_circuits_jolpica():

    jolpica_circuits = get_circuits()

    rows = []

    for item in jolpica_circuits:

        location = item.get(
            "Location",
            {},
        )

        latitude = location.get("lat")
        longitude = location.get("long")

        rows.append({
            "jolpica_id":
                item.get("circuitId"),

            "name":
                item.get("circuitName"),

            "locality":
                location.get("locality"),

            "country":
                location.get("country"),

            "latitude": (
                float(latitude)
                if latitude
                else None
            ),

            "longitude": (
                float(longitude)
                if longitude
                else None
            ),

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
        .table("Circuit")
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
# SYNC CIRCUITS WITH OPENF1
# =========================================================

def sync_circuits_openf1(
    year: int,
):

    meetings = get_meetings(year)

    if not meetings:
        raise HTTPException(
            status_code=404,
            detail=(
                f"No hay meetings OpenF1 "
                f"para {year}"
            ),
        )

    circuits_response = (
        supabase_admin
        .table("Circuit")
        .select(
            """
            id,
            jolpica_id,
            name,
            locality,
            country,
            openf1_circuit_key
            """
        )
        .execute()
    )

    circuits = circuits_response.data

    if not circuits:
        raise HTTPException(
            status_code=404,
            detail=(
                "No hay circuitos "
                "cargados en Supabase"
            ),
        )

    # -----------------------------------------------------
    # Maps para evitar búsquedas repetidas
    # -----------------------------------------------------

    jolpica_map = {
        circuit["jolpica_id"]:
            circuit
        for circuit in circuits
        if circuit.get("jolpica_id")
    }

    country_location_map = {
        (
            normalize_country(
                circuit.get("country")
            ),
            normalize_location(
                circuit.get("locality")
            ),
        ):
            circuit
        for circuit in circuits
        if (
            circuit.get("country")
            and circuit.get("locality")
        )
    }

    matched = []
    unmatched = []

    processed_circuit_keys = set()

    for meeting in meetings:

        circuit_key = meeting.get(
            "circuit_key"
        )

        if circuit_key is None:
            continue

        if (
            circuit_key
            in processed_circuit_keys
        ):
            continue

        processed_circuit_keys.add(
            circuit_key
        )

        openf1_name = meeting.get(
            "circuit_short_name"
        )

        openf1_country = meeting.get(
            "country_name"
        )

        openf1_location = meeting.get(
            "location"
        )

        match = None

        # -------------------------------------------------
        # 1. Override conocido
        # -------------------------------------------------

        override_jolpica_id = (
            OPENF1_CIRCUIT_OVERRIDES.get(
                circuit_key
            )
        )

        if override_jolpica_id:

            match = jolpica_map.get(
                override_jolpica_id
            )

        # -------------------------------------------------
        # 2. País + localidad normalizados
        # -------------------------------------------------

        if not match:

            match = (
                country_location_map.get(
                    (
                        normalize_country(
                            openf1_country
                        ),
                        normalize_location(
                            openf1_location
                        ),
                    )
                )
            )

        # -------------------------------------------------
        # 3. Fallback por nombre
        # -------------------------------------------------

        if (
            not match
            and openf1_name
        ):

            normalized_openf1_name = (
                normalize_text(
                    openf1_name
                )
            )

            for circuit in circuits:

                our_name = normalize_text(
                    circuit.get("name")
                )

                if not our_name:
                    continue

                if (
                    normalized_openf1_name
                    in our_name
                    or
                    our_name
                    in normalized_openf1_name
                ):
                    match = circuit
                    break

        # -------------------------------------------------
        # 4. Persistir match
        # -------------------------------------------------

        if match:

            if (
                match.get(
                    "openf1_circuit_key"
                )
                != circuit_key
            ):
                (
                    supabase_admin
                    .table("Circuit")
                    .update({
                        "openf1_circuit_key":
                            circuit_key
                    })
                    .eq(
                        "id",
                        match["id"]
                    )
                    .execute()
                )

            matched.append({
                "circuit_id":
                    match["id"],

                "jolpica_id":
                    match.get(
                        "jolpica_id"
                    ),

                "our_name":
                    match.get("name"),

                "openf1_name":
                    openf1_name,

                "openf1_circuit_key":
                    circuit_key,
            })

        else:

            unmatched.append({
                "openf1_name":
                    openf1_name,

                "country":
                    openf1_country,

                "location":
                    openf1_location,

                "circuit_key":
                    circuit_key,
            })

    return {
        "year":
            year,

        "openf1_meetings":
            len(meetings),

        "unique_circuits_processed":
            len(
                processed_circuit_keys
            ),

        "matched_count":
            len(matched),

        "unmatched_count":
            len(unmatched),

        "matched":
            matched,

        "unmatched":
            unmatched,
    }