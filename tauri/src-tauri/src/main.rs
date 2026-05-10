// Spirit — Tauri v2 Entry Point
// Previene la ventana de consola en Windows (release builds)
#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

fn main() {
    spirit_lib::run();
}
