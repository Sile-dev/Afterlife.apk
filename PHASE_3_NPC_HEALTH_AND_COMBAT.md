# AFTERLIFE — Phase 3: NPC Health & Combat Prototype

**Version:** 0.7.0

## Implemented
- Each resident starts with 100 health points.
- Close-range attack applies 40 damage; aimed attack applies 34 damage.
- Aimed target selection uses a tighter forward-facing cone and longer range.
- A successful hit triggers a short red hit flash, knockback and stagger movement.
- A floating health label appears after the first hit.
- NPCs are removed from the prototype scene when health reaches zero.
- Brief combat feedback displays damage, target down, or no target in range.

## Still missing
This is not a complete combat system. There are no firearm/projectile models, ammunition, reloads, weapon inventory, enemy decision-making, cover, ragdoll physics, police response, mission combat, multiplayer synchronisation or persistent NPC state. The temporary red flash material is a basic visual cue.

## Performance and validation
The crowd remains a small procedural test group. NPC health labels are hidden until a resident is hit. This source has not been run in the Godot editor or tested on the Redmi 9A, so syntax/runtime and device performance validation remain outstanding.
