# Changelog - BurgerBoy

## [0.1.0] - 2026-12-01 (Fase 1: Base Jugable y Movimiento)
### Added
- Estructura inicial del proyecto en Godot 4.7.2 (`1280x720`) y escena base `MainLevel`.
- Controlador de `Player` con movimiento en 4 direcciones, animaciones sincronizadas (`idle` / `walk` / `hold`) y pivote de interacción.
- Sistema base de estaciones interactuables (`BaseStation`) con resaltado de proximidad.
- Sistema de ítems fuertemente tipado mediante recursos `ItemData` (`.tres`) con soporte de estados (`DEFAULT`, `RAW`, `COOKED`, `BURNT`).
- Menú radial genérico (`RadialMenu`) de 1 a 4 opciones y estación dispensadora configurable (`DispenserStation`).