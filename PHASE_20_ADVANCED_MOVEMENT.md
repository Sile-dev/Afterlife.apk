# Phase 20 — Advanced Movement (v2.4.0)

This milestone adds prototype movement actions to the existing offline, single-player Godot project.

## Added
- On-foot jump action with a simple upward impulse and gravity.
- Toggle crouch action with reduced movement speed.
- Crouched walking/idle animation state labels and a basic crouch pose for the procedural placeholder rig.
- Jump automatically exits crouch.
- Jump and crouch are disabled while driving.

## Controls
- Landscape touch HUD: JUMP and CROUCH: ON/OFF buttons on the right action stack.
- Existing movement joystick, camera drag, sprint, aim, attack and vehicle controls remain.

## Limitations
These are prototype mechanics using the existing procedural low-poly character. There is no authored animation clip, motion capture, vaulting, prone movement, or production character rig yet. Godot runtime and Android device testing remain required. The game remains offline-only; no network or multiplayer systems are included.
