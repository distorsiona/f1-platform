from fastapi import FastAPI

from app.routers.seasons import router as seasons_router
from app.routers.circuits import router as circuits_router
from app.routers.drivers import router as drivers_router
from app.routers.constructors import router as constructors_router
from app.routers.races import router as races_router
from app.routers.home import router as home_router
from app.routers.sync import router as sync_router

app = FastAPI(
    title="F1 Platform API",
    version="0.1.0"
)


app.include_router(seasons_router)
app.include_router(circuits_router)
app.include_router(drivers_router)
app.include_router(constructors_router)
app.include_router(races_router)
app.include_router(home_router)
app.include_router(sync_router)

@app.get("/")
def root():
    return {
        "message": "F1 Platform API"
    }

@app.get("/health")
def health():
    return {
        "status": "ok"
    }