# AFTERLIFE v1.8.0 — Advanced City Life

Offline single-player prototype milestone.

## Implemented in source
- Compressed day/night clock (one in-game hour per real minute).
- Directional sun energy and ambient-light energy adjust with time of day.
- Time and weather-state label appears on the landscape HUD.
- Lightweight weather-state rotation: CLEAR → CLOUDY → LIGHT RAIN → CLEAR.
- Resident NPCs use varied walk speeds, pause briefly, change direction occasionally, and turn toward their walking direction.
- World clock and current weather state are included in the local save file.

## Prototype limitations
- Weather is currently a lightweight state/lighting prototype; there are no rain particle effects, wet-road shaders, thunder, or weather-specific traffic behaviour yet.
- NPC routines are simple ambient wandering, not full schedules, jobs, or daily routines.
- Buildings remain blockout geometry; this milestone does not add detailed enterable interiors.
- Performance and GDScript parsing have not been verified in the Godot editor or on a physical Android device.

## Project direction
AFTERLIFE remains offline-only single-player. No online accounts, multiplayer, matchmaking, or server dependencies are included.
