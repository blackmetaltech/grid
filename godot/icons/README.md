# The GRID icon

A transmission tower in pale steel on a black tile. Four amber lamps hang where the
conductors meet the crossarms, the conductors sag away to both sides, and a dusk glow
rises from the foot. The tower is the one shape that says "power grid" at 48 px; the
amber is the game's accent (`#f2b705`) and the colour of a lit window in the game.

A second idea, a 3x3 block of windows with some gone dark, was drawn and dropped: at
48 px it reads as an app drawer, not as a game.

## Files

| File | Use |
|---|---|
| `icon.svg` | The master. `../icon.svg` is the same file: `config/icon` and the macOS preset point at it. |
| `icon_48…512.png` | Rendered tiles for stores, sites and docs. |
| `icon.ico`, `icon.icns` | Windows (`application/icon` in the Windows preset) and macOS packaging. |
| `android_main_192.png` | `launcher_icons/main_192x192`, for launchers older than Android 8. |
| `android_adaptive_foreground_432.png` | `launcher_icons/adaptive_foreground_432x432`. The tower and its lamps lie inside the 66 dp circle; only the conductors run past it. |
| `android_adaptive_background_432.png` | `launcher_icons/adaptive_background_432x432`. |
| `android_adaptive_monochrome_432.png` | `launcher_icons/adaptive_monochrome_432x432`, the themed icon of Android 13 and later. |

`icons/*` is left out of every export pack; the exporters read these files from disk.

## To rebuild

    pip install cairosvg pillow
    python3 godot/icons/build.py

The drawing is in `build.py`. It uses gradients only, no filters, so Godot's own SVG
loader draws it the same way.

The Windows preset has `application/modify_resources=false`, so the `.exe` keeps the
engine's icon until that is turned on.
