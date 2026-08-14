import httpx

OPENF1_BASE_URL = "https://api.openf1.org/v1"


def get_drivers(session_key="latest"):
    response = httpx.get(
        f"{OPENF1_BASE_URL}/drivers",
        params={"session_key": session_key},
        timeout=20.0,
    )

    response.raise_for_status()

    return response.json()


def get_meetings(year: int):
    response = httpx.get(
        f"{OPENF1_BASE_URL}/meetings",
        params={"year": year},
        timeout=20.0,
    )

    response.raise_for_status()

    return response.json()