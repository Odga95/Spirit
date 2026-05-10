// Spirit — Tauri Library
// Configuración de la aplicación, plugins y comandos IPC.

use tauri::Manager;

/// Comando IPC: verificar estado del sistema
#[tauri::command]
fn get_system_status() -> serde_json::Value {
    serde_json::json!({
        "status": "ok",
        "version": env!("CARGO_PKG_VERSION"),
        "phase": "camera-only"
    })
}

/// Configurar y ejecutar la aplicación Tauri
pub fn run() {
    tauri::Builder::default()
        .plugin(tauri_plugin_shell::init())
        .invoke_handler(tauri::generate_handler![
            get_system_status
        ])
        .setup(|app| {
            // Log de inicio
            let window = app.get_webview_window("main").unwrap();
            println!("[Spirit] Ventana principal creada: {:?}", window.title());
            println!("[Spirit] Fase actual: Camera Only");
            Ok(())
        })
        .run(tauri::generate_context!())
        .expect("Error al iniciar Spirit");
}
