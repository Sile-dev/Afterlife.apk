# AFTERLIFE — Godot Android Prototype

**Current source milestone:** v3.0.0 — Friends & Personal Stories  
**Studio:** SILE-DEV  
**Tagline:** Your city. Your rules. Your story.

## Project direction
- Landscape Android gameplay.
- Offline, single-player only. Online multiplayer is postponed until explicitly requested.
- Port Harcourt is the first priority city.
- Lightweight procedural assets are used while the project is in its blockout/prototype stage.

## v2.7.0 additions
- Rival faction proximity tracking.
- Rival-crew spotted encounter notification when a faction member enters nearby rival territory.
- Encounter cooldown to prevent repeated notifications.
- Existing patrol, territory warning, and threat-response behaviour retained.

## Open in Godot
Open `project.godot` in Godot 4.x. The project has not yet been validated in the Godot editor or on Android hardware. It is source code, not an exported APK.

## v2.8.0 additions
- Story Missions board available from the gameplay HUD.
- Five Port Harcourt chapter missions with gold-marker objectives and in-game rewards.
- Recorded narrative choices and completed-mission flags.
- Story progress is included in the existing offline save file.
- See `docs/PHASE_23_STORY_EXPANSION.md` for scope and prototype limitations.

## v2.9.0 — Relationships & Social Life
Adds an offline phone contacts screen, resident conversations, relationship scores, milestone dialogue, a repeat-talk cooldown, and local save/load persistence for relationship progress. See `docs/PHASE_24_RELATIONSHIPS_AND_SOCIAL_LIFE.md`.


## v3.0.0 — Friends & Personal Stories
- Invite trusted contacts to hang out; they follow the player in the city prototype.
- End hangouts from the phone contacts screen.
- Unlock one-time personal story scenes at 60 relationship points.
- Persist companion selection and story completion in the offline save.
- See `docs/PHASE_25_FRIENDS_AND_PERSONAL_STORIES.md` for details and limitations.

## v3.1.0 — Offline Phone Messaging
- Added chat screens for all four social contacts.
- Added three quick-message choices with scripted replies.
- Messaging adds a small relationship bonus and keeps the latest 12 entries per contact.
- Chat history is saved locally and works without internet access.
- See `docs/PHASE_26_OFFLINE_PHONE_MESSAGING.md` for prototype limitations.

## v3.2.0 — Offline Phone Calls
Added text-based offline calls for all four social contacts, relationship-aware greetings, selectable conversation topics, recent call history, and local save/load support. Calls are scripted in-game scenes, not real phone or voice calls. Runtime testing in Godot is still required.

## Android test APK

A GitHub Actions workflow is included at `.github/workflows/android-apk.yml` to export a debug APK using Godot 4.3.0. See `ANDROID_CLOUD_BUILD_GUIDE.md` for phone-only instructions. No APK has been built or runtime-tested yet.
