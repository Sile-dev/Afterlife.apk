# AFTERLIFE — Phase 1: Third-person movement foundation

**Target:** GTA IV-inspired visual scale with modern, responsive third-person movement.
**First playable area:** Port Harcourt blockout.
**Device target:** Android landscape; low-end devices require reduced detail and effects.

## Movement feel
- Camera-relative movement: forward follows the camera direction.
- Smooth acceleration and deceleration rather than instant full-speed movement.
- Character turns toward the direction of travel.
- Sprint is a held action, with a higher movement-speed target.
- Camera follows behind the player and can orbit by dragging on the right side of the screen.
- Combat input is separated from movement and has a short cooldown.

## Animation requirements for the real character
The current capsule is only a temporary test object. It is not the final player character and does not contain human anatomy or animation.

The production character must be a properly rigged 3D human model with a humanoid skeleton and animation clips:
- `idle`
- `walk`
- `run`
- `sprint` (optional separate clip)
- `turn_left` and `turn_right` (optional)
- `attack`
- `hit_react`
- `fall` / `get_up`

The movement script contains an AnimationPlayer hook. When the rigged character is ready, connect its AnimationPlayer to `character_animator` and use the clip names above. For genuinely convincing movement, clips must be authored or licensed for the actual rig; code alone cannot create realistic human motion.

## Combat requirements for the next milestone
- Light attack combo with timed input windows.
- Block and dodge.
- Hit reactions and knockback driven by animation/root motion.
- Collision checks in front of the character, not deleting an NPC on contact.
- Health and damage values.
- Distinct unarmed and armed combat states.

## Mobile controls target
- Left thumb: virtual movement joystick.
- Right thumb: camera orbit by dragging.
- Right-side buttons: attack, block, dodge, sprint and interact.
- Landscape orientation only.

The current build has directional movement buttons and a sprint hold button; a proper analogue joystick and dedicated combat buttons are still to be implemented.

## Honest status of this milestone
Implemented in the starter project:
- acceleration and deceleration;
- camera-relative movement;
- smooth character turning;
- held sprint;
- right-side touch-drag camera orbit;
- basic animation-name hook;
- a basic proximity hit test.

Not yet implemented:
- realistic rigged human model;
- actual walk/run/fight animation clips;
- true combat physics, combo chains, blocking or dodging;
- production-quality city art, vehicles or character materials.

Do not describe the current capsule/blockout as realistic graphics. It is a movement test foundation only.


## Version 0.4.0 implementation update
- Replaced the four directional movement buttons with a virtual analogue-style joystick on the lower-left side of the landscape HUD.
- Added a dedicated right-middle touch-drag zone to orbit the third-person camera.
- Kept the lower-right action buttons outside the camera-look zone.
- Adjusted movement acceleration and stopping response.

This is an early source-code milestone. It still uses a capsule placeholder and has not been validated in the Godot editor or on a physical Android device. The next step is a rigged character with real animation clips, followed by camera collision and combat aiming.


## Version 0.5.0 character prototype update
- Replaced the single capsule visual with a multi-part humanoid blockout: torso, neck, head, hair cap, arms, hands, legs and shoes.
- Added independent shoulder and hip pivots for articulated movement.
- Added procedural idle sway, alternating arm/leg locomotion, light torso bob and a basic attack-arm motion.
- Retained the lower-left virtual joystick and right-side camera drag from version 0.4.0.

This is not yet a realistic human asset or a true imported skeletal rig. It uses primitive meshes and procedural pivot animation. The next character-art pass must add a detailed licensed/custom model, real skeleton, textures, facial detail and authored animation clips. The source has not yet been validated in Godot or on a device.
