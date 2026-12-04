# Phase 7 — Interactive City & NPC Life (v1.1.0)

This milestone adds a first interaction layer to the city blockout:

- INTERACT button on the landscape HUD.
- Nearby residents can display a short dialogue line.
- Nearby storefronts open a simple service menu.
- Prototype purchases deduct cash.
- First-aid purchase restores up to 25 health (maximum 100).
- Auto service restores the player's vehicle condition.
- A starter side-activity prompt introduces future delivery missions.

## Prototype limitations

Shop proximity uses approximate storefront coordinates. The side-activity is currently a prompt only: there is no delivery marker, route tracking, or reward completion yet. NPC dialogue is placeholder text. Purchases are local prototype state and are not saved between sessions. No Godot executable was available during packaging, so this update has not been run or validated in the Godot editor or on a phone.
