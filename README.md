# Syphon Filter — Roblox port

Goal: native Luau/Rojo port of all 20 missions. This public repository distributes source update scripts. Original disc images and extracted asset banks remain local; the complete source tree has not been imported here.

## Updating
Clone this repository outside the Rojo src tree, pull and run `Update-SF1.ps1` while the Studio playtest is stopped. The updater automatically locates the existing Desktop/syphon filter/SF1_Rojo project. It requires the local v0.0.11 baseline and applies v0.0.12 through v0.0.16 sequentially, or restores v0.0.16 from backups if v0.0.17–18 are installed. Replaced scripts are backed up.

Optional `-Mission 1` through `-Mission 20` selects a mission for the next playtest. No selection argument preserves the current mission. For missions 2–20, the existing local Campaign data or previously supplied SF1_Campaign_Maps_v0.0.5.zip in Downloads is required. The updater verifies the archive checksum before copying missing data. This is development map selection, not automatic retail campaign progression.

## v0.0.13
- Shared NPC streaming/combat admitted for class 1 and 53 HMD records on the installed maps; 627 qualifying records across 19 maps. Boss-only records, special behaviors, and missing models are not implemented.
- Original GABE, TERRO, CHEMO visuals reused where available; other characters remain proxies. Georgia Street room renderer unchanged.
- Georgia Street generic AI=1 reinforcement adapter uses source delay, spacing, active-hostile cap and distance, plus server raycast visibility approximation.
- Partial SUBWAY2 mission adapter: charge pickup, device countdown, gate proxy removal, pipe interaction, checkpoint state and authored agent activation. Rescue and exit callbacks, inventory semantics, actual passage geometry and cutscenes remain incomplete.
- Sources: SF-pc-port-main src/game/mission_scripts.cpp and include/sf/game/mission_scripts.hpp; Syphon-Filter-Decompilation-main src/overlays/subway2.c.
- Local validation: 23 unique replacement anchors checked against the v0.0.11 baseline (version anchors adjusted for v0.0.12); new mission module passed Lua syntax and mocked interaction/checkpoint tests. Windows PowerShell and Roblox Studio execution unavailable.

## v0.0.14 — retail inventory and drops
- Verified clip capacity, extra magazines and dropped ammunition quantities for all 26 slots against the local retail executable. The inventory adapter uses WeaponAddAmmo and WeaponIsFull rules, plus PickupGetData/PickupObjectAddUseMsgs/PickupObjectTake semantics.
- 9mm pickups merge into silenced 9mm, armor drops add 250 up to 600, crate armor refills to 600, grenade and launcher crate counts use the retail single-pickup field.
- Automatic collection radius of 192 original units and a 30-entry drop list. Existing prop meshes reused where available; fallback parts for missing item assets. NPC death, position, sector visibility and slot allocation use Roblox approximations.
- Checkpoints preserve uncollected drops. Destroyed Subway gains C4 inventory add/remove and preliminary bomb/agent failure handling; no claim of complete objective or rescue logic.
- Standalone Lua inventory tests passed, including capacity tests for all clip slots. All 78 item table values and 3 special crate counts were checked against the disc. Studio and Windows PowerShell execution remain untested.

## v0.0.15 — pause and restart
- P opens a single-player pause screen with the retail MENU.OVL section order: Map, Objectives, Parameters, Briefing, Weapons, Options. Up/down, Enter, Backspace and mouse controls.
- Server mission clock freezes NPC firing, reinforcement timers, reloads and bomb countdowns. Pause is restricted to a single living player outside a roll; multiplayer sessions continue running. The local actor animation and gameplay input stop while paused.
- Restart Mission and Restart At Last Checkpoint use the existing server reset/restore paths. Inventory view reflects server-owned items and ammo; map is a current-floor room-bounds preview, not the original pause map.
- Original briefing assets, quit, in-game mission transitions, sound, brightness, controller settings and cheats are not implemented by this patch. The environment renderer is unchanged.
- Eight mocked clock assertions and existing standalone inventory tests passed. Existing unchanged anchors checked against the local v0.0.11 source; later anchors checked by inspection of committed updater scripts. Full cumulative installer execution and Studio runtime verification remain outstanding.

## v0.0.16 — retail ACD pause presentation
- Replaces generic menu styling with the original 384x240 coordinate system, ACD frame/grid, retail colors, local bitmap font, twelve-tick opening animation, and right-hand six-section selector.
- Uses source-derived map projection formulas and original reconnaissance and weapon TIM artwork when the optional local artwork archive is installed. Without it, room-bounds maps and existing HUD icons remain available. No proprietary image data is committed here.
- Preserves pause and restart actions, adds gamepad navigation, and implements a local brightness adjustment (Roblox color correction, not the PS1 display pipeline).
- Original briefing text, original menu audio, exact detail-page behavior, and remaining settings are still incomplete.
- Artwork extraction structurally checked against the supplied disc: 154 distinct TIM blocks, 270 references, 20 map references. New Luau modules and Windows installer require runtime testing.

## v0.0.17 — cross-system fidelity
- Corrects weapon stance classification using combat.cpp, selects the five original standing/kneeling roll clips with their actual 20 Hz durations and mean planar displacement, adds stationary turn clips and rifle locomotion/kneeling selection. Roblox collision and frame-level movement remain approximations.
- Ports the full 20-entry campaign catalog, original opening/ending/scripted movie filenames and five original inventory-carry groups into a side-effect-free Campaign module. It models staging/advancing completion and unlocked selection; actual server scene transitions, save-slot persistence, and original overlay completion callbacks are not yet wired.
- Reads original mission briefing text for all 20 missions from an optional local media pack; adds briefing scrolling and time-based 12-tick ACD reveal.
- Decodes retail BEEPSX sounds 2, 1, 0 and 4 via the upstream SPU/VAB decoder. Audio routing, sound option controls, voice preview and cue retriggering are implemented, but no Roblox audio is uploaded or assigned automatically. Authorized audio IDs in a local `src/shared/MediaIds.lua` module are required; keys: navigate, confirm, cancel, voice_preview. Music/voice sliders do not control a mission audio engine yet.
- The optional local pack contains all 20 briefing records, four WAV cues, four title TIM sprites, and an index of 42 media-related disc files. The updater installs briefing data only. The title sprites are not yet a functioning title screen and no movie playback is implemented.
- Validated original VAB decode success, briefing record extraction, clip lengths and root-displacement averages, and unchanged source anchors against the v0.0.11 local baseline. PowerShell and Roblox Studio runtime not tested for this release.

## v0.0.18 — startup recovery
- Wait for replicated configuration, scene modules and asset folders instead of immediately indexing siblings on client startup.
- Use the server-created map's RetailPreview attribute rather than early client workspace-marker presence to gate renderer, actor and prop initialization.
- Independent startup health UI appears after ten seconds if the gameplay frame, renderer or original actor has not initialized, and reports captured client errors. Normal successful startup hides it.
- No changes to the mesh generation, campaign objectives or gameplay constants. Existing assets are retained.
- Trigger: a screenshot showed the fallback avatar and flat geometry with no HUD. Exact runtime error was not supplied; replication timing is a plausible defect found by source inspection, not a confirmed diagnosis. Studio and Windows runtime validation remain outstanding.

## Recovery notice — v0.0.17 and v0.0.18 withdrawn
The user reported a missing HUD, actor and renderer, followed by the generic Roblox module-load error. The exact failing module remains unidentified. The default updater now restores the previously working v0.0.16 source using validated local backup paths, quarantines replaced code, and retains all asset data. The v0.0.17 animation/media changes are deferred rather than reapplied. An independent recovery monitor reports the first specific client errors if startup still fails. PowerShell and Studio execution have not been tested here. Historical entries above describe withdrawn builds, not current installed functionality.

## Still unfinished
Original movement, climbing, targeting, mission-specific AI, remaining overlays, full weapon behaviors, level-specific character/prop assets, soundtrack, speech, cutscenes, menus, save slots and campaign transitions. No claim of full campaign completion.

Do not publish original disc images or extracted proprietary game assets without appropriate rights.
