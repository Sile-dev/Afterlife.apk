# AFTERLIFE v2.2.0 — Character & Animation Upgrade

## Implemented in this prototype
- Replaced the player's single capsule visual with a lightweight articulated humanoid made from separate torso, head, hair, arm, hand, leg and shoe meshes.
- Added simple procedural arm and leg swing for walking and sprinting.
- Added a basic attack arm pose.
- Replaced resident capsule visuals with smaller articulated humanoid figures and procedural walking cycles.
- Kept the existing CharacterBody3D collision shape, third-person camera, landscape controls and GL Compatibility renderer.
- Uses built-in primitive meshes only; no external model downloads are required.

## Limitations
This is a low-poly placeholder rig, not a realistic production character. It has no detailed face, skin textures, skeletal retargeting, motion-captured animation, clothing simulation or polished combat animation. The procedural animation is intended as a foundation until proper optimized character assets can be imported.

## Project constraints
- Offline, single-player only.
- Android-first, landscape orientation.
- Designed with low-end device performance in mind, but must be profiled on the target phone.

## Validation status
Godot executable was not available in the packaging environment, so editor/runtime validation and Android device testing remain pending.
