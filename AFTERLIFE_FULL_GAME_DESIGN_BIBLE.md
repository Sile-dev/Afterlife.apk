# AFTERLIFE — Full Game Design Bible
**Studio:** SILE-DEV  
**Tagline:** Your city. Your rules. Your story.  
**Genre:** Open-world action / crime drama  
**Target platform:** Android first  
**Camera:** Third-person  
**Orientation:** Landscape only  
**Visual target:** GTA IV-inspired realism, with modern, fluid, responsive movement and animation inspired by contemporary open-world games.

> This document records the requested game vision. It is a production specification, not a claim that every listed feature is already implemented in the current prototype.

---

## 1. Core experience

AFTERLIFE is a serious, cinematic, open-world crime drama. The player explores living cities, meets people, builds a reputation, earns money, forms relationships, joins or challenges crews, takes jobs, drives vehicles and makes story choices that affect their life.

The game should feel grounded and believable rather than cartoonish. Characters should have natural proportions, expressive faces, believable clothing and convincing movement. The world should feel occupied by pedestrians, traffic, shops, homes, businesses and rival groups.

### Camera and orientation
- Landscape-only gameplay. The phone is physically held sideways.
- Third-person camera follows the player and keeps the character visible.
- Smooth camera movement while walking, running, fighting, aiming and driving.
- Camera sensitivity and control positions must be suitable for touchscreens.
- Do not design the game as a portrait/vertical experience.

### Visual and animation target
- Aim for a GTA IV-inspired level of visual ambition, scaled to the Android device.
- Prioritise believable lighting, materials, clothing, vehicles, streets and human proportions.
- Use modern-feeling animation quality: smooth transitions, acceleration, deceleration, turning, stopping, foot placement, hit reactions and contextual movement.
- Character animation goals: idle, walk, jog, sprint, crouch, turn, climb, enter/exit vehicles, aim, fire, reload, melee attack, block, dodge, stagger, fall and recover.
- Use animation blending and inverse kinematics where practical.
- Avoid capsule-shaped people or primitive shapes in any final art milestone. Those are permitted only as temporary development placeholders.

**Device reality:** The Redmi 9A is an entry-level device. The game must use scalable quality settings, level-of-detail models, distance-based NPC activation, efficient materials and carefully managed effects. A realistic target must be balanced against frame rate, memory and heat. Do not promise GTA IV graphics on this phone before testing.

---

## 2. Opening cinematic

The opening is a short, skippable cinematic sequence:

1. A dark screen. The **SILE** wordmark slides into view with a cinematic sound.
2. SILE holds briefly, then slides out.
3. A moody city scene appears. Rival crews face each other in a tense standoff; gang members are visibly armed, but the scene is presented as a dramatic fictional game cinematic.
4. The camera travels across the crews, their outfits, vehicles and the city atmosphere.
5. The title **AFTERLIFE** appears with the tagline: **YOUR CITY. YOUR RULES. YOUR STORY.**
6. A loading screen appears with a progress indicator.
7. The main menu opens.

The intro should be skippable. The final version should use properly rigged 3D characters, authored animations, cinematic lighting, city assets, sound design and camera choreography. The current project contains only a temporary silhouette storyboard for this scene.

---

## 3. Character creation and identity

At the start of a new game:
- The player chooses Male or Female.
- The game presents 10 shuffled starter outfit choices for the selected gender.
- The character should have realistic human proportions and natural-looking facial features.
- Character customisation can later expand to face, hair, skin details, clothing, accessories and body options.
- The player should have a persistent profile and identity in online mode.

---

## 4. Launch countries and cities

The requested launch-world selection includes eight countries:

| Country | Cities |
|---|---|
| Nigeria | Port Harcourt, Lagos, Abuja |
| United States | New York, Los Angeles, Miami |
| United Kingdom | London, Manchester |
| France | Paris, Marseille |
| United Arab Emirates | Dubai, Abu Dhabi |
| South Africa | Johannesburg, Cape Town |
| Japan | Tokyo, Osaka |
| Brazil | Rio de Janeiro, São Paulo |

### World production and streaming
- Build and optimise each city as its own production area.
- Port Harcourt is the first city priority.
- Stream or load city districts as needed rather than keeping every city active at once.
- Each city should have recognisable architecture, roads, districts, shops, landmarks and local atmosphere.
- International travel should be handled through airports and a travel/loading sequence.

---

## 5. Port Harcourt first-city plan

Port Harcourt is the first city to develop into a playable environment. The intended city experience includes:
- Distinct urban districts and neighbourhoods.
- Main roads, smaller streets, junctions and walkable areas.
- Residential areas, apartments, houses and business areas.
- Shops, service locations and places where missions can begin.
- Pedestrians, traffic, parked vehicles and ambient city activity.
- Gang territories and areas where rival crews may be encountered.
- An airport/travel connection for later international expansion.

The exact street layout and landmarks should be researched and modelled from appropriate references; do not invent a claim that a fictional layout is an exact real-world map.

---

## 6. Movement and controls

The touch control layout is designed for landscape play:
- Left side: virtual movement joystick.
- Right side: camera/look control and contextual action buttons.
- Contextual buttons: sprint, jump/climb when appropriate, interact, enter/exit vehicle, melee, aim and fire.
- Buttons should be large enough for phone touch input and spaced to reduce accidental taps.
- The player should move smoothly in the direction of the joystick while the camera can be controlled independently.

### Movement feel
- Smooth acceleration and deceleration, not instant robotic starts/stops.
- Natural turning and direction changes.
- Walk, jog and sprint speeds.
- Responsive stopping and turning without excessive sliding.
- Context-aware movement around obstacles and near vehicles.
- Camera should not jerk or clip through nearby geometry.

---

## 7. Combat and wanted system

Combat is a fictional game system. The intended features are:
- Melee fighting with punches, blocks, dodges, stagger and recovery animations.
- Ranged combat with aiming, firing, recoil, reload and hit reactions.
- NPC reactions to nearby conflict.
- Rival crew encounters and territory disputes.
- Police response and a wanted-level system.
- Safe areas and mission-specific combat encounters.

Combat should be readable on a mobile screen, with clear feedback and responsive controls. The final game should use authored character animation and appropriate effects rather than placeholder shapes.

---

## 8. Gangs, crews and reputation

The world should contain multiple distinct fictional gangs/crews:
- Each crew has its own name, visual identity, clothing style, colours and territory.
- Crews can be rivals, allies or neutral groups.
- The player can encounter crew members, build a reputation and take part in story-driven conflicts.
- Territory clashes and gang activities can create dynamic events.
- Crew relationships should affect how some NPCs react to the player.

Gang names, emblems, outfits and storylines should be original to AFTERLIFE rather than copied from another game.

---

## 9. NPCs and living-world simulation

The intended world should feel populated, with hundreds of potential NPCs across a city, not hundreds all fully simulated at once.

Performance plan:
- Activate detailed AI only near the player.
- Use simplified distant pedestrians and traffic.
- Use level-of-detail models and distance culling.
- Limit expensive pathfinding and physics.
- Give nearby NPCs simple routines: walking, standing, talking, shopping, entering/exiting places and reacting to events.
- Use traffic lanes and lightweight vehicle behaviour.

The number of visible and active NPCs must be determined by performance testing on the target phone.

---

## 10. Vehicles and driving

The vehicle roster should include a broad range of vehicle types, including:
- Bugatti Chiron
- Lamborghini models
- Ferrari models
- Porsche models
- Rolls-Royce models
- Mercedes-Benz models
- BMW models
- G-Wagon
- Range Rover
- Everyday cars, taxis, vans and utility vehicles

Vehicle goals:
- Third-person chase camera and optional camera views.
- Smooth steering, acceleration, braking and reversing.
- Distinct handling by vehicle type.
- Enter/exit animations.
- Vehicle damage and repair systems.
- Parked traffic, moving traffic and ambient road behaviour.

Use original or properly licensed vehicle models and branding. A vehicle appearing in this wish list is not yet implemented in the current prototype.

---

## 11. Story, missions and player choices

AFTERLIFE should use a cinematic, character-led open-world story structure:
- A central protagonist with a personal history, goals and relationships.
- Story missions that introduce the city, characters, crews and conflicts.
- Side missions and optional activities that make the world feel alive.
- Choices that can change reputation, relationships, access to opportunities and later mission outcomes.
- A balance of serious drama, character moments, exploration and action.
- Story scenes should use cinematic camera framing, dialogue, facial/body animation and environmental sound.

The story should be original. It may take inspiration from the pacing and presentation of major open-world crime dramas, but must not copy GTA characters, dialogue, missions, maps or storylines.

---

## 12. Jobs, money, businesses and property

The wider life simulation requested includes:
- Legitimate jobs and side activities.
- Ways to earn, save and spend in-game money.
- Player-owned businesses.
- Shops and service businesses.
- Houses and apartments.
- Walkable interiors for selected buildings.
- Property access and ownership progression.
- Vehicle purchase, storage and repair.
- Money and inventory interfaces that are readable on a landscape phone screen.

These systems should be introduced in stages and balanced as part of the game economy.

---

## 13. Social life and relationships

The requested social layer includes:
- NPC conversations and interactions.
- Friendships and relationship development.
- Character reactions based on player behaviour and reputation.
- Social locations and activities.
- Homes and selected interiors that support story and character moments.

Relationships should support the story and player choices rather than exist only as decorative menu options.

---

## 14. Airports and international travel

- Airports should serve as travel hubs.
- The player can unlock or access travel between available countries/cities as the story allows.
- Travel should use a cinematic transition/loading sequence.
- Each destination should load its own optimised city environment.
- Do not attempt to keep every world city resident in memory simultaneously on an entry-level phone.

---

## 15. Offline story and online multiplayer

### Offline
- A complete single-player story mode is a core goal.
- Core progression should be playable without an internet connection where technically possible.
- Save data should be handled safely and reliably.

### Online multiplayer
The requested online direction includes:
- Player accounts and profiles.
- Friends and crews.
- Multiplayer sessions in shared game spaces.
- Online social interaction and cooperative/competitive activities.
- Server-authoritative handling of important game state.

A true online mode requires a backend, authentication, matchmaking/session services, networking code, moderation and server infrastructure. A local browser save or localStorage is not real multiplayer. Multiplayer is not implemented in the current starter project.

---

## 16. Performance and Android-first production

The game is intended to start on Android and must be tested on the actual target device.

Performance priorities:
- Landscape rendering at a scalable resolution.
- Low-cost mobile renderer and careful shader use.
- LODs for characters, buildings and vehicles.
- Occlusion and distance culling.
- NPC and traffic simulation budgets.
- Texture compression and memory limits.
- Small streaming chunks for city districts.
- Adjustable visual quality settings.
- Consistent frame pacing, thermal testing and crash testing.

The Redmi 9A is the initial device constraint. It may require much simpler assets and smaller crowds than higher-end phones. The final quality target must be verified through real builds and testing.

---

## 17. Development roadmap

### Milestone 1 — Foundation
- Confirm landscape-only configuration.
- Establish the camera and touch-control layout.
- Build a playable third-person character controller.
- Add idle, walk, run and turn animations.
- Establish a small test environment.

### Milestone 2 — Character realism
- Add a properly rigged human character.
- Add facial/body proportions, hair and clothing.
- Integrate animation blending and natural movement.
- Test camera follow and collision.

### Milestone 3 — Combat prototype
- Add melee and ranged combat prototypes.
- Add hit reactions, blocks, dodges and recovery.
- Add a small number of test NPCs and basic reactions.

### Milestone 4 — Port Harcourt vertical slice
- Build one polished, compact Port Harcourt district.
- Add a small traffic and pedestrian simulation.
- Add one mission, one interior and one vehicle.
- Profile performance on the Redmi 9A.

### Milestone 5 — Core open-world systems
- Expand missions, crews, police response, economy, property and social systems.
- Add more vehicles and districts.
- Introduce save/load and progression.

### Milestone 6 — More cities and travel
- Add the remaining requested cities as separate optimised environments.
- Add airports and travel transitions.

### Milestone 7 — Online multiplayer
- Design and implement backend services.
- Add accounts, profiles, friends, crews and multiplayer sessions.
- Test security, reliability and server costs.

---

## 18. Current project status — be precise

The current downloadable Godot project is an early technical blockout. It includes:
- Landscape orientation configuration.
- A basic startup sequence with SILE, a temporary gang-standoff silhouette scene, AFTERLIFE title and animated loading bar.
- A basic placeholder city/player foundation from the earlier starter project.

It does **not** yet include:
- Finished realistic 3D humans or facial models.
- Production-quality GTA-style movement or motion-captured animation.
- Finished combat, police, gangs, missions or wanted systems.
- A complete Port Harcourt map or the other cities.
- The full vehicle roster or realistic driving.
- Working jobs, businesses, property, relationships or airport travel.
- Accounts, backend or online multiplayer.
- A compiled Android APK.

This distinction is important: the design bible records the complete requested vision; it does not mean all features have been built.

---

## 19. Production rule

Build and test one convincing playable slice at a time. Prioritise the player character, camera, movement and core feel before expanding the map. Do not label a feature complete until it exists in the project and has been tested on Android.
