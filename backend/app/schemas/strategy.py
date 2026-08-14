# from typing import Optional

# from pydantic import BaseModel, Field


# class StrategyRaceInfo(BaseModel):
#     session_key: int

#     year: int

#     name: str

#     circuit_short_name: Optional[str] = None

#     country_name: Optional[str] = None

#     date_start: Optional[str] = None

#     date_end: Optional[str] = None


# class StrategyDriver(BaseModel):
#     driver_number: int

#     broadcast_name: Optional[str] = None

#     full_name: Optional[str] = None

#     first_name: Optional[str] = None

#     last_name: Optional[str] = None

#     name_acronym: Optional[str] = None

#     team_name: Optional[str] = None

#     team_colour: Optional[str] = None

#     country_code: Optional[str] = None

#     headshot_url: Optional[str] = None


# class StrategyLap(BaseModel):
#     driver_number: int

#     lap_number: int

#     lap_duration: Optional[float] = None

#     duration_sector_1: Optional[float] = None

#     duration_sector_2: Optional[float] = None

#     duration_sector_3: Optional[float] = None

#     i1_speed: Optional[int] = None

#     i2_speed: Optional[int] = None

#     st_speed: Optional[int] = None

#     is_pit_out_lap: Optional[bool] = None


# class StrategyStint(BaseModel):
#     driver_number: int

#     stint_number: Optional[int] = None

#     lap_start: Optional[int] = None

#     lap_end: Optional[int] = None

#     compound: Optional[str] = None

#     tyre_age_at_start: Optional[int] = None


# class StrategyPitStop(BaseModel):
#     driver_number: int

#     lap_number: Optional[int] = None

#     pit_duration: Optional[float] = None

#     date: Optional[str] = None


# class StrategyPosition(BaseModel):
#     driver_number: int

#     position: Optional[int] = None

#     date: Optional[str] = None


# class StrategyInterval(BaseModel):
#     driver_number: int

#     gap_to_leader: Optional[float | str] = None

#     interval: Optional[float | str] = None

#     date: Optional[str] = None


# class StrategyWeather(BaseModel):
#     air_temperature: Optional[float] = None

#     track_temperature: Optional[float] = None

#     humidity: Optional[float] = None

#     pressure: Optional[float] = None

#     rainfall: Optional[float] = None

#     wind_direction: Optional[int] = None

#     wind_speed: Optional[float] = None

#     date: Optional[str] = None


# class StrategyRaceControl(BaseModel):
#     category: Optional[str] = None

#     flag: Optional[str] = None

#     lap_number: Optional[int] = None

#     driver_number: Optional[int] = None

#     message: Optional[str] = None

#     scope: Optional[str] = None

#     sector: Optional[int] = None

#     date: Optional[str] = None


# class StrategyResponse(BaseModel):
#     race: StrategyRaceInfo

#     drivers: list[StrategyDriver] = Field(
#         default_factory=list,
#     )

#     laps: list[StrategyLap] = Field(
#         default_factory=list,
#     )

#     stints: list[StrategyStint] = Field(
#         default_factory=list,
#     )

#     pit_stops: list[StrategyPitStop] = Field(
#         default_factory=list,
#     )

#     positions: list[StrategyPosition] = Field(
#         default_factory=list,
#     )

#     intervals: list[StrategyInterval] = Field(
#         default_factory=list,
#     )

#     weather: list[StrategyWeather] = Field(
#         default_factory=list,
#     )

#     race_control: list[StrategyRaceControl] = Field(
#         default_factory=list,
#     )

from fastapi import APIRouter, Query

from app.schemas.strategy import StrategyResponse
from app.services.strategy_service import strategy_service


router = APIRouter(
    prefix="/strategy",
    tags=["Strategy"],
)


@router.get(
    "",
    response_model=StrategyResponse,
)
async def get_strategy(
    year: int = Query(
        ...,
        ge=2023,
        description="Formula 1 season year.",
    ),
    circuit: str = Query(
        ...,
        min_length=2,
        description="Circuit, country or Grand Prix name.",
    ),
) -> StrategyResponse:
    return await strategy_service.get_strategy(
        year=year,
        circuit=circuit,
    )