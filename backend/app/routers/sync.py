from fastapi import APIRouter

from app.services.season_sync import (
    sync_complete_season,
)


router = APIRouter(
    prefix="/api/sync",
    tags=["Sync"],
)


@router.post("/season/{year}")
def sync_season_endpoint(year: int):
    return sync_complete_season(year)