import httpx


JOLPICA_BASE_URL = "https://api.jolpi.ca/ergast/f1"

HEADERS = {
    "User-Agent": "F1Platform/0.1"
}


def get_seasons():
    response = httpx.get(
        f"{JOLPICA_BASE_URL}/seasons.json",
        params={"limit": 100},
        headers=HEADERS,
        timeout=20.0,
    )

    response.raise_for_status()

    data = response.json()

    return data["MRData"]["SeasonTable"]["Seasons"]


def get_circuits():
    response = httpx.get(
        f"{JOLPICA_BASE_URL}/circuits.json",
        params={"limit": 200},
        headers=HEADERS,
        timeout=20.0,
    )

    response.raise_for_status()

    data = response.json()

    return data["MRData"]["CircuitTable"]["Circuits"]


def get_drivers():
    all_drivers = []

    limit = 100
    offset = 0

    while True:
        response = httpx.get(
            f"{JOLPICA_BASE_URL}/drivers.json",
            params={
                "limit": limit,
                "offset": offset,
            },
            headers=HEADERS,
            timeout=20.0,
        )

        response.raise_for_status()

        data = response.json()

        drivers = data["MRData"]["DriverTable"]["Drivers"]

        all_drivers.extend(drivers)

        if len(drivers) < limit:
            break

        offset += limit

    return all_drivers


def get_constructors():
    all_constructors = []

    limit = 100
    offset = 0

    while True:
        response = httpx.get(
            f"{JOLPICA_BASE_URL}/constructors.json",
            params={
                "limit": limit,
                "offset": offset,
            },
            headers=HEADERS,
            timeout=20.0,
        )

        response.raise_for_status()

        data = response.json()

        constructors = (
            data["MRData"]["ConstructorTable"]["Constructors"]
        )

        all_constructors.extend(constructors)

        if len(constructors) < limit:
            break

        offset += limit

    return all_constructors


def get_races_by_year(year: int):
    response = httpx.get(
        f"{JOLPICA_BASE_URL}/{year}.json",
        params={"limit": 100},
        headers=HEADERS,
        timeout=20.0,
    )

    response.raise_for_status()

    data = response.json()

    return data["MRData"]["RaceTable"]["Races"]


def get_race_results_by_year(year: int):
    all_races = []

    limit = 100
    offset = 0

    while True:
        response = httpx.get(
            f"{JOLPICA_BASE_URL}/{year}/results.json",
            params={
                "limit": limit,
                "offset": offset,
            },
            headers=HEADERS,
            timeout=20.0,
        )

        response.raise_for_status()

        data = response.json()

        races = data["MRData"]["RaceTable"]["Races"]

        if not races:
            break

        all_races.extend(races)

        total = int(data["MRData"]["total"])

        offset += limit

        if offset >= total:
            break

    return all_races


def get_driver_standings(year: int):
    response = httpx.get(
        f"{JOLPICA_BASE_URL}/{year}/driverstandings.json",
        headers=HEADERS,
        timeout=20.0,
    )

    response.raise_for_status()

    data = response.json()

    standings_lists = (
        data
        .get("MRData", {})
        .get("StandingsTable", {})
        .get("StandingsLists", [])
    )

    if not standings_lists:
        return []

    return standings_lists[0].get(
        "DriverStandings",
        []
    )

def get_constructor_standings(year: int):
    response = httpx.get(
        f"{JOLPICA_BASE_URL}/{year}/constructorstandings.json",
        headers=HEADERS,
        timeout=20.0,
    )

    response.raise_for_status()

    data = response.json()

    standings_lists = (
        data
        .get("MRData", {})
        .get("StandingsTable", {})
        .get("StandingsLists", [])
    )

    if not standings_lists:
        return []

    return standings_lists[0].get(
        "ConstructorStandings",
        []
    )