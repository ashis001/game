# Research: a top-down hit game for mobile and web

*December 2026*

## 1. The short answer

Build a **portrait, one-thumb, top-down action roguelite**. You move by dragging and your hero attacks on its own. Each run lasts 4–8 minutes, you pick an upgrade card every 30–60 seconds, and a persistent hero and gear meta-game keeps you coming back.

On mobile, this is the most proven top-down shape that people find hard to quit. Archero, Survivor.io, Archero 2 and Capybara Go are all built on it. It also runs well in a browser with a light 2D engine.

"AAA" for a small team should mean **AAA *feel***: tight controls, heavy feedback effects ("juice"), consistent art, punchy audio and smooth 60 fps. It should not mean AAA *scope*.

---

## 2. What the market says

| Game | Genre / loop | Data point | Lesson |
|---|---|---|---|
| **Archero** (Habby) | Top-down; move to dodge, stop to shoot; room-by-room roguelite | D1 49% / D7 23% / D30 11% (data.ai via Naavik) | The best long-term retention in the genre came from a skill-based "stop to shoot" control plus deep gear progression |
| **Survivor.io** (Habby) | Survivor-like horde mode, auto-attack | D1 44% / D7 15% / D30 4%. Still earning about **$5M a month** three years after launch | Huge early appeal, but weaker long-term hold. It survives on constant updates and LiveOps |
| **Archero 2** (Habby, 2025) | Archero loop plus more hero and build depth | **$32.8M in its first 30 days**, **$175.9M** in 2025 | A sequel that refines a proven loop beats starting over from scratch |
| **Brawl Stars** (Supercell) | Top-down 3-minute arena PvP, hero collection | About 44/20/12 retention. Revenue rose about 47% in March 2026 after an update that helped returning players catch up | Depth that unlocks over time, plus a good welcome for returning players |
| **Squad Busters** (Supercell) | Top-down, chaotic squad collecting | About **$70M in year one** vs Brawl Stars' **$340M** | Even Supercell failed with a weak core loop and a thin economy. **The 30-second loop has to be fun before anything else** |
| **Vampire Survivors** | Premium survivor-like | Created the genre | Endless unlocks and secret evolutions keep players chasing "one more" |

**Retention targets to aim for:** D1 ≥ 40%, D7 ≥ 15–20%, D30 ≥ 8%. Hybrid-casual games now retain players better than traditional casual games at D7 (Sensor Tower, State of Gaming 2026). That makes hybrid-casual the right place for a small studio.

**Web portals:** Poki has more than 100M MAU and CrazyGames reports tens of millions, but much of that traffic is from desktops. The game therefore has to work in portrait on a phone *and* letterboxed on desktop with keyboard controls (WASD).

---

## 3. Why players "never want to quit": the mechanics that matter

1. **Fun within 3 seconds.** No menus before the first enemy. The tutorial is the first run.
2. **One-thumb control.** Drag anywhere to move and attack automatically. Archero's "stop to shoot" adds skill: standing still is powerful but dangerous. This is the main thing that separates the D30 11% games from the 4% games.
3. **A meaningful choice every 30–60 seconds.** Pick one of three upgrade cards, with combos and evolutions (for example, weapon + passive = an evolved weapon). Each choice gives a small hit of anticipation.
4. **The run grows into a power fantasy.** You start weak and end clearing the screen. Danger rises to match, so the last minute feels heroic.
5. **Short runs that end in a "near miss".** Losing to a boss with 5% of its health left drives the "one more run" feeling. Show "Boss HP: 5%" on the death screen.
6. **The meta-game always moves.** Every run, even a loss, pays out something: gold, shards, account XP. Hero, gear, talent tree and base upgrades sit outside the run.
7. **Many goals at once.** Daily quests, a battle-pass track, chapter stars, achievements, collection completion. At any moment one of them is almost done.
8. **Variety in content.** Chapters with new biomes, enemy types, bosses and modifiers. Heroes that change how you play, not just stats.
9. **A good return for lapsed players.** Gifts for coming back and free catch-up levels. This is what turned Brawl Stars around in 2026.
10. **Fair monetization.** Rewarded ads for revive, double loot and a free chest. Cosmetics. No hard paywall. Squad Busters' paid consumables hurt its retention.

---

## 4. Recommended concept (original IP)

### Working title: **"Emberwake"**

You are the last Lantern-Bearer, pushing back a living darkness that is swallowing the world. The setting is stylized dark-fantasy with bright light effects. Your lantern's glow is both your light source and your health. This gives the game a strong visual identity: a warm light circle against cold shadow creatures, which reads well on a phone screen and in store screenshots.

**Core loop (one run, about 6 minutes)**
- The run is a portrait arena made of 5–10 linked rooms, or a horde arena for "Endless" mode.
- **Drag to move. When you stand still, your lantern flares** and auto-fires your weapon at triple rate. That is the skill expression.
- Killing enemies drops ember XP. Each level-up offers **3 skill cards** (projectiles, orbitals, area effects, summons, elemental effects).
- Elites drop **relics**, which change the rules (for example, "your dash leaves fire" or "each kill extends your light").
- The chapter ends with a boss that has readable attack patterns and a 2–3 phase fight.

**Meta loop**
- **Heroes (6 at launch):** each has a unique passive and starting weapon. Examples: Knight (shield bash), Alchemist (potions), Ranger (piercing shot), Witch (summons).
- **Gear:** 6 slots, with merge-to-upgrade rarity tiers.
- **Haven (base):** rebuild a village as you clear chapters. It is your visual progress and unlocks features over time (blacksmith, shrine, tavern).
- **Talent tree** funded by account level.
- **Chapters:** 10 at launch, 3 biomes, 30+ enemy types, 10 bosses.
- **Daily systems:** a daily challenge with a fixed seed and leaderboard, quests, a login calendar and a weekly event mode.

**Session design**
- Opening the game to completing the first run: about 7 minutes.
- Every session ends with something to collect and a timer to come back to (chest unlock, Haven build).

---

## 5. Tech plan for web and mobile

| Option | Pros | Cons | Verdict |
|---|---|---|---|
| **Phaser 3/4 (TypeScript)** | Lightest web builds, mature, good mobile WebGL, easy to package for CrazyGames and Poki | 2D only | ✅ **Recommended** |
| PixiJS + custom logic | Fastest renderer, full control | You write physics, scenes and audio yourself | Good if you want maximum performance |
| Godot 4 web export | Great editor | Larger build (about 9MB empty), GDScript only on web, reports of stutter on mobile web | Fine for apps, riskier for web portals |
| Three.js (2.5D) | Real 3D "AAA" look | Harder to hold 60 fps on cheap Android phones | Only if 3D is essential |

**Shipping path:** one TypeScript and Phaser codebase.
- **Web:** CrazyGames and Poki SDKs (ads and saves).
- **Mobile apps:** wrap with **Capacitor** for the App Store and Google Play (AdMob rewarded ads, in-app purchases, cloud save).

**Performance budget:**
- 60 fps on a mid-range Android phone from about 2021 with 300+ enemies on screen. Use object pooling, sprite atlases, a single draw-batch layer and a spatial hash for collisions.
- Initial download under 8MB, with chapter assets lazy-loaded.

**Making it look AAA without a AAA team:**
- One consistent art pack style, plus normal-mapped lighting or additive glow sprites for the lantern effect.
- Screen shake, hit-stop (30–60 ms), damage numbers, particle bursts, squash and stretch, and a camera that leads slightly ahead of movement.
- Layered audio (each hit plays a randomized pitch variant) and adaptive music intensity.
- UI that feels tactile: buttons bounce and chests open with anticipation.

---

## 6. Build roadmap

1. **Weeks 1–2: core fun prototype.** Movement, flare-shoot, 3 enemies, 10 skill cards, 1 boss. Test with 5 people and only continue if they play 3+ runs without being asked.
2. **Weeks 3–5: content and meta.** 3 heroes, gear, 5 chapters, Haven version 1, save system.
3. **Weeks 6–7: juice and audio pass, performance on real phones.**
4. **Week 8: web launch** on CrazyGames. Measure D1 and D7 and average session length.
5. **Weeks 9+: mobile app** via Capacitor, events and LiveOps, more chapters.

---

## Sources
- [Naavik: Survivor.io, Archero's footsteps (D1/D7/D30 data)](https://naavik.co/deep-dives/survivorio-archeros-footsteps/)
- [PocketGamer.biz: Archero 2 makes $32.8M in first 30 days](https://www.pocketgamer.biz/archero-2-makes-328m-in-first-30-days-from-player-spending)
- [PocketGamer.biz: Top grossing mobile games of 2025](https://www.pocketgamer.biz/the-top-grossing-mobile-games-of-2025)
- [Global Games Forum: Survivor.io still at $5M a month](https://www.globalgamesforum.com/news/how-survivor.io-continues-to-pull-in-5-million-a-month-three-years-later)
- [PocketGamer.biz: March 2026 charts, Brawl Stars up nearly 50%](https://pocketgamer.biz/march-2026-mobile-game-charts-brawl-stars-revenue-rises-nearly-50/)
- [Supercell CEO letter](https://supercell.com/en/news/the-best-games-havent-been-made-yet/)
- [Deconstructor of Fun: Squad Busters vs Brawl Stars](https://deconstructoroffun.com/blog/2024/9/30/4-x-reasons-why-squad-busters-suffers-while-brawl-stars-soars)
- [Mobidictum: Supercell's experimental era](https://mobidictum.com/what-we-learned-from-supercells-experimental-era/)
- [Global Games Forum: State of Gaming 2026 data](https://www.globalgamesforum.com/news/state-of-gaming-heres-what-the-mobile-data-actually-says)
- [Adjust: Gaming app insights 2026](https://www.adjust.com/blog/gaming-app-insights-2026/)
- [Tech-Insider: CrazyGames vs Poki 2026](https://tech-insider.org/crazygames-vs-poki-vs-coolmath-games-2026/)
- [Cinevva: Web game engines compared 2026](https://app.cinevva.com/guides/web-game-engines-comparison)
- [Godot forum: web export stutter on mobile](https://forum.godotengine.org/t/godot-4-web-export-stutters-on-mobile-its-probably-your-art-pipeline-not-your-code-31fps-to-60fps-benchmarks-inside/143268)
