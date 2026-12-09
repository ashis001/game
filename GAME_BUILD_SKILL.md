---
name: godot-mobile-action-rpg
description: Build a complete 3D third-person action RPG in Godot 4 for Android and desktop, from a user's game idea: procedural levels, melee/magic combat with bosses, touch controls, shop economy with rewarded ads and in-app purchases, synthesized sound, graphics presets tuned for low-end phones, automated smoke tests and APK export. Use when the user asks to make, generate or extend a 3D mobile action, adventure, RPG or hack-and-slash game in Godot.
---

# Godot mobile action RPG: build guide

This file is both the record of how *Realm of Shadows* was built and a reusable skill.
To install it as a skill, save it unchanged as `~/.claude/skills/godot-mobile-action-rpg/SKILL.md`
(the frontmatter above is already in skill format). To generate a game, follow **Steps** in order;
consult **Reference** when a step points to it.

The game this produced: a stylized knight explores a fog-lit forest island, clears skeleton camps
and level tasks, beats a named boss, and walks through a portal to the next level. Four biomes cycle
with the level number; every level re-seeds the map. Coins and gems buy weapon, upgrade and power ranks;
rewarded ads are opt-in only.

Two leading words run through the whole build:

- **Vertical slice**: every step ends with the game *playable end-to-end*, never with a half-wired system.
- **Smoke test**: an automated playthrough (`tools/smoke.gd`) that must stay green after every step.
  "It compiles" is never done; "the smoke test reaches the next level with zero `SCRIPT ERROR`" is done.

---

## Steps

### 1. Turn the user's request into a game spec

Write a short spec into `SPEC.md` in the project before any code. Fill every field; where the user
gave nothing, pick the default in brackets and say so in your reply.

| Field | Default |
|---|---|
| Title, one-line premise | [dark-fantasy knight vs. skeleton legions] |
| Hero (model pack, weapons) | [KayKit Knight; sword+shield, greatsword, staff, dual blades] |
| Enemy roster (3–5 types + elites) | [minion, rogue, mage, warrior skeletons] |
| Boss roster (≥5, one per level, cycling) | [see Reference › Bosses] |
| Biomes (≥4, cycle with level) | [green forest, autumn, moonlit night, frost] |
| Level task types | [clear camps, collect relics, hunt elites, hold shrines] |
| Economy | [coins = soft, gems = premium; weapons, upgrades, powers] |
| Monetization | [rewarded ads only + IAP, test mode until accounts exist] |
| Platforms | [Android (landscape) + desktop] |

The game must be *original*. A request to recreate a specific existing game (its name,
characters, art, levels or look) is built as an original game in that genre instead; tell the user.

Done when: every row of the table has a value and the user's own words are reflected in it.

### 2. Check the toolchain

- Godot 4.x editor binary (this build used 4.7.2: `/Applications/Godot.app/Contents/MacOS/Godot`).
  Run headless with `--headless`; run with rendering (needed for screenshots and FPS) without it.
- Android: SDK at `~/Library/Android/sdk` (`platform-tools/adb`, `emulator/emulator`), a JDK,
  Godot Android export templates, and a debug keystore. Godot's editor settings must point at the SDK/JDK.
- Any download (export templates ~1 GB, asset packs, emulator images) needs the user's explicit OK first:
  state name, source and size. If an automated download is refused by a site, ask the user to download it
  manually; never work around a refusal.

Done when: `Godot --version` prints, and for Android `adb devices` runs and an export preset can be saved.

### 3. Gather assets

Use free, licensed packs and keep each pack's license file next to its assets:

- **Characters and weapons**: KayKit Adventurers + KayKit Skeletons (CC0, Kay Lousberg). `.glb` with
  skeletons and a shared animation set (`Idle`, `Running_A`, `1H_Melee_Attack_*`, `2H_Melee_Attack_*`,
  `Dualwield_Melee_Attack_*`, `Spellcast_*`, `Dodge_*`, `Block*`, `Hit_A/B`, `Death_A`, `Jump_*`).
- **Props**: KayKit Dungeon Remastered (CC0): pillars, broken walls, torches, banners, chests.
- **Nature**: a stylized low-poly nature pack (trees, pines, dead trees, rocks, bushes, flowers) as
  `.fbx` plus textures (this build used an MIT-licensed pack).
- **Sound**: synthesized in code (Reference › Sound); real CC0 files (e.g. Kenney RPG/Impact/Interface audio)
  dropped into `assets/sfx/` override the synth.

Layout: `assets/characters/`, `assets/weapons/`, `assets/props/`, `assets/nature/` (+`textures/`), `assets/sfx/`.

Done when: every model in the spec loads in Godot without import errors and each pack folder holds its license.

### 4. Scaffold the project

Create the project with the settings in Reference › Project settings, one scene `scenes/Main.tscn`
(a single `Node3D` with `scripts/game.gd`), and the autoloads in this order (order matters: later
ones read earlier ones in `_ready`):

`Save → Sfx → Controls → Settings → Shop (economy.gd) → Monetize → Fx`

Everything else is built from code at runtime: no other `.tscn` files. This keeps the whole game
diffable and generatable by an agent.

Done when: the project runs to an empty 3D scene with no errors and every autoload resolves.

### 5. Build the systems, one vertical slice at a time

Build in this order. After each item, extend `tools/smoke.gd` to exercise it and run the smoke test
(Step 6) before moving on. File responsibilities: Reference › Architecture.

1. **Level generator** (`terrain.gd`): seeded map per level: winding path start→arena, clearings for
   camps, a secret grove, a height function, path/arena masks. Biome dictionary cycles with level.
2. **World** (`world.gd`): sky shader, fog, sun/fill light, colour grading, tiled terrain mesh,
   scattered forest/rocks/flora in culled tiles, wind grass, ruins arena, map-edge walls, portal.
3. **Player, camera, controls** (`player.gd`, `camera_rig.gd`, `controls.gd`): state machine
   (Reference › Combat), spring-arm camera with lock-on, buffered input from touch/keyboard/gamepad.
4. **Enemies and bosses** (`enemy.gd`): AI states, telegraphed attacks, boss roster with phases and
   specials, summons.
5. **Combat feel** (`fx.gd`): slash arcs, sparks, damage numbers, light hit-stop, shake, camera punch.
6. **Level flow** (`game.gd`, `objectives.gd`, `interactables.gd`): tasks gate the boss arena, boss
   cinematic, rewards, results screen with stars, portal → next level.
7. **HUD and touch UI** (`hud.gd`, `touch_ui.gd`, `minimap.gd`): bars, quest panel, boss bar, menus, a
   *floating* joystick by default (appears under the left thumb anywhere in the left 45% of the screen,
   base follows the thumb past its rim; "Fixed" is an opt-in setting), button arc around the right
   thumb; any other touch drags the camera. Minimap top-right; tapping it opens the full map.
8. **Economy and progression** (`balance.gd`, `economy.gd`, `missions.gd`): endless difficulty curve,
   weapon tiers, wallet, shop tabs with picture icons (`icons.gd`), daily streak, daily missions
   (Reference › Economy, › Progression).
9. **Monetization** (`monetize.gd`): rewarded-ad placements and IAP in test mode (Reference › Monetization).
10. **Sound** (`sfx.gd`): synthesized one-shots (Reference › Sound).
11. **Settings and performance** (`settings.gd`): presets, auto resolution, low-end detection
    (Reference › Performance).

Done when: each of the 11 items is in, the smoke test reaches level 3 with zero errors, and every
spec row from Step 1 is visible in a screenshot.

### 6. Test with the harness and look at the screenshots

Write the two test drivers in Reference › Test harness, then run:

```bash
RS_FRESH=1 RS_SMOKE=adventure RS_UNTIL=3 RS_SHOTS=/abs/scratch/dir Godot --path .
RS_SMOKE=menu RS_SHOTS=/abs/scratch/dir Godot --path .
```

Grep output for `SCRIPT ERROR|Parse Error|ERROR|STUCK` and for `REACHED LEVEL N OK`. Then open
and *look at* every screenshot (start, task, boss, results, each shop tab, settings): layout overlaps,
missing buttons, unreadable text and wrong colours are bugs even when the log is clean.

Done when: zero errors in the log, `REACHED LEVEL` printed, and every screenshot has been viewed and is free of visual defects.

### 7. Optimize for low-end phones

Apply every rule in Reference › Performance, then measure on the phone renderer from the desktop:

```bash
RS_PRESET=0 RS_FRESH=1 RS_SMOKE=adventure RS_UNTIL=1 Godot --path . --rendering-method gl_compatibility
```

Done when, on `gl_compatibility`: Lite holds its 30 fps cap, Smooth holds 60, gameplay frames stay
near ~120 draw calls (HUD included), and no preset exceeds ~300k primitives at the level start.

### 8. Export and run on Android

```bash
Godot --headless --export-debug "Android" builds/android/<Name>.apk
~/Library/Android/sdk/emulator/emulator -avd <AVD> -no-snapshot-save -no-audio   # background
adb wait-for-device && adb install -r --no-incremental builds/android/<Name>.apk
adb shell monkey -p <package> -c android.intent.category.LAUNCHER 1
adb exec-out screencap -p > shot.png
adb logcat -d | grep -iE "SCRIPT ERROR|USER ERROR|FATAL"
```

Tap with `adb shell input swipe X Y X Y 120` (a 120 ms press registers more reliably than `input tap`);
coordinates are physical pixels of the screencap.

Done when: the APK installs, the menu and a level render on the emulator, buttons are sharp, and logcat shows no script errors.

### 9. Report

Tell the user: what was built, what was verified (and how), what was not verified (real low-end
phone, real ads), and what they must do themselves (accounts, downloads, store listing).

---

## Reference

### Project settings

`project.godot` essentials:

```ini
[display]
window/size/viewport_width=1280
window/size/viewport_height=720
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"
window/handheld/orientation="sensor_landscape"
[input_devices]
pointing/emulate_touch_from_mouse=true
[physics]
common/physics_ticks_per_second=60
common/physics_interpolation=true
[rendering]
renderer/rendering_method="forward_plus"
renderer/rendering_method.mobile="gl_compatibility"
textures/vram_compression/import_etc2_astc=true
limits/opengl/max_lights_per_object=4
anti_aliasing/quality/msaa_3d.mobile=0
anti_aliasing/quality/screen_space_aa.mobile=0
```

Android uses `gl_compatibility`: the Vulkan path rendered a black screen on the emulator.
Export preset: arm64-v8a only, immersive mode, package `org.<name>.game`, and the `VIBRATE`
permission ticked (haptics call `Input.vibrate_handheld`, which Android ignores without it).

### Architecture

| File | Owns |
|---|---|
| `game.gd` | Scene root. Builds world/camera/player/HUD in `_ready`; mode flow (menu, adventure, arena); spawning; level start/end; enemy sleep manager; light/particle budget hook; auto resolution; shader warm-up. |
| `terrain.gd` | `class_name Terrain`, static. `generate(level)` seeds path, clearings, camps, secret grove; `height`, `ground`, masks; `BIOMES`. |
| `world.gd` | Environment, lights, grading, tiled terrain, scenery tiles, grass, ruins, bounds, ambient particles, portal. |
| `player.gd` | Stats from shop ranks, state machine, combos, dodge, block/parry, weapon arts, powers, damage intake. |
| `camera_rig.gd` | Spring arm, sensitivity, lock-on framing, shake/punch, cinematic camera. |
| `controls.gd` | Unified input; buffered presses (`press/peek/consume`, 280 ms window); stick shaping. |
| `enemy.gd` | Enemy types, `BOSSES` table, AI states, specials, phases, summons, death. |
| `objectives.gd` | Per-level task plan, relic/shrine/hunt setup, progress, quest lines, nearest-target marker. |
| `interactables.gd` | Chests, runes, waystone (opens shop), market stalls in the spawn camp (Blacksmith → Weapons, Alchemist → Items, Power Shrine → Powers, Mission Board → missions). |
| `balance.gd` | `class_name Balance`, static. Every endless-scaling formula: enemy/boss HP and damage, coin scale, weapon tier power and prices, training/power caps. Tune difficulty here only. |
| `missions.gd` | `class_name Missions`, static. Three daily missions from a date seed, `track(id, n)` hooks, rewards, all-done gem bonus. |
| `icons.gd` | `class_name Icons`. Vector icons (`Icons.make(kind)`) and real 3D weapon renders in a one-shot SubViewport (`Icons.weapon(id, tier)`); `apply_tier_look` tints shop picture and in-hand weapon alike. |
| `minimap.gd` | Corner minimap (north-up, redraws ~8 Hz) and full map; terrain baked once per level into a 120² texture. |
| `fx.gd` | Slash arcs, sparks, rings, shockwaves, lightning, meteor, numbers, hit-stop, glow materials. |
| `hud.gd` | All UI built in code: HUD, menus, pause, results, defeat/revive, shop (cards with icons), daily, missions, map, out-of-potions offer, settings. |
| `touch_ui.gd` | Joystick + action buttons, drag-to-look, cached button texture. |
| `economy.gd` | Wallet, prices, ranks, products, daily rewards (`Shop` autoload). |
| `monetize.gd` | Ad placements, caps, cooldowns, test overlays, real-SDK hooks (`Monetize` autoload). |
| `sfx.gd` | Synth + file-override sound player (`Sfx` autoload). |
| `settings.gd` | Presets, options, low-end detection, `apply()` (`Settings` autoload). |
| `save.gd` | `ConfigFile` at `user://<name>_save.cfg`; `reset()` keeps `opt_*` settings. |
| `tools/smoke.gd`, `tools/tour.gd` | Test drivers (never shipped behaviour; gated by env vars). |

Shaders: `sky`, `terrain`, `terrain_low`, `grass`, `foliage`, `slash`, `ring`, `post`.

### Combat

Player states: `MOVE, ATTACK, DODGE, HURT, DEAD, ART, ITEM`. Rules that made combat feel right:

- **Buffered input**: a tap stays queued 280 ms, so attack→roll→attack chains never drop inputs.
- **Free movement mid-fight**: during a swing the stick still turns the hero (before the hit lands)
  and drifts them (~2 m/s melee, ~3.2 m/s staff). After the hit connects, pushing the stick past
  0.55 cancels the follow-through into running.
- **No stun-lock**: a hit flinches for 0.22 s with partial movement, then 1.1 s poise where hits
  cannot flinch again; roll can cancel a flinch. Heavy greatsword swings have armour.
- **Hit-stop sparingly**: normal hits 0.03 s at 0.35 time scale, heavy 0.06 s at 0.1. Longer
  pauses read as lag on phones.
- **Parry**: block pressed <0.22 s before impact staggers the attacker and grants focus.
- **Weapon arts** charge from hits (focus 0–100); **powers** are shop-bought cooldown skills on a
  dedicated button (lightning, frost, heal, meteor).
- Enemies telegraph with glowing attacks; bosses go **VULNERABLE** after big specials.

Weapon table shape (per weapon): `meshes, idle, combo[[anim, hit_frac, dmg_mult, tilt]], heavy,
dmg, heavy_dmg, reach, arc, speed, stam, heavy_stam, block, color, art`.

### Bosses

Five-boss roster cycling by level, each a dictionary: `name, title, model, weapons, tint, aura,
hp multiplier, speed, specials[], summon kind`. Specials used: leap slam, ground nova (then
vulnerable), projectile barrage fan, blink-behind slash, summon wave. Phases at HP thresholds add
specials. Scaling: HP × (0.6 + 0.12·L), damage × (1 + 0.06·(L−1)). Boss intro: cinematic camera +
name/title card + roar sting.

### Levels

Endless: there is no last level. Every level is a new map *structure*, not just a recolour:

- Biome = `BIOMES[(L-1) % 4]`, map seed = `7919·L + 1337`.
- Path style per level (seeded, L1 always gentle): winding / zigzag / serpent / wide arc, randomly mirrored.
- Land style: rolling (L1), highlands (ridged ×2.5 hills), canyon (walls rise 8–15 m off the route so
  fights happen in a corridor), marsh (lakes sink away from the route, shallow wading water at
  `WATER_LEVEL`, nothing placed in water via `Terrain.wet()`). Shown on the title card and map.
- Camps grow with the campaign: 2 (L1–2), 3 (L3–6), 4 (L7+), spread evenly along the path.
- Spawn camp in the start clearing: waystone in the middle, four stalls facing it (culled past 55 m,
  only roofs cast shadows).
- Fixed task plans for levels 1–6, then 2 random task types (seeded): camps / relics (3 + L/3, max 5,
  each guarded) / hunt elites (2 + L/4, max 4, marked) / shrines (hold inside 4 m, 1/12 per second,
  enemies spawn every 3.2 s).
- The boss arena is gated until all tasks are done (toast explains why).
- Each level's title card shows its unlock line (new power, new boss, new enemy).
- Enemies scale by `Balance.enemy_hp/enemy_dmg` (Reference › Progression); new enemy types join at L2/L3.
  Every 5th level the guardian is a "Champion" (+30% HP, +15% damage).
- Rewards scale by `Balance.coin_scale(L)`: level bonus (120 + 40·stars)·scale, kill coins, chests.

### Economy

- Coins (soft) and gems (premium). Wallet properties save and emit `wallet_changed` on every change.
- Weapons: families × tiers × upgrade levels (Reference › Progression). Shop card = 3D picture framed in
  rarity colour, tier name, "Damage 15 → 17 per hit" upgrade preview, speed/reach, plus a "Forge" card
  for the next tier showing its % gain.
- Training upgrades: Vitality/Might/Endurance caps grow +2 per level (endless), cost `base·1.32^rank`.
- Powers unlock by campaign level; rank cap `5 + L/3`; first power is gifted at L2.
- Potions: price `40·coin_scale(L)`. Out of potions in a fight → tapping the potion button buys and
  drinks one instantly; with too few coins the game pauses on an offer: free potion for a rewarded
  ad, open the shop, or go back.
- Gems buy coin bags, skins and revives. IAP: gem packs, one-time starter pack, permanent coin doubler.
- Daily login: 7-day streak table, claimable doubled via ad.

### Progression (balance.gd)

Goal: level 1 is easy; later guardians take 2–3 attempts, each followed by upgrades.

- Enemies: HP × `1.18^(L−1)`, damage × `1.11^(L−1)`, times a ramp `[0.6, 0.82, 1.0]` on L1–3.
  Guardians ×1.25 HP from L3.
- Income grows by the same `1.18^(L−1)` (`coin_scale`), so prices keep pace and numbers never stall.
- Weapon tier t opens at `family_start + 4·(t−1)` (sword 1, staff 2, greatsword 3, dual 4). Power =
  `2.2^(t−1)·(1 + 0.12·(u−1))`, u = upgrade 1..10. A new tier's base (×2.2) beats the old tier at +10
  (×2.08), so forging always feels like a step up; upgrades reset to 1 on forging.
- Tier names Iron → Steel → Knight's → Runed → Dragonbone → Celestial → Abyssal → Godforged (+N
  beyond); rarity colours Common → Mythic; tier ≥ 5 glows.
- Daily missions: 3 per day, same for everyone on a date (seeded); kills, elites, camps, guardians,
  parries, powers, coins earned, chests, 3-star levels, no-potion guardian, levels, upgrades.
  Rewards scale with level; 2× via rewarded ad; all three done → 15 gems. Board in camp, menu, pause.

### Monetization

Ads are **opt-in rewarded only**: no interstitials, no ads on level start/end. Forced ads are what make players uninstall.

| Placement | Reward | Cap |
|---|---|---|
| `free_coins` (shop) | 150 + 40·(L−1) coins | 6/day, 4 min cooldown |
| `double_reward` (results) | ×2 level bonus | once per result |
| `revive` (defeat) | full heal + i-frames | once per level |
| `double_daily` | ×2 daily reward | 1/day |
| `free_potion` | 1 potion | 3/day |

`monetize.gd` holds `TEST_MODE = true` with a 5 s "TEST AD" overlay and a confirm/cancel test
purchase dialog. Going live = AdMob + Google Play Billing plugins and the user's own accounts,
wired into `_show_real_ad` and `_buy_real`. Prices shown are placeholders until the store listing.

### Sound

`sfx.gd` pre-renders every sound as 16-bit 22050 Hz `AudioStreamWAV` from building blocks (filtered
noise, metallic partials, bells, thumps, short reverb) on `WorkerThreadPool`, stores results with
`call_deferred`, and plays with random pitch (±2% UI, ±8% combat) and a 35 ms anti-stack.
Kinds: combat (swing, swing_heavy, hit, hit_heavy, block, parry, hurt, slam, death, dodge, step),
magic (magic, nova, power, lightning, frost, heal, portal), pickups/UI (pickup, coin, buy, chest, ui),
stings (level, victory, defeat, roar). A file `assets/sfx/<kind>.ogg|wav|mp3` (variants `_2`…`_6`)
replaces the synth for that kind.

### Performance

Phones render with `gl_compatibility`, where cost is dominated by **draw calls**, **light passes**
(each light re-draws every object it touches) and **fill rate**. Rules, all required:

- **Tile everything big.** Terrain is 30 m tiles (normals from neighbouring heights so seams match).
  Trees/rocks/flora are `MultiMeshInstance3D` per 20–28 m cell with `visibility_range_end`
  (trees 62/85/130 m, rocks 48/70/110, bushes 30/42/60, flowers 20/28/40 by preset; ×0.75 on Lite).
  One map-wide MultiMesh is never culled.
- **Grass** in 12 m chunks, range 15/24/30/36 m, blades shrink in the shader before the chunk stops drawing.
- **Fog hides the cut**: fog density ×1.6 Lite, ×1.35 Smooth, ×1.15 Balanced; camera far 95/120/170/260.
- **Lights**: every `OmniLight3D` passes through a `node_added` hook: shadows off, distance fade
  (22/32/45 m); Lite hides them all (emissive materials still glow).
- **Sleep far enemies**: beyond 46 m an enemy gets `PROCESS_MODE_DISABLED` and is hidden; wakes under
  40 m, or while chasing, or as the active boss.
- **Cache the touch overlay**: draw buttons into a `SubViewport` (sized to physical pixels, re-rendered
  with `UPDATE_ONCE` only when a signature of button state changes) shown as one `TextureRect`; the
  joystick stays live. This alone cut ~285 draw calls to ~1. Within any `_draw`, emit all shapes
  first and all text last so batches don't split.
- **Shader warm-up**: at level start draw each effect once underground in front of the camera so
  phones compile shaders before the first fight.
- **Presets** `Lite / Smooth / Balanced / HD` (internally `quality` 0–2 plus a `lite` flag):
  Lite = 30 fps, 0.6 render scale, 30 Hz physics, no lights, sparse grass, no ambient particles,
  cheap terrain shader; Smooth = cheap terrain shader, no shadows/effects; HD = SSAO, volumetric fog,
  MSAA 2×. Anti-aliasing off on Lite/Smooth.
- **Low-end detection** picks Lite on first launch: ≤4 CPU cores, <3.5 GB RAM, or an old GPU name
  (Mali-4xx/T/G31/G51/G52, Adreno 3xx–5xx, PowerVR).
- **Auto resolution**: each second compare FPS to target; drop render scale 0.05–0.1 (floor 0.5) when
  slow, climb back after 4 steady seconds; if still slow at the floor for 12 s, switch to Lite once and toast.
- Measure with `Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME` / `RENDER_TOTAL_PRIMITIVES_IN_FRAME`
  printed by the smoke test, on `--rendering-method gl_compatibility`.

### Mobile settings screen

BGMI-style options, all saved as `opt_*`: graphics preset, frame rate (30/45/60/90), resolution
slider (50–100%), shadows, screen effects, auto resolution, camera sensitivity, movement speed,
camera auto-follow, joystick (Floating/Fixed, default Floating), button size, button opacity, sound. Phone defaults: sensitivity 0.55, movement
0.85, auto-follow off.

### Test harness

`game.gd._ready` loads a driver when `RS_SMOKE` is set:

| Var | Effect |
|---|---|
| `RS_SMOKE=adventure` | `tools/smoke.gd`: teleports to each task target, kills nearby enemies, forces shrine progress, fights the boss, enters the portal, loads the next level. Prints a status line every 300 frames (tasks, coins, alive/awake enemies, fps, draws, prims). |
| `RS_SMOKE=menu` / `tour` | `tools/tour.gd`: grants currency, screenshots menu, every shop tab, daily, settings. |
| `RS_UNTIL=N` | Smoke test stops after reaching level N+1 and prints `REACHED LEVEL N+1 OK`. |
| `RS_SHOTS=/abs/dir` | Save PNG screenshots there. |
| `RS_FRESH=1` | Reset progress (settings kept) before the run. |
| `RS_PRESET=0..3` | Force a graphics preset without touching the save. |
| `RS_BREAKDOWN=1` | Print which nodes and HUD layers cost draw calls. |

The smoke test is the definition of done for every change: keep it green.

### GDScript pitfalls hit in this build

- Lambdas capture locals **by value**: a lambda cannot update an outer `best`/`count` variable.
  Use a plain loop or an Array/Dictionary holder.
- `:=` on a Variant (dictionary lookup, untyped array element) fails to infer; declare the type
  (`var tip: Vector2 = ...`).
- A `match` inside a lambda passed as an argument fails to parse; move the body into a named function.
- Custom drawing on another node must happen inside *that* node's draw callback; route every
  `draw_*` (including `draw_polyline`) through the active canvas.
- A `Control` added before its parent has a size may stay at size 0; set `size` explicitly.
- `Engine.time_scale` hit-stop timers must ignore time scale (`create_timer(t, true, false, true)`).
- After inserting lines into an indented block, re-check indentation: GDScript silently changes meaning.
