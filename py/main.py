"""
Spirit — Backend Entry Point
Servidor FastAPI para orquestación del pipeline de IA.

Uso:
    python main.py
    uvicorn main:app --host 0.0.0.0 --port 8000 --reload
"""

import uvicorn
from api.app import create_app

# Crear instancia de la aplicación
app = create_app()

if __name__ == "__main__":
    print()
    print("  ╔══════════════════════════════════════════╗")
    print("  ║   Spirit Backend — FastAPI               ║")
    print("  ║   http://localhost:8000                   ║")
    print("  ║   Fase: Camera Only (stub)               ║")
    print("  ╚══════════════════════════════════════════╝")
    print()

    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True,
        log_level="info",
    )
