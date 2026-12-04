# Phase 11 — Advanced Story, Reputation & Crew Choices

## Implemented in this prototype
- Each faction has a separate reputation score, starting at zero.
- Completing one of the three crew story stages adds 10 reputation.
- The third stage unlocks the non-graphic midnight-gathering story scene and sets the player's current faction.
- The faction contact panel displays membership, quest-stage progress, roster capacity and reputation.
- A player who already belongs to a different faction can leave it and start the new faction's trust progression.
- Leaving a faction reduces its reputation by 25 (never below zero); the new faction's quest progress starts at zero.

## Planned next
- Persistent save data for faction choices and reputation.
- Actual world objectives for deliveries, resident assistance and exploration.
- NPC reactions and dialogue branches based on reputation.
- Consequences and story missions tied to crew changes.
- More active NPC members with distance-based spawning to protect low-end Android performance.

## Important scope note
This is a local single-player prototype. Reputation and membership are runtime state and are not yet saved between sessions. The current three-stage crew quest buttons advance story stages for testing; the complete mission objectives and branching world reactions are not yet implemented. Port Harcourt faction names are fictionalized game-world story labels and do not represent real groups or their activities.
