# 🧠 Spirit — Arquitectura del Sistema

> Arquitectura Soberana para Humanos Digitales 360°: Implementación FOSS de Avatares Volumétricos en Tiempo Real con Persistencia de Identidad.

---

## Visión General

```
Spirit/
├── tauri/             → Tauri v2 + Vue 3 + Vite + Pinia (UI del streamer)
├── py/                → Python: Orquestación, ML, API (FastAPI)
├── mojo/              → Mojo: Kernels GPU de alto rendimiento
├── shared_memory/     → Geyser: Zero-Copy Vulkan/OpenGL
├── scripts/           → Automatización de arranque y build
├── config/            → Configuración global + perfiles de hardware
├── docs/              → Documentación técnica
├── logs/              → Logs rotativos (gitignored)
├── ia.md              → (este archivo)
└── README.md
```

---

## 1. Frontend — Tauri v2 + Vue 3 + Vite + Pinia

```
tauri/
├── src-tauri/
│   ├── tauri.conf.json              # Configuración Tauri v2
│   ├── Cargo.toml
│   ├── build.rs
│   ├── icons/
│   │   ├── icon.png
│   │   └── icon.ico
│   └── src/
│       ├── main.rs                  # Entry point Rust + IPC commands
│       ├── commands/
│       │   ├── mod.rs
│       │   ├── avatar.rs            # IPC: control de avatar
│       │   ├── stream.rs            # IPC: control de streaming
│       │   └── system.rs            # IPC: telemetría, GPU info
│       └── gpu_interop/
│           ├── mod.rs
│           └── geyser_bridge.rs     # Integración Geyser zero-copy
├── src/
│   ├── main.js                      # Entry point Vue
│   ├── App.vue
│   ├── router/
│   │   └── index.js
│   ├── stores/                      # Pinia stores
│   │   ├── avatar.js                # Estado del avatar activo
│   │   ├── stream.js                # Estado del stream
│   │   ├── telemetry.js             # FPS, VRAM, latencia
│   │   └── ui.js                    # Estado de UI (modales, theme)
│   ├── composables/                 # Vue composables reutilizables
│   │   ├── useIpc.js                # Wrapper Tauri invoke()
│   │   ├── useTelemetry.js          # Polling de métricas GPU
│   │   └── useStream.js             # Control de transmisión
│   ├── components/
│   │   ├── layout/
│   │   │   ├── AppSidebar.vue
│   │   │   ├── AppHeader.vue
│   │   │   └── AppFooter.vue
│   │   ├── avatar/
│   │   │   ├── AvatarPreview.vue    # Canvas 3DGS viewport
│   │   │   ├── AvatarControls.vue   # Pose, expresión, vestimenta
│   │   │   └── AvatarSelector.vue
│   │   ├── stream/
│   │   │   ├── StreamPanel.vue      # Panel de control del live
│   │   │   ├── StreamMetrics.vue    # FPS, latencia en vivo
│   │   │   └── StreamOutput.vue     # Preview de salida
│   │   ├── physics/
│   │   │   ├── HairControls.vue     # Parámetros de cabello
│   │   │   └── ClothControls.vue    # Parámetros de tela
│   │   ├── voice/
│   │   │   ├── VoicePanel.vue       # RVC v2 controls
│   │   │   └── AudioMeter.vue       # Visualización de audio
│   │   └── common/
│   │       ├── IconButton.vue       # Wrapper de iconos nativos
│   │       ├── Modal.vue
│   │       ├── Slider.vue
│   │       └── StatusBadge.vue
│   ├── views/
│   │   ├── DashboardView.vue        # Vista principal del streamer
│   │   ├── AvatarStudioView.vue     # Edición y calibración
│   │   ├── StreamView.vue           # Vista de transmisión activa
│   │   ├── SettingsView.vue         # Configuración del sistema
│   │   └── PerformanceView.vue      # Monitor de rendimiento
│   └── assets/
│       ├── styles/
│       │   ├── main.css             # Design system + tokens
│       │   ├── variables.css        # CSS custom properties
│       │   └── animations.css       # Micro-animaciones
│       └── fonts/
├── index.html
├── vite.config.js
├── package.json
└── eslint.config.js
```

**Stack**: Tauri v2 (30-50 MB RAM) actúa como caparazón nativo. El WebView renderiza Vue 3 con Pinia para estado global. Comunicación con el backend vía IPC commands de Rust. Directiva estricta: **solo iconos nativos del framework**.

---

## 2. Backend Python (py/) — Orquestación + ML

```
py/
├── main.py                          # Entry point FastAPI
├── requirements.txt
├── pyproject.toml
│
├── api/
│   ├── __init__.py
│   ├── app.py                       # FastAPI app factory
│   ├── routes/
│   │   ├── avatar.py                # CRUD avatar, cargar modelos
│   │   ├── stream.py                # Start/stop/status streaming
│   │   ├── voice.py                 # RVC endpoints
│   │   ├── physics.py               # Config de físicas
│   │   └── telemetry.py             # Métricas GPU/sistema
│   ├── middlewares/
│   │   ├── security.py              # Sanitización, validación
│   │   ├── memory_guard.py          # Límites VRAM, OOM prevention
│   │   └── rate_limiter.py          # Throttling de requests
│   └── schemas/
│       ├── avatar.py                # Pydantic models avatar
│       ├── stream.py                # Pydantic models stream
│       └── telemetry.py             # Pydantic models métricas
│
├── core/
│   ├── orchestrator.py              # Bucle principal sync frames+audio
│   ├── input_capture.py             # Captura A/V nativa desde Webcam
│   ├── frame_pipeline.py            # Pipeline de procesamiento de frames
│   ├── audio_pipeline.py            # Pipeline de audio en tiempo real
│   ├── config.py                    # Configuración centralizada
│   └── logging/
│       ├── logger.py                # Logger con rotación
│       ├── error_tracker.py         # Excepciones + stack traces
│       └── performance_monitor.py   # VRAM, FPS, latencia, temperaturas
│
├── engine_3dgs/
│   ├── renderer.py                  # Rasterizador 3DGS principal
│   ├── scene.py                     # Gestión de escena gaussiana
│   ├── camera.py                    # Cámara virtual 360°
│   ├── gsplat_integration/
│   │   ├── rasterizer.py            # Wrapper gsplat (Apache 2.0)
│   │   ├── point_cloud.py           # Nube de puntos
│   │   └── cuda_ops.py              # Operaciones CUDA custom
│   └── avatar_base/
│       ├── base_avatar.py           # Clase abstracta avatar
│       ├── smplx_rigging/
│       │   ├── skeleton.py          # Esqueleto SMPL-X
│       │   ├── body_model.py        # Modelo paramétrico cuerpo
│       │   ├── hand_model.py        # Modelo MANO (manos)
│       │   └── blend_shapes.py      # Sistema BlendShapes
│       ├── splatting_avatar/
│       │   ├── avatar.py            # SplattingAvatar (MIT)
│       │   ├── triangle_walk.py     # Walking-on-triangles
│       │   └── mesh_binding.py      # Binding gaussianos→malla
│       └── gaussian_avatar/
│           ├── avatar.py            # GaussianAvatar (MIT)
│           ├── monocular_recon.py   # Reconstrucción video mono
│           └── dynamic_modeling.py  # Modelado dinámico humano
│
├── expressiveness/
│   ├── degas_core/
│   │   ├── expression_engine.py     # Motor micro-expresiones
│   │   ├── face_tracker.py          # Tracking facial real-time
│   │   ├── emotion_mapper.py        # Emoción → BlendShapes
│   │   └── calibration.py           # Calibración por usuario
│   └── voice_processing/
│       ├── rvc_v2/
│       │   ├── inference.py         # Inferencia RVC sub-50ms
│       │   ├── model_loader.py      # Carga modelos de voz
│       │   └── audio_buffer.py      # Buffer circular audio
│       └── audio2bs/
│           ├── converter.py         # Audio → BlendShapes
│           ├── lip_sync.py          # Sincronización labial
│           └── emotional_tone.py    # Análisis tono emocional
│
├── physics_bridge/
│   ├── physics_manager.py           # Coordinador de físicas
│   ├── hair_simulation/
│   │   ├── physhead_controller.py   # PhysHead: hebras→gaussianos
│   │   ├── strand_dynamics.py       # Dinámica de hebras
│   │   ├── collision_handler.py     # Colisiones pelo-cuerpo
│   │   └── taichi_bindings.py       # Taichi Lang (Apache 2.0)
│   └── cloth_simulation/
│       ├── xrtailor_controller.py   # XRTailor: mallas dinámicas
│       ├── garment_manager.py       # Gestión de prendas
│       ├── collision_resolver.py    # Colisiones tela-cuerpo
│       └── swift_mode.py            # Optimizador <33ms
│
├── persistence/
│   ├── identity_anchor.py           # Anclaje de identidad
│   ├── liveavatar_aas/
│   │   ├── attention_sink.py        # Adaptive Attention Sink
│   │   ├── identity_comparator.py   # Comparador estado vs base
│   │   └── checkpoint_manager.py    # Checkpoints periódicos
│   └── drift_correction/
│       ├── detector.py              # Detección de drift
│       ├── corrector.py             # Corrección automática
│       └── metrics.py               # Métricas de estabilidad
│
├── optimization/
│   ├── vram_manager.py              # Gestión global VRAM
│   ├── quantization/
│   │   ├── fp8_quantizer.py         # Cuantización FP8
│   │   ├── gguf_converter.py        # Conversión GGUF
│   │   └── precision_scheduler.py   # Scheduling dinámico precisión
│   └── dynamic_pruning/
│       ├── opacity_pruner.py        # Gaussianos baja opacidad
│       ├── visibility_culler.py     # Culling por frustum
│       └── lod_manager.py           # Level-of-Detail adaptativo
│
└── models/                          # (gitignored) Modelos descargados
    ├── .gitkeep
    ├── smplx/
    ├── rvc/
    └── checkpoints/
```

**Responsabilidad**: Orquestación de todo el pipeline de IA. El `orchestrator.py` sincroniza frames y audio en un bucle de alta frecuencia. Cada dominio (expresividad, físicas, persistencia) está aislado siguiendo DDD.

---

## 3. Backend Mojo (mojo/) — Kernels GPU

```
mojo/
├── README.md
├── kernels/
│   ├── __init__.mojo
│   ├── physics/
│   │   ├── __init__.mojo
│   │   ├── hair_solver.mojo         # Solver matemático PhysHead
│   │   ├── cloth_collisions.mojo    # Solver colisiones XRTailor
│   │   └── constraint_solver.mojo   # Solver restricciones genérico
│   ├── memory/
│   │   ├── __init__.mojo
│   │   ├── tensor_router.mojo       # Ruteo tensores IA↔render
│   │   ├── gpu_allocator.mojo       # Allocator memoria GPU
│   │   └── buffer_pool.mojo         # Pool buffers reutilizables
│   └── math/
│       ├── __init__.mojo
│       ├── quaternion.mojo          # Rotaciones
│       ├── sph_harmonics.mojo       # Armónicos esféricos (3DGS)
│       └── matrix_ops.mojo          # Operaciones SIMD
├── bindings/
│   ├── python_bridge.py             # FFI Mojo→Python
│   └── types.py                     # Tipos compartidos
└── tests/
    └── test_kernels.mojo
```

**Responsabilidad**: Kernels de cómputo puro compilados a GPU. Hasta 35,000x más rápido que Python equivalente. Separación estricta: Mojo solo hace matemáticas y memoria, Python orquesta.

---

## 4. Shared Memory — Zero-Copy (Geyser)

```
shared_memory/
├── README.md
├── geyser_linux/
│   ├── Cargo.toml
│   ├── src/
│   │   ├── lib.rs                   # Librería Geyser
│   │   ├── vulkan_interop.rs        # Shared memory Vulkan
│   │   ├── opengl_interop.rs        # Shared memory OpenGL
│   │   └── frame_buffer.rs          # Buffer de frames compartido
│   └── tests/
│       └── integration_test.rs
├── protocols/
│   ├── frame_format.py              # Definición formato frame
│   └── handshake.py                 # Protocolo handshake
└── benchmarks/
    └── latency_test.py              # Tests latencia zero-copy
```

**Responsabilidad**: Compartir texturas GPU directamente entre backend (Mojo/Python) y frontend (Tauri) sin pasar por CPU. Elimina el cuello de botella de copia de frames.

---

## 5. Infraestructura de Soporte

```
scripts/
├── start.sh                         # Arranque Linux
├── start.bat                        # Arranque Windows
├── build_pipeline.sh                # Compilación + rsync
├── setup_models.py                  # Descarga modelos desde HuggingFace
└── gpu_check.py                     # Diagnóstico GPU/VRAM

config/
├── default.yaml                     # Config por defecto
├── hardware_profiles/
│   ├── rtx_5070.yaml                # 12GB VRAM
│   ├── rtx_3060.yaml                # 12GB VRAM
│   └── rtx_4090.yaml                # 24GB VRAM
└── streaming/
    └── obs_virtual_cam.yaml         # Config cámara virtual OBS

docs/
├── architecture.md                  # Documentación de arquitectura
├── setup_guide.md                   # Guía de instalación
├── api_reference.md                 # Referencia API
└── hardware_requirements.md         # Requisitos de hardware

logs/                                # (gitignored)
├── .gitkeep
├── app.log                          # Log rotativo general
├── gpu_memory.log                   # Consumo VRAM
└── security_audit.log               # Accesos y validaciones
```

---

## Flujo de Datos Principal

```
┌─────────────┐    IPC     ┌──────────────┐   FastAPI   ┌──────────┐
│  Frontend   │◄──────────►│   Tauri v2   │◄───────────►│  py/     │
│  Vue 3 +    │            │   (Rust)     │             │ FastAPI  │
│  Pinia      │            │              │             │          │
└─────────────┘            └──────┬───────┘             └────┬─────┘
                                  │                          │
                          ┌───────▼───────┐          ┌───────▼───────┐
                          │ shared_memory/│          │    mojo/      │
                          │   Geyser      │◄────────►│   Kernels     │
                          │  Zero-Copy    │          │   GPU         │
                          └───────────────┘          └───────────────┘
```

1. **Usuario** interactúa con Vue 3 en el WebView de Tauri
2. **Tauri IPC** (Rust) enruta comandos al backend Python via FastAPI local
3. **Orchestrator** (py/) coordina el pipeline: captura → IA → render
4. **Mojo kernels** ejecutan cómputos pesados (físicas, routing de tensores)
5. **Geyser** transmite frames renderizados directamente a la GPU del frontend
6. **Zero-Copy**: el frame aparece en el viewport sin pasar por CPU

---

## Stack Tecnológico

| Componente | Tecnología | Licencia | Función |
|---|---|---|---|
| Renderizado 3D | gsplat / SplattingAvatar | Apache 2.0 / MIT | Fotorealismo 360° a 100+ FPS |
| Micro-expresiones | DEGAS | MIT-friendly | Expresividad facial extrema |
| Física de Cabello | PhysHead + Taichi Lang | Apache 2.0 | Hebras dinámicas con colisión |
| Física de Tela | XRTailor | Apache 2.0 | Arrugas y colisiones <33ms |
| Voz en Vivo | RVC v2 | MIT | Clonación emocional sub-50ms |
| Persistencia 1h+ | LiveAvatar (AAS) | Apache 2.0 | Cero drift de identidad |
| Shell Desktop | Tauri v2 | MIT/Apache 2.0 | 30-50MB RAM |
| Kernels GPU | Mojo | Apache 2.0 | 35,000x vs Python |
| Zero-Copy | Geyser (Rust) | FOSS | Vulkan/OpenGL shared memory |

---

## Principios de Diseño

1. **100% Local** — Sin dependencias cloud, sin bloqueos de contenido
2. **DDD Estricto** — Cada dominio (cabello, tela, voz, expresiones) aislado
3. **Zero-Copy** — Frames nunca pasan por CPU entre render y display
4. **VRAM-Aware** — Cuantización FP8/GGUF + pruning dinámico para 8-16GB
5. **Persistencia** — Identity Anchoring previene colapso en lives de 2.7h+
6. **FOSS Total** — Todo el stack bajo MIT/Apache 2.0

---

## 📋 Roadmap y Registro de Tareas

A continuación, se detalla el plan de acción en un orden lógico para la implementación del sistema. 

**Leyenda de Estado:**
- 🟢 `[x]` **Implementado y funcional**
- 🟡 `[~]` **Estructura/Scaffolding creado** (archivos base vacíos o semi-configurados)
- 🔴 `[ ]` **Pendiente de implementación**

### Fase 1: Infraestructura y Entorno ✅
- 🟢 `[x]` Diseño de Arquitectura Soberana (`ia.md`, `info.txt`)
- 🟢 `[x]` Creación de la estructura de directorios (Scaffolding global completo)
- 🟢 `[x]` Automatización del entorno en Windows (`scripts/start.bat`)
- 🟢 `[x]` `.gitignore` configurado (Node, Python, Rust, logs, modelos)
- 🟡 `[~]` Archivos base para configuración (`config/default.yaml`, perfiles de hardware)

### Fase 2: Frontend Base (Tauri v2 + Vue 3) ✅
- 🟢 `[x]` Configuración de Tauri v2 (`tauri.conf.json`, `Cargo.toml`, `capabilities/default.json`)
- 🟢 `[x]` Entry point Rust con IPC command base (`lib.rs` + `main.rs`)
- 🟢 `[x]` Configuración de Vite y dependencias de Vue (`package.json`, `vite.config.js`)
- 🟢 `[x]` Inicialización de Vue 3, Pinia y Router (`src/main.js`, `src/router/`)
- 🟢 `[x]` Implementación del Sistema de Diseño CSS (`assets/styles/main.css`)
- 🟢 `[x]` **CameraView.vue** — Cámara fullscreen via `getUserMedia` con estados de error/loading
- 🟡 `[~]` Componentes Layout Base (`AppSidebar.vue`, `AppHeader.vue`) — placeholder
- 🟡 `[~]` Vistas futuras (`DashboardView.vue`, `StreamView.vue`) — placeholder

### Fase 3: Backend Base (FastAPI) ✅
- 🟢 `[x]` Configuración de entorno Python (`requirements.txt`)
- 🟢 `[x]` FastAPI app factory con CORS (`api/app.py`)
- 🟢 `[x]` Health check endpoint (`api/routes/health.py`)
- 🟢 `[x]` Entry point con uvicorn (`main.py`)
- 🟡 `[~]` Estructura DDD para módulos futuros (core, engine_3dgs, etc.)

### Fase 4: Core de Renderizado (3D Gaussian Splatting)
- 🔴 `[ ]` Configuración del entorno de renderizado (`engine_3dgs/renderer.py`)
- 🔴 `[ ]` Integración de la librería `gsplat` (Wrapper `rasterizer.py`)
- 🔴 `[ ]` Gestión de cámara virtual 360° (`camera.py`)
- 🔴 `[ ]` Implementación de modelo 3DGS con esqueleto (`smplx_rigging/skeleton.py`)
- 🔴 `[ ]` Implementación base `SplattingAvatar` (Walking-on-triangles, `avatar.py`)
- 🔴 `[ ]` Componente Frontend: `AvatarPreview.vue` (Canvas receptor de imagen 3D)

### Fase 5: Memoria Compartida (Zero-Copy Interop)
- 🔴 `[ ]` Librería Rust Geyser (`shared_memory/geyser_linux/src/lib.rs`)
- 🔴 `[ ]` Bridge Tauri-Geyser (`gpu_interop/geyser_bridge.rs`)
- 🔴 `[ ]` Interfaz Vulkan/OpenGL para inyección de texturas directas
- 🔴 `[ ]` Comunicación Python → Textura Compartida
- 🔴 `[ ]` Visualización final en Canvas del Frontend a 100+ FPS sin paso por CPU

### Fase 6: Físicas Avanzadas (Mojo + Python)
- 🔴 `[ ]` Setup de entorno y compilación de Mojo (`mojo/kernels/__init__.mojo`)
- 🔴 `[ ]` Kernels Mojo para aceleración matemática y tensores (`tensor_router.mojo`)
- 🔴 `[ ]` Integración de llamadas Mojo desde Python (`bindings/python_bridge.py`)
- 🔴 `[ ]` Simulación de cabello con PhysHead/Taichi (`hair_simulation/physhead_controller.py`)
- 🔴 `[ ]` Simulación de ropa dinámica con XRTailor (`cloth_simulation/xrtailor_controller.py`)
- 🔴 `[ ]` Componentes de control en el Frontend (`HairControls.vue`, `ClothControls.vue`)

### Fase 7: Expresividad, Voz y Micro-expresiones
- 🔴 `[ ]` Setup de clúster de clonación de voz RVC v2 (`voice_processing/rvc_v2/inference.py`)
- 🔴 `[ ]` Buffer de audio circular de baja latencia (`audio_buffer.py`)
- 🔴 `[ ]` Modelo de traducción Audio a BlendShapes (`audio2bs/converter.py`)
- 🔴 `[ ]` Integración de micro-expresiones con DEGAS (`expression_engine.py`)
- 🔴 `[ ]` Panel de control de audio en Frontend (`VoicePanel.vue`, `AudioMeter.vue`)

### Fase 8: Persistencia de Identidad y Optimización (Live 1h+)
- 🔴 `[ ]` Estrategia AAS (Adaptive Attention Sink) para Identity Anchoring (`liveavatar_aas/attention_sink.py`)
- 🔴 `[ ]` Corrector de colapso/drift automático en el flujo de video (`drift_correction/corrector.py`)
- 🔴 `[ ]` Cuantización GGUF/FP8 dinámica para limitación de VRAM (`quantization/fp8_quantizer.py`)
- 🔴 `[ ]` Culling y pruning dinámico de gaussianos para ahorrar memoria (`opacity_pruner.py`)
- 🔴 `[ ]` Panel de Telemetría en el Frontend (`StreamMetrics.vue` monitoreando VRAM y FPS)
