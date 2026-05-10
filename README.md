# Spirit — Realtime Avatar Studio

> Sistema local de humanos digitales volumétricos en tiempo real con 3D Gaussian Splatting, físicas avanzadas y persistencia de identidad para transmisiones en vivo de larga duración.

---

## ¿Qué es Spirit?

Spirit es un pipeline **100% local y open source** para crear y transmitir avatares fotorealistas en 360° en tiempo real. Utiliza **3D Gaussian Splatting** como motor de renderizado — alcanzando 100+ FPS en GPUs de consumo — con simulación de físicas (cabello y tela), micro-expresiones faciales, clonación de voz y un sistema de persistencia de identidad que permite transmisiones continuas de más de 2 horas sin degradación visual.

### Características Principales

- 🎭 **Avatares Volumétricos 360°** — Fotorealismo via SplattingAvatar y GaussianAvatar sobre esqueletos SMPL-X
- 💇 **Física de Cabello** — Simulación de hebras individuales con PhysHead + Taichi Lang
- 👗 **Física de Tela** — Arrugas y colisiones dinámicas con XRTailor (Swift Mode < 33ms)
- 😊 **Micro-expresiones** — Motor DEGAS para expresividad facial extrema
- 🎤 **Clonación de Voz** — RVC v2 con latencia sub-50ms + sincronización labial automática
- 🔒 **Persistencia de Identidad** — LiveAvatar AAS (Adaptive Attention Sink) para cero drift
- ⚡ **Optimizado para GPU** — Cuantización FP8/GGUF + pruning dinámico para 8-16GB VRAM
- 🖥️ **Zero-Copy** — Intercambio de texturas GPU directo via Geyser (sin cuello de botella en CPU)

---

## Arquitectura

El sistema se divide en 4 capas principales:

| Capa | Directorio | Stack | Responsabilidad |
|---|---|---|---|
| **Frontend** | `tauri/` | Tauri v2 + Vue 3 + Vite + Pinia | UI del streamer, viewport 3DGS |
| **Backend IA** | `py/` | Python + FastAPI + PyTorch | Orquestación, ML, inferencia |
| **Kernels GPU** | `mojo/` | Mojo | Físicas de alto rendimiento |
| **Shared Memory** | `shared_memory/` | Rust (Geyser) | Zero-Copy Vulkan/OpenGL |

> Para la arquitectura detallada con organigramas completos de cada capa, consulta [`ia.md`](ia.md).

---

## Requisitos de Hardware

### Mínimo
- **GPU**: NVIDIA RTX 3060 (12GB VRAM)
- **RAM**: 16GB
- **CPU**: 6 cores / 12 threads
- **OS**: Ubuntu 22.04+ / Windows 11

### Recomendado
- **GPU**: NVIDIA RTX 5070 (12GB VRAM) o RTX 4090 (24GB VRAM)
- **RAM**: 32GB
- **CPU**: 8+ cores / 16+ threads
- **OS**: Ubuntu 24.04

---

## Stack Tecnológico

| Componente | Tecnología | Licencia |
|---|---|---|
| Renderizado 3D | gsplat + SplattingAvatar + GaussianAvatar | Apache 2.0 / MIT |
| Micro-expresiones | DEGAS | MIT |
| Física Cabello | PhysHead + Taichi Lang | Apache 2.0 |
| Física Tela | XRTailor | Apache 2.0 |
| Clonación de Voz | RVC v2 | MIT |
| Persistencia | LiveAvatar (AAS Strategy) | Apache 2.0 |
| Desktop Shell | Tauri v2 | MIT / Apache 2.0 |
| Frontend | Vue 3 + Vite + Pinia | MIT |
| Backend API | FastAPI | MIT |
| Kernels GPU | Mojo | Apache 2.0 |
| Zero-Copy | Geyser (Rust) | FOSS |

---

## Instalación

> 🚧 **En desarrollo activo** — Fases 1-3 completadas. Cámara fullscreen funcional via `getUserMedia`.

### Requisitos previos
- **Node.js** 18+ ([nodejs.org](https://nodejs.org/))
- **Rust/Cargo** ([rustup.rs](https://rustup.rs/))
- **Python 3.11** ([python.org](https://python.org/))

### Inicio rápido (Windows)

```bash
# Clonar el repositorio
git clone https://github.com/tu-usuario/Spirit.git
cd Spirit

# Ejecutar todo con un solo script
scripts\start.bat
```

El script `start.bat` automáticamente:
1. Verifica e instala dependencias faltantes (Python, Node, Rust)
2. Crea el virtualenv y instala paquetes Python
3. Instala dependencias npm
4. Lanza el backend FastAPI en una ventana separada
5. Compila Rust y abre la app Tauri (primera compilación ~2-5 min)

### Inicio manual

```bash
# Backend (Terminal 1)
cd py
python -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
python main.py

# Frontend (Terminal 2)
cd tauri
npm install
npm run tauri:dev
```

---

## Estructura del Proyecto

```
Spirit/
├── tauri/             # Tauri v2 + Vue 3 + Vite + Pinia
├── py/                # Python: FastAPI + PyTorch (orquestación + ML)
├── mojo/              # Mojo: Kernels GPU de alto rendimiento
├── shared_memory/     # Geyser: Zero-Copy Vulkan/OpenGL
├── scripts/           # Scripts de arranque y automatización
├── config/            # Configuración global + perfiles de hardware
├── docs/              # Documentación técnica
├── logs/              # Logs rotativos (gitignored)
├── ia.md              # Arquitectura detallada con organigramas
└── README.md          # (este archivo)
```

---

## Licencia

Este proyecto utiliza exclusivamente componentes **FOSS** bajo licencias **MIT** y **Apache 2.0**.

---

## Créditos y Referencias

- [gsplat](https://github.com/nerfstudio-project/gsplat) — Rasterización 3DGS eficiente (Apache 2.0)
- [SplattingAvatar](https://github.com/initialneil/SplattingAvatar) — Avatares de cuerpo completo (MIT)
- [GaussianAvatar](https://github.com/aipixel/GaussianAvatar) — Reconstrucción monocular (MIT)
- [DEGAS](https://github.com/initialneil/DEGAS) — Micro-expresiones faciales
- [PhysHead](https://github.com/PhysHead) — Física de cabello strand-based
- [XRTailor](https://github.com/XRTailor) — Simulación de tela en tiempo real (Apache 2.0)
- [RVC v2](https://github.com/RVC-Project/Retrieval-based-Voice-Conversion-WebUI) — Clonación de voz (MIT)
- [LiveAvatar](https://github.com/LiveAvatar) — Persistencia de identidad (Apache 2.0)
- [Taichi Lang](https://github.com/taichi-dev/taichi) — Motor de simulación física (Apache 2.0)
- [Tauri](https://tauri.app/) — Framework de aplicaciones desktop (MIT/Apache 2.0)
