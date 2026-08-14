from fastapi import APIRouter

from app.db.supabase import supabase
from app.services.circuit_sync import (
    sync_circuits_jolpica
    as sync_circuits_jolpica_service,

    sync_circuits_openf1
    as sync_circuits_openf1_service,
)


router = APIRouter(
    prefix="/api/circuits",
    tags=["Circuits"],
)


# =========================================================
# GET CIRCUITS
# =========================================================

@router.get("")
def get_all_circuits():

    response = (
        supabase
        .table("Circuit")
        .select(
            """
            id,
            jolpica_id,
            name,
            locality,
            country,
            latitude,
            longitude,
            url,
            openf1_circuit_key
            """
        )
        .order("name")
        .execute()
    )

    return response.data


# =========================================================
# SYNC ENDPOINTS
# =========================================================

@router.post("/sync")
def sync_circuits_endpoint():

    return (
        sync_circuits_jolpica_service()
    )


@router.post("/sync/openf1/{year}")
def sync_circuits_openf1_endpoint(
    year: int,
):

    return (
        sync_circuits_openf1_service(
            year
        )
    )