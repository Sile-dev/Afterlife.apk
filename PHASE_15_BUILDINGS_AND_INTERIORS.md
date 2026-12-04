# Phase 15 — Buildings & Interiors (v1.9.0)

Offline single-player prototype milestone.

## Implemented
- Shop menus now include an ENTER option.
- Entering a shop creates a lightweight interior room with floor, walls, counter, shelves and signage.
- Player is moved into the interior and the third-person camera continues following.
- INTERACT exits the interior and returns the player to the saved exterior position.
- Interior geometry is generated locally at runtime; no network connection or remote assets are used.

## Scope / limitations
This is a reusable interior blockout, not individually modelled mall, hospital, police station, bank or nightclub interiors. Shop interiors currently share the same simple layout. Doors, navigation for NPCs, detailed props, lighting, furnishing, and dedicated interiors for homes and public buildings remain future work. Not yet validated in the Godot editor or on Android hardware.
