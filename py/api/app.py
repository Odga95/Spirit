"""
Spirit — FastAPI Application Factory

Crea y configura la instancia de FastAPI con middlewares,
CORS y rutas. Diseñado para crecer modularmente.
"""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from api.routes import health


def create_app() -> FastAPI:
    """Crea la aplicación FastAPI con toda la configuración."""

    app = FastAPI(
        title="Spirit API",
        description="Backend de orquestación para el pipeline de IA de Spirit",
        version="0.1.0",
        docs_url="/docs",
        redoc_url="/redoc",
    )

    # ── CORS ──
    # Permitir requests del frontend Tauri (localhost)
    app.add_middleware(
        CORSMiddleware,
        allow_origins=[
            "http://localhost:5173",   # Vite dev server
            "http://localhost:1420",   # Tauri alt port
            "tauri://localhost",       # Tauri protocol
            "https://tauri.localhost", # Tauri v2 protocol
        ],
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    # ── Rutas ──
    app.include_router(health.router, tags=["Health"])

    # Futuras rutas:
    # app.include_router(avatar.router, prefix="/api/avatar", tags=["Avatar"])
    # app.include_router(stream.router, prefix="/api/stream", tags=["Stream"])
    # app.include_router(voice.router, prefix="/api/voice", tags=["Voice"])
    # app.include_router(telemetry.router, prefix="/api/telemetry", tags=["Telemetry"])

    return app
