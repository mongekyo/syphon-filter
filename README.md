# Syphon Filter — Roblox port

Goal: native Luau/Rojo port of all 20 missions. This public repository distributes source update scripts. Original disc images and extracted asset banks remain local; the complete source tree has not been imported here.

## Updating
Clone this repository outside the Rojo src tree, pull and run `Update-SF1.ps1` while the Studio playtest is stopped. The updater automatically locates the existing Desktop/syphon filter/SF1_Rojo project. It requires the local v0.0.11 baseline and applies v0.0.12 and v0.0.13 sequentially. Replaced scripts are backed up.

Optional `-Mission 1` through `-Mission 20` selects a mission for the next playtest. No selection argument preserves the current mission. For missions 2–20, the existing local Campaign data or previously supplied SF1_Campaign_Maps_v0.0.5.zip in Downloads is required. The updater verifies the archive checksum before copying missing data. This is development map selection, not automatic retail campaign progression.

## v0.0.13
- Shared NPC streaming/combat admitted for class 1 and 53 HMD records on the installed maps; 627 qualifying records across 19 maps. Boss-only records, special behaviors, and missing models are not implemented.
- Original GABE, TERRO, CHEMO visuals reused where available; other characters remain proxies. Georgia Street room renderer unchanged.
- Georgia Street generic AI=1 reinforcement adapter uses source delay, spacing, active-hostile cap and distance, plus server raycast visibility approximation.
- Partial SUBWAY2 mission adapter: charge pickup, device countdown, gate proxy removal, pipe interaction, checkpoint state and authored agent activation. Rescue and exit callbacks, inventory semantics, actual passage geometry and cutscenes remain incomplete.
- Sources: SF-pc-port-main src/game/mission_scripts.cpp and include/sf/game/mission_scripts.hpp; Syphon-Filter-Decompilation-main src/overlays/subway2.c.
- Local validation: 23 unique replacement anchors checked against the v0.0.11 baseline (version anchors adjusted for v0.0.12); new mission module passed Lua syntax and mocked interaction/checkpoint tests. Windows PowerShell and Roblox Studio execution unavailable.

## Still unfinished
Original movement, climbing, targeting, mission-specific AI, remaining overlays, full weapon behaviors, level-specific character/prop assets, soundtrack, speech, cutscenes, menus, save slots and campaign transitions. No claim of full campaign completion.

Do not publish original disc images or extracted proprietary game assets without appropriate rights.
