# AFTERLIFE v2.5.0 — Advanced Combat Prototype

Offline single-player combat controls added to the landscape HUD:
- Dodge: a short directional burst using the current movement input, or forward if standing still. Cooldown: 1.1 seconds.
- Block: toggles a guard stance indicator and cancels aiming/sprinting while active.
- Existing attack/aim actions remain available.

This is an early control prototype. There is not yet a complete enemy combat AI, authored dodge/block animation, or damage mitigation system. The current NPCs do not attack the player, so block is currently a stance/control state rather than a tested damage-reduction mechanic. The dodge animation name falls back to the existing procedural animation handling until a dedicated animation is authored.

All features are local/offline. No network code or online dependency is introduced.
