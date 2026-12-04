# AFTERLIFE — Browser Game

This is a browser-first, offline single-player prototype. It is plain HTML, CSS and JavaScript: no APK, no Android build, no server, no external libraries.

## Publish on GitHub Pages
1. Create a new repository named `AFTERLIFE`.
2. Extract this ZIP.
3. Upload all contents (including `index.html`, `game.js`, `style.css`, `manifest.webmanifest`, and `.github`) directly into the repository root.
4. Commit to the `main` branch.
5. In GitHub, open **Settings → Pages**.
6. Under **Build and deployment**, choose **Deploy from a branch**, select `main` and `/ (root)`, then Save.
7. Wait for GitHub Pages to publish. Open the Pages URL on a phone or computer.

## Landscape / slant-device request
The game layout and manifest request landscape orientation. On supported mobile browsers, pressing **ENTER THE CITY** also requests fullscreen and calls the Screen Orientation API to lock landscape. Browsers and operating systems may refuse orientation locking; if that happens, rotate the phone manually. The game shows a rotate-device prompt while the phone is in portrait mode.

## Controls
- Desktop: WASD or arrow keys to move, E to interact, Space to attack.
- Mobile: drag the virtual joystick on the left; use INTERACT and ATTACK on the right.
- Save: SAVE button stores progress locally in that browser/device.

## Included
- Canvas-based open-city map with roads, buildings, parked cars and gang contacts.
- Four gangs with progression and reward tasks.
- Player movement, cash and health HUD.
- Local browser save using localStorage.
- Responsive landscape-first interface.
- No multiplayer and no online gameplay.

## Honest scope note
This is a playable starter game, not a finished GTA-scale 3D game. It currently uses a top-down 2D city view and simple placeholder interactions. Story missions, dialogue, character animations, driving, combat systems, detailed art and sound still need to be built.
