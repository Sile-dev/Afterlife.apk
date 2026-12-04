# Phase 17 — Visual Foundation Pass (v2.1.0)

## Implemented in source
- Filmic environment tone mapper.
- Atmospheric fog with low density for distant geometry.
- Directional sun shadows, limited to 90 metres to control cost.
- Sidewalk strips and collision support around the central junction.

## Next art-production requirements
1. Replace primitive player mesh with a licensed/owned humanoid rig and retargeted animations.
2. Replace placeholder cars with optimized low-poly vehicle models and LODs.
3. Build modular facade kits, window meshes and material atlases.
4. Add district-specific props and vegetation.
5. Profile draw calls, memory and frame time on target Android hardware.

## Performance note
The Redmi 9A is an entry-level target. Keep GL Compatibility, modest shadow distance, low-poly meshes, limited real-time lights, and distance-based NPC activation. A GTA IV-level visual target cannot be promised on this device; use scalable quality settings and test on hardware.
