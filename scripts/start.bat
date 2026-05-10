@echo off
setlocal enabledelayedexpansion
title Spirit - Inicio Automatico

echo.
echo  +======================================================+
echo  ^|          Spirit  -  Realtime Avatar Studio          ^|
echo  ^|      Humanos Digitales 360 en Tiempo Real          ^|
echo  +======================================================+
echo.

:: ── Directorio base ──
set "BASE_DIR=%~dp0.."
pushd "%BASE_DIR%"
set "BASE_DIR=%CD%"

:: ═══════════════════════════════════════════════
:: 1. VERIFICAR PYTHON 3.11 (Para motor de IA y 3DGS)
:: ═══════════════════════════════════════════════
echo [*] Verificando Python 3.11...
set PYTHON_CMD=
py -3.11 --version >nul 2>&1
if !errorlevel! equ 0 (
    set PYTHON_CMD=py -3.11
) else (
    python --version 2>&1 | findstr "3.11" >nul
    if !errorlevel! equ 0 (
        set PYTHON_CMD=python
    ) else (
        echo [Advertencia] Python 3.11 no fue detectado en el sistema.
        echo Intentando instalar Python 3.11 de forma automatica usando winget...
        winget install -e --id Python.Python.3.11 --silent --accept-package-agreements --accept-source-agreements
        echo.
        echo Si la instalacion fallo o se quedo pegada, por favor descarga Python 3.11 desde python.org
        echo Nota: Si se acaba de instalar, quizas debas cerrar esta ventana y dar doble clic en start.bat nuevamente.
        set PYTHON_CMD=py -3.11
    )
)

for /f "tokens=*" %%v in ('!PYTHON_CMD! --version 2^>nul') do echo [+] %%v detectado.

:: ═══════════════════════════════════════════════
:: 2. VERIFICAR NODE.JS
:: ═══════════════════════════════════════════════
echo.
echo [*] Verificando Node.js...
where node >nul 2>&1
if !errorlevel! neq 0 (
    echo [X] Node.js no encontrado. Instala Node.js 18+ y asegurate de agregarlo al PATH.
    echo     Descarga: https://nodejs.org/
    pause
    exit /b 1
)
for /f "tokens=*" %%v in ('node --version 2^>nul') do echo [+] Node.js %%v detectado.

:: ═══════════════════════════════════════════════
:: 3. VERIFICAR RUST/CARGO
:: ═══════════════════════════════════════════════
echo.
echo [*] Verificando Rust/Cargo...
set "CARGO_FOUND=0"
where cargo >nul 2>&1
if !errorlevel! equ 0 (
    set "CARGO_FOUND=1"
) else (
    if exist "%USERPROFILE%\.cargo\bin\cargo.exe" (
        set "PATH=%USERPROFILE%\.cargo\bin;!PATH!"
        set "CARGO_FOUND=1"
        echo [+] Cargo encontrado en %%USERPROFILE%%\.cargo\bin, agregado al PATH.
    )
)
if "!CARGO_FOUND!"=="0" (
    echo [X] Rust/Cargo no encontrado. Instalando rustup automaticamente...
    echo     Descargando rustup-init.exe...
    powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri 'https://win.rustup.rs/x86_64' -OutFile '%TEMP%\rustup-init.exe'"
    if not exist "%TEMP%\rustup-init.exe" (
        echo [X] Error descargando rustup. Instala Rust manualmente: https://rustup.rs/
        pause
        exit /b 1
    )
    echo [+] Ejecutando rustup-init.exe -y ...
    "%TEMP%\rustup-init.exe" -y
    set "PATH=%USERPROFILE%\.cargo\bin;!PATH!"
    where cargo >nul 2>&1
    if !errorlevel! neq 0 (
        echo [X] Cargo sigue sin ser encontrado despues de instalar Rust.
        echo     Reinicia la terminal y ejecuta start.bat de nuevo.
        pause
        exit /b 1
    )
)
for /f "tokens=*" %%v in ('cargo --version 2^>nul') do echo [+] %%v detectado.

:: ═══════════════════════════════════════════════
:: 4. ENTORNO VIRTUAL PYTHON (py/)
:: ═══════════════════════════════════════════════
echo.
echo [*] Preparando entorno virtual Python...
if not exist "%BASE_DIR%\py\venv\Scripts\activate.bat" (
    echo [+] Creando entorno virtual en py\venv ^(Esto toma un momento^)...
    !PYTHON_CMD! -m venv "%BASE_DIR%\py\venv"
) else (
    echo [+] Entorno virtual py\venv detectado.
)

:: Activar venv
echo [+] Activando el entorno...
call "%BASE_DIR%\py\venv\Scripts\activate.bat"

:: Determinar ejecutable de Python dentro del venv
if exist "%BASE_DIR%\py\venv\Scripts\python.exe" (
    set "VENV_PY=%BASE_DIR%\py\venv\Scripts\python.exe"
) else (
    set "VENV_PY=!PYTHON_CMD!"
)

:: Instalar dependencias si requirements.txt tiene contenido
for %%A in ("%BASE_DIR%\py\requirements.txt") do (
    if %%~zA gtr 0 (
        if not exist "%BASE_DIR%\py\venv\.requirements_installed" (
            echo [+] Instalando dependencias Python...
            "!VENV_PY!" -m pip install --upgrade pip -q
            "!VENV_PY!" -m pip install -r "%BASE_DIR%\py\requirements.txt" -q
            if !errorlevel! equ 0 (
                echo done > "%BASE_DIR%\py\venv\.requirements_installed"
            ) else (
                echo [X] Hubo un error al instalar los requisitos.
                pause
                exit /b 1
            )
        ) else (
            echo [+] Dependencias Python previamente instaladas.
        )
    ) else (
        echo [+] requirements.txt vacio, saltando instalacion de dependencias.
    )
)

:: ═══════════════════════════════════════════════
:: 5. DEPENDENCIAS NODE (tauri/)
:: ═══════════════════════════════════════════════
echo.
echo [*] Preparando dependencias del Frontend (tauri/)...
if exist "%BASE_DIR%\tauri\package.json" (
    if not exist "%BASE_DIR%\tauri\node_modules" (
        echo [+] Instalando dependencias npm...
        pushd "%BASE_DIR%\tauri"
        call npm install
        popd
    ) else (
        echo [+] node_modules detectado.
    )
) else (
    echo [~] tauri\package.json no configurado aun. Saltando npm install.
)

:: ═══════════════════════════════════════════════
:: 6. LANZAR BACKEND (py/)
:: ═══════════════════════════════════════════════
echo.
echo -----------------------------------------------
echo  Lanzando servicios...
echo -----------------------------------------------
echo.

:: Matar procesos anteriores de Spirit en el puerto 8000
echo [+] Liberando puerto 8000 si estaba en uso...
for /f "tokens=5" %%a in ('netstat -aon ^| findstr :8000 ^| findstr LISTENING') do (
    if "%%a" neq "0" taskkill /F /PID %%a >nul 2>&1
)

:: Verificar si main.py tiene contenido real
set "BACKEND_READY=0"
for %%A in ("%BASE_DIR%\py\main.py") do (
    if %%~zA gtr 30 set "BACKEND_READY=1"
)

if "!BACKEND_READY!"=="1" (
    echo [+] Iniciando Backend Python en nueva ventana...
    start "Spirit Backend" /D "%BASE_DIR%\py" cmd /k "call venv\Scripts\activate.bat && "!VENV_PY!" main.py"
    :: Esperar a que el backend inicie
    echo [+] Esperando que el backend este listo...
    timeout /t 3 >nul
) else (
    echo [~] Backend - py\main.py aun no implementado. Saltando.
)

:: ═══════════════════════════════════════════════
:: 7. LANZAR FRONTEND (tauri/)
:: ═══════════════════════════════════════════════
set "FRONTEND_READY=0"
if exist "%BASE_DIR%\tauri\node_modules" (
    if exist "%BASE_DIR%\tauri\src-tauri\tauri.conf.json" (
        :: Verificar que tauri.conf.json tiene contenido real (no solo {})
        for %%A in ("%BASE_DIR%\tauri\src-tauri\tauri.conf.json") do (
            if %%~zA gtr 10 set "FRONTEND_READY=1"
        )
    )
)

if "!FRONTEND_READY!"=="1" (
    echo [+] Liberando puerto 5173 ^(Vite^) si estaba en uso por una ejecucion anterior...
    for /f "tokens=5" %%a in ('netstat -aon ^| findstr :5173') do (
        if "%%a" neq "0" taskkill /F /PID %%a >nul 2>&1
    )
    echo [+] Iniciando Frontend Tauri en nueva ventana...
    echo     ^(La primera compilacion de Rust puede tomar varios minutos^)
    pushd "%BASE_DIR%\tauri"
    start "Spirit Frontend" cmd /k "npm run tauri:dev"
    popd
) else (
    echo [~] Frontend - tauri aun no configurado. Saltando.
)

:: ═══════════════════════════════════════════════
:: 8. RESUMEN
:: ═══════════════════════════════════════════════
echo.
echo  +======================================================+
echo  ^|                 Estado del Sistema                  ^|
echo  +======================================================+
if "!BACKEND_READY!"=="1" (
    echo  ^|  [OK] Backend Python         -^> http://localhost:8000 ^|
) else (
    echo  ^|  [--] Backend Python         -^> Pendiente            ^|
)
if "!FRONTEND_READY!"=="1" (
    echo  ^|  [OK] Frontend Tauri         -^> Compilando...        ^|
) else (
    echo  ^|  [--] Frontend Tauri         -^> Pendiente            ^|
)
echo  +======================================================+
echo  ^|                                                      ^|
echo  ^|  La primera compilacion de Rust toma ~2-5 minutos.  ^|
echo  ^|  La ventana de Tauri se abrira automaticamente.      ^|
echo  ^|                                                      ^|
echo  +======================================================+
echo.

:: Cerrar ventana principal
echo [+] Cerrando esta ventana en 8 segundos...
timeout /t 8 >nul
exit
