# Syphon Filter — Roblox port

Goal: a native Luau/Rojo port of all 20 missions. This public repository distributes first-party update scripts only. The existing local v0.0.11 Rojo source tree and disc-derived assets are not imported into GitHub.

## Updating
Clone this repository outside the Rojo src tree. Pull updates and run `Update-SF1.ps1` with the Studio playtest stopped. The updater locates the existing Desktop/syphon filter/SF1_Rojo project automatically and backs up changed scripts. v0.0.12 requires v0.0.11 and optionally installs a separately supplied local vehicle asset archive from Downloads after SHA-256 verification.

## Status
- Renderer 0.0.8 verified for the loaded Georgia Street area; preserved by v0.0.12.
- v0.0.12: original police car body/roof/wreck integration, collision proxy, orphan lightbar suppression, target-lock visibility checks and failed-mission input handling.
- Runtime verification of v0.0.12 pending. Vehicle assets not included in this public repository.
- Full original movement, AI, mission logic, audio, cinematics, menus and campaign progression still unfinished.

Do not publish original disc images or extracted proprietary game assets without appropriate rights.
