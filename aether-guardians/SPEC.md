# Aether Guardians: Tower Under Siege — spec

Original 3D isometric hero tower-defence game. It takes inspiration from the *genre* of
hero-defence games such as Kalpa: Mythic Hero Defense (defend a central structure by placing
heroes along enemy paths). It copies no game's names, characters, art, UI or levels.

| Field | Value |
|---|---|
| Premise | Defend the Aether Spire, the energy tower powering a future city's shield, from three invading factions |
| Engine | Godot 4.7.2, Forward+ on desktop, Compatibility renderer for web/mobile |
| Camera | Elevated isometric, pan/zoom, limited rotation, boss focus |
| Heroes (6) | Aether (energy knight, long range), Aegis (ricochet disc), Tempest (chain lightning hammer), Nexus (synthetic beam), Silkstrike (web slows), Skyblade (winged flyer) |
| Hero designs | Original silhouettes, colours and emblems. No resemblance to existing comic characters: no star shields, spider emblems, face-plate masks or capes copied from known heroes |
| Factions | Null Legion (robots), Void Dominion (aliens), Crimson Marauders (raiders); 5 units + 1 boss each |
| Waves | 1–5 Null, 6 boss; 7–11 Void, 12 boss; 13–17 Marauders, 18 boss; 19–24 mixed, 25 final |
| Economy | Energy (in-battle, deploy/upgrade), Coins (meta), hero XP, unlocks |
| Art pipeline | Blender 5.3 Python scripts generate high-poly, rigged, animated .glb characters (art/blender) → assets/characters; Godot auto-LOD |
| Platforms | Desktop first; web export after Godot web templates are installed (needs user OK) |
