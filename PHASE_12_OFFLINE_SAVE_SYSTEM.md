# AFTERLIFE v1.6.0 — Offline Save System

This milestone keeps AFTERLIFE strictly single-player and offline. No accounts, servers, matchmaking, online multiplayer, cloud saves, or network calls are included.

## Save and continue
- SAVE GAME is available from the pause menu.
- CONTINUE SAVED GAME appears on the title screen when a local save exists.
- Save data is written with Godot FileAccess to `user://afterlife_save.json` on the device.
- Saved fields include character selection, city, health, cash, player position, vehicle condition, active story mission stage, joined faction, faction reputation, faction quest progress, and completed faction missions.
- Save data remains on the same device and is not synced.

## Limitations
- This is a first-pass local save implementation. It does not save every NPC, traffic position, police state, or all world object states.
- Save compatibility across future versions is not guaranteed yet.
- The project has not been run in Godot or tested on a physical Android device.
