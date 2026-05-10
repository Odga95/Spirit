"""
Spirit — Health Check Routes

Endpoints básicos para verificar que el backend está vivo
y respondiendo correctamente.
"""

import platform
from datetime import datetime, timezone

from fastapi import APIRouter

router = APIRouter()


@router.get("/health")
async def health_check():
    """Verificación de estado del backend."""
    return {
        "status": "ok",
        "service": "Spirit Backend",
        "version": "0.1.0",
        "phase": "camera-only",
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "system": {
            "os": platform.system(),
            "python": platform.python_version(),
        },
    }


@router.get("/")
async def root():
    """Endpoint raíz — redirige a la documentación."""
    return {
        "message": "Spirit API v0.1.0",
        "docs": "/docs",
        "health": "/health",
    }
