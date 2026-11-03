import os
from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from .api import admin, network
from .db import Base, SessionLocal, engine
from . import models  # noqa: F401  (registers tables)
from .seed import seed


@asynccontextmanager
async def lifespan(_: FastAPI):
    Base.metadata.create_all(engine)  # Alembic migrations replace this in Phase 3
    with SessionLocal() as db:
        seed(db)
    yield


app = FastAPI(title="SkyLink API", version="0.1.0", lifespan=lifespan)

# Flutter web in dev runs on a random localhost port. Lock this down in production.
app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=os.getenv("CORS_ORIGIN_REGEX", r"http://(localhost|127\.0\.0\.1)(:\d+)?"),
    allow_methods=["*"],
    allow_headers=["*"],
)
app.include_router(network.router)
app.include_router(admin.router)


@app.get("/health")
def health():
    return {"status": "ok"}
