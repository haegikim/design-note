from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from .api import auth, export, journal, places, uploads, streaks, fashion
from .db.session import Base, engine
from .models import domain  # Ensure all models are registered

@asynccontextmanager
async def lifespan(app: FastAPI):
    # Auto-create all tables on startup (works with SQLite, PostgreSQL, etc.)
    try:
        Base.metadata.create_all(bind=engine)
    except Exception:
        pass
    yield


app = FastAPI(
    title="Design Note API",
    description="Backend for the Design Note journaling app",
    version="0.1.0",
    lifespan=lifespan,
)


# Set up CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Adjust for production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

routers = [
    journal.router,
    places.router,
    auth.router,
    uploads.router,
    export.router,
    streaks.router,
    fashion.router,
]

for r in routers:
    app.include_router(r)
    app.include_router(r, prefix="/api/v1")



@app.get("/")
async def root():
    return {"message": "Welcome to the Design Note API"}

@app.get("/health")
async def health_check():
    return {"status": "healthy"}
