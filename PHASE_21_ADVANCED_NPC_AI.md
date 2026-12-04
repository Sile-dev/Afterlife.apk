# Phase 21 — Advanced NPC AI (v2.6.0)

This milestone adds lightweight, offline NPC reactions to the existing procedural prototype.

## Implemented
- Civilians move away when the player is nearby and visibly aiming or has an active wanted level.
- Civilian wandering resumes after the threat is no longer nearby.
- Rival faction members respond to an aiming player or a higher wanted level by approaching cautiously, stopping at a short distance, and facing the player.
- Members of the player's joined faction do not use the rival warning behaviour.
- Existing patrol movement and territory warnings remain.

## Prototype limits
- No weapon use, coordinated squad tactics, cover navigation, pathfinding, or tactical combat is implemented.
- NPCs use simple distance checks and direct movement; they may pass through obstacles.
- Behaviours are local and offline; no network or account features are included.
- This source update has not been run in Godot or profiled on the Redmi 9A.
