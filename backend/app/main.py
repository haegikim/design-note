from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from .api import auth, export, journal, places, uploads, streaks

app = FastAPI(
    title="Design Note API",
    description="Backend for the Design Note journaling app",
    version="0.1.0"
)

# Set up CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Adjust for production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(journal.router)
app.include_router(places.router)
app.include_router(auth.router)
app.include_router(uploads.router)
app.include_router(export.router)
app.include_router(streaks.router)

@app.get("/")
async def root():
    return {"message": "Welcome to the Design Note API"}

@app.get("/health")
async def health_check():
    return {"status": "healthy"}
