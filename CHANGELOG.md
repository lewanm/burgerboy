# Changelog - BurgerBoy

## [0.2.0] - 2026-12-14 (Fase 2: Cocina, Armado y Modelo de Pedidos)
### Added
- **Modelo de Datos de Pedidos (`2.1`):**
  - `ItemData` extendido con cálculo recursivo de precio (`get_total_price`) y saciedad (`get_total_satiety`) mediante `sub_items` para ítems compuestos (`assembled_burger` y `order_bag`).
  - `BurgerRecipeData` para definir recetas de hamburguesas, calcular su valor total y validar combinaciones independientes del orden de apilado.
  - `OrderData` con validación completa de bolsas de pedido (`matches_bag`) y generación aleatoria de órdenes (`create_random_order`).
- **Estaciones de Cocción y Descarte (`2.2` - `2.4`):**
  - Estación de Plancha (`GrillStation`) y Freidora (`FryerStation`) con temporizadores de cocción, progresión visual de estados (`RAW` $\rightarrow$ `COOKED` $\rightarrow$ `BURNT`) y barras de progreso.
  - Tacho de basura (`TrashStation`) para descartar ítems individuales, quemados o bandejas/bolsas.
- **Mesa de Armado (`2.5`):**
  - `AssemblyStation` con dos bandejas independientes (`TraySide.LEFT` y `TraySide.RIGHT`), reglas estrictas de armado (pan base, ingredientes cocidos sin duplicados, papas cocidas y bebidas) y empaquetado/desempaquetado en bolsa (`order_bag`).
  - Escena reutilizable `BurgerVisual` (`BurgerVisual.tscn`) con apilado dinámico por capas sincronizado entre la bandeja, el menú radial y las manos del jugador.
- **Menú Radial (`RadialMenu`):**
  - Modo de posiciones fijas (`open_fixed`) de 4 gajos con soporte para opciones deshabilitadas/grisadas.

### Changed
- `Player.set_held_item` actualizado para alternar automáticamente entre el sprite estándar (`HeldItemSprite`) y `BurgerVisual` (`HeldBurgerVisual`) al sostener panes o hamburguesas armadas.
- Posicionamiento del `RadialMenu` centralizado en `_prepare_open` para ubicarse automáticamente sobre el jugador sin duplicar cálculos de offset en cada estación.

## [0.1.0] - 2026-12-01 (Fase 1: Base Jugable y Movimiento)
### Added
- Estructura inicial del proyecto en Godot 4.7.2 (`1280x720`) y escena base `MainLevel`.
- Controlador de `Player` con movimiento en 4 direcciones, animaciones sincronizadas (`idle` / `walk` / `hold`) y pivote de interacción.
- Sistema base de estaciones interactuables (`BaseStation`) con resaltado de proximidad.
- Sistema de ítems fuertemente tipado mediante recursos `ItemData` (`.tres`) con soporte de estados (`DEFAULT`, `RAW`, `COOKED`, `BURNT`).
- Menú radial genérico (`RadialMenu`) de 1 a 4 opciones y estación dispensadora configurable (`DispenserStation`).