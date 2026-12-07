# Slice S6: Schematic Tile IR (`aomaker.tile-ir.v1`)

## 1. Canonical Tile Geometry (`100 x 100` Lattice)
Every component tile occupies a `100 x 100` SVG coordinate box with four cardinal port anchors at `0°` canonical orientation:
* **North `(50, 0)`:** `VCC_DOWN` (supply rail entry)
* **East `(100, 50)`:** `OUT` (signal/collector output)
* **South `(50, 100)`:** `GND_DOWN` (ground/common-emitter return)
* **West `(0, 50)`:** `IN` (signal/base input)

## 2. Rotation & Upright Label Rule
* Each component emits 4 variants (`0°`, `90°`, `180°`, `270°`) using exact integer lattice transforms around `(50, 50)`:
  * `0°`: `(x, y) -> (x, y)`
  * `90°`: `(x, y) -> (100 - y, x)`
  * `180°`: `(x, y) -> (100 - x, 100 - y)`
  * `270°`: `(x, y) -> (y, 100 - x)`
* Text anchor coordinates `(ax, ay)` rotate with the geometry, while `<text>` glyph orientation remains locked at `0°` (upright).

## 3. Public-Domain & Permissive Symbol Sources
* **Wikimedia Commons `Electrical_symbols_library.svg` (`ElCompLib`):** Public Domain (`PD`); snapped to a `7 px` grid with `3.5 px` strokes.
* **`schemdraw` Coordinate Definitions:** MIT License (attribution preserved in `MANIFEST.json`).
