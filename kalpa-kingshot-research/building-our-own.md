# Building our own: an original Godot 4 game inspired by the genre

This is a practical plan for a solo developer. Where it states a fact, a source is cited. The rest is design and engineering judgement, marked **(recommendation)**.

## Ground rules: inspired, not cloned

- Use **no** names, characters, heroes, art, UI layouts, icons, music, event names or level layouts from Kingshot, Whiteout Survival, Last War, Kalpa or similar games. Genre mechanics (timers, a building tree, a troop triangle) are common conventions. Specific expression is not.
- Apple's guideline 4.1 (Copycats) tells developers to come up with their own ideas. It forbids copying a popular app or making minor changes to another app's name or UI. It also forbids using another developer's brand, icon or product name without approval. [Primary] [1]
- Industry press shows the reputational cost even for large studios: Kingshot faced accusations that early ads resembled the indie game *Thronefall*. [Secondary] [8]
- **(recommendation)** Pick your own setting and hook. For example: a river-delta trading town, a sky-island colony or a mythological setting from your own culture. Kalpa's Indian-mythology angle shows how a specific culture can be a distinctive hook. [Secondary] [9]

## What to borrow (structurally) vs what to skip

| Borrow (genre structure) | Skip for a solo v1 |
|---|---|
| A gating "core building" with an upgrade tree | Shared persistent server world with thousands of players |
| Real-time production and build timers | Alliances, chat, KvK, server seasons |
| A small troop triangle plus hero leaders | Gacha with hundreds of heroes |
| Waves or raids that test your defences (TD front end) | Speed-up economies tuned for whales |
| A light survival/people layer (assign workers) | Ad funnels built on mini-games that aren't in the game |

## Minimal viable scope (single-player, offline-first)

**(recommendation)** Target a premium or lightly monetised single-player "city plus defence" game that is complete in 8–15 hours of play:

1. **One town map** on a fixed isometric grid of about 20×20 to 30×30 tiles.
2. **8–12 building types:** core hall, 3 resource producers, storage, barracks, workshop/research, wall/tower, house, plus one or two specials.
3. **3 resources** plus one premium-feel currency that you earn in-game only for v1.
4. **3 troop classes** in a triangle, each with 3 tiers.
5. **6–10 heroes** with one passive and one active skill each, unlocked through story or achievements rather than gacha.
6. **Threat loop:** timed raids that hit your town (tower-defence style, using the real game), plus a **small single-player campaign map** of 15–30 nodes to attack (expeditions resolved by auto-battle).
7. **Offline progress:** production and timers continue while the app is closed, with a cap.
8. **Meta progression:** research tree and hero levels.

Leave for later: PvP, alliances, cloud saves, live events, any IAP.

## Core systems to build first (in order)

1. **Data layer.** Define buildings, troops, heroes and research as data, not code (see the Godot notes below). Each building type has per-level cost, build time, output, storage cap and prerequisites.
2. **Clock and timers.** One `GameClock` autoload. Every timer stores an absolute `finish_unix_time`, not a countdown, so offline time and app suspension resolve correctly. On load, compute elapsed time and fast-forward production. **(recommendation)** Clamp backward clock changes to deter device-clock cheating. Single-player cheating mostly doesn't matter, so don't over-engineer it.
3. **Economy tick.** Resource output equals rate × elapsed time, capped by storage. Do this as a pure function so you can unit-test and simulate it.
4. **Grid and placement.** An isometric grid with footprint occupancy, valid/invalid placement preview, move and rotate.
5. **Build queue.** One or two concurrent builder slots. That alone creates the "what next?" decision without any monetisation.
6. **Troops and training queue.** Barracks train units over time. A hospital or recovery option softens losses.
7. **Combat resolution.**
   - *Expeditions:* deterministic auto-resolve. Run a round-based simulation over troop stacks with the class-triangle multipliers and hero buffs, plus a seeded RNG for replays. Show the result as a short animated battle or report.
   - *Raids on your town:* a real-time tower-defence scene in the same town map. Walls and towers are buildings, and enemies path to the core hall. This is your "TD front end", built into the real game rather than fake ads.
8. **Heroes.** Assign a hero to lead a march or garrison. Each hero has a stat buff, one active skill in raids and a level/equipment track.
9. **Research tree.** Data-driven nodes that apply modifiers (production +x%, training time −y%).
10. **Save/load, settings, tutorial**, then content and balancing.

**(recommendation)** Build a headless economy simulator early: a script that plays N days with a simple strategy and charts progression. Timer games live or die by their pacing curves.

## Offline/single-player vs server

| Option | What it gives | Cost and complexity |
|---|---|---|
| **Fully offline (recommended v1)** | No backend, no ongoing cost, works on planes, simple store review | Cheating is possible but harmless. No social features. |
| **Offline plus cloud save / leaderboards** | Platform services such as Game Center or Play Games for leaderboards and achievements, plus optional cloud save | Low. You must handle conflicts between devices. |
| **Async PvP** (attack snapshots of other players' towns) | Social feel without real-time servers. Store base layouts and resolve attacks on the attacker's device or a small server function. | Medium. Needs a backend, accounts, anti-cheat and moderation. |
| **True shared-world 4X** | The genre's real format | High. Needs authoritative servers, a persistent database, matchmaking, chat moderation, 24/7 ops and live events. This is where the big games' budgets go. **Not realistic solo.** |

**(recommendation)** Design the data model so that combat and economy are pure, deterministic functions of state plus seed. Then you can move them server-side later for async PvP without a rewrite.

## Godot 4 tech notes

- **Camera / map:**
  - *2D isometric:* use a `TileMapLayer` with a TileSet whose tile shape is set to **Isometric** (Square, Isometric, Half-Offset Square and Hexagon are supported). Adjust Tile Layout and Tile Offset Axis as needed. [Primary] Godot docs [3]. Use Y-sort for buildings and units, and keep the occupancy grid as your own data rather than relying on tile data.
  - *3D "fake iso" (the look of the genre leaders):* use a `Camera3D` with orthographic projection, tilted about 30–45° and fixed in yaw, with pan, pinch-zoom and clamped bounds. Low-poly models with baked or simple lighting perform well on phones. **(recommendation)**
- **Renderer:** Godot 4's **Mobile** renderer is the mobile default and suits newer devices (Vulkan/Metal). The **Compatibility** (OpenGL) renderer reaches the widest range of hardware, including older phones and web, but has fewer features. [Primary] Godot docs [4]. **(recommendation)** For a stylised iso game aimed at low-end Android, start with Compatibility.
- **Data-driven content:** define `BuildingDef`, `TroopDef`, `HeroDef` and `ResearchNode` as **custom `Resource` classes** (`extends Resource`, `class_name`, `@export` fields). Edit them in the Inspector and save them as `.tres` text files, which work well with git. [Primary] Godot docs [5]. Avoid inner classes in resource scripts, because their exported properties won't serialise correctly. [5]
- **Save system:** keep *definitions* (Resources) separate from *player state*. Save player state to `user://` using JSON (readable, easy to debug, but you must convert Vector2, Color and similar yourself) or binary `FileAccess.store_var`/`get_var` (smaller, supports more types). Use `ConfigFile` for settings, not game state. [Primary] Godot docs [6]. **(recommendation)** Version your save format (`"save_version": 3`) with migration functions. Write to a temp file and rename it so a crash mid-save can't corrupt the save. Save on `NOTIFICATION_APPLICATION_PAUSED` and when focus is lost on mobile.
- **Mobile performance (recommendations):**
  - Avoid ticking hundreds of nodes every frame. Process the economy in a single manager on a timer, and update labels only when values change.
  - Pool enemies and projectiles in raids. Use `MultiMeshInstance` for crowds in 3D.
  - Use texture atlases, compressed textures (ETC2/ASTC), a capped frame rate (30 fps on the town screen, 60 fps in raids) and low-processor mode in menus.
  - Test on a cheap Android device early.
- **UI:** use Godot `Control` containers and themes. Design for portrait or landscape from day one; Kalpa's reviewer specifically criticised its portrait orientation [9]. Make touch targets at least about 9 mm.
- **Testing:** unit-test the pure economy and combat functions (for example with GUT or gdUnit4), plus the headless pacing simulator.

## Pitfalls

- **Server costs and live ops:** a shared-world game needs servers to run every day, a database, moderation and a steady stream of events. The leaders run three-layer live-ops calendars (daily, feature and large seasonal events). [Estimate/analysis] Sensor Tower [7]. A solo developer can't match that. Ship offline and add only what you can maintain.
- **User acquisition economics:** the genre's leaders win with very large, continuous ad spend and thousands of creatives. [Estimate] Appfigures [10]; Naavik [11]. Don't plan on competing through paid UA. Lean on a distinctive theme, wishlists, community and storefront features.
- **Misleading ads:** advertising mini-games that aren't in the product draws player backlash and hurts retention. [Analysis] Naavik [11]. Show your real game.
- **Monetisation ethics and store policy:**
  - Any paid randomised item (loot box or gacha) must disclose its **odds before purchase** on both Apple (3.1.1) and Google Play (Payments policy). [Primary] [1], [2]
  - Some regions add rules: Korea requires probability display, and Brazil restricts loot boxes for minors. [Primary] Google Play regional requirements [12]
  - **(recommendation)** For v1, prefer a premium price or a one-time "supporter pack" or cosmetics, with no pay-to-skip-timers. If you add speed-ups later, cap them and keep progression fun without paying.
- **Age rating and chat:** adding chat or user-generated content raises moderation and age-rating obligations. Kingshot's listing, for example, declares messaging/chat and loot boxes in its age rating. [Primary] [13]
- **Scope creep:** the genre's depth comes from years of content. Lock the MVP list above and resist adding alliances or PvP until the single-player loop is fun on its own.
- **Timer pacing:** long waits without anything to spend money on feel empty. Make sure the player always has a meaningful parallel activity, such as a raid, an expedition, layout optimisation or research choices. **(recommendation)**

## Suggested milestone plan (recommendation)

1. **Week 1–2:** data Resources, GameClock, economy tick, a headless simulator.
2. **Week 3–4:** iso grid, placement, build queue, save/load.
3. **Week 5–6:** troops, auto-resolve expeditions, campaign map.
4. **Week 7–8:** tower-defence raids on the town, heroes.
5. **Week 9–10:** research tree, tutorial, onboarding (the casual-first hook: a raid in the first minute).
6. **Then:** content, balancing with the simulator, mobile performance pass, store assets, then a soft launch on Android (as Kalpa did) before iOS.

## Sources

1. Apple App Store Review Guidelines (3.1.1 loot box odds; 4.1 Copycats): https://developer.apple.com/app-store/review/guidelines/
2. Google Play Console Help, Payments policy (odds disclosure for randomised items): https://support.google.com/googleplay/android-developer/answer/9858738?hl=en
3. Godot docs, Using TileSets (isometric tile shape, TileMapLayer): https://docs.godotengine.org/en/stable/tutorials/2d/using_tilesets.html
4. Godot docs, Overview of renderers (Forward+, Mobile, Compatibility): https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html
5. Godot docs, Resources (custom Resource data containers): https://docs.godotengine.org/en/stable/tutorials/scripting/resources.html
6. Godot docs, Saving games (JSON vs binary, ConfigFile): https://docs.godotengine.org/en/stable/tutorials/io/saving_games.html
7. Sensor Tower, live-ops strategies of top-grossing mobile games [Estimate/analysis]: https://sensortower.com/blog/top-grossing-mobile-games-live-ops-strategies-2025-report
8. Udonis, Kingshot analysis (Thronefall ad resemblance allegations) [Secondary]: https://www.blog.udonis.co/mobile-marketing/mobile-games/kingshot
9. GamingonPhone, Kalpa: Mythic Hero Defense early access (May 2025) [Secondary]: https://gamingonphone.com/news/kalpa-mythic-hero-defense-studio-sirahs-new-td-strategy-title-starts-early-access-on-android
10. Appfigures, Kingshot $500M analysis [Estimate]: https://appfigures.com/resources/insights/kingshot-500m-revenue-century-games
11. Naavik, "How Last War Is Winning the 4X Game" [Estimate/analysis]: https://naavik.co/digest/how-last-war-is-winning-the-4x-game/
12. Google Play Console Help, Requirements for specific countries/regions: https://support.google.com/googleplay/android-developer/answer/6223646?hl=en
13. Kingshot on the App Store (age rating declarations): https://apps.apple.com/us/app/6739554056
