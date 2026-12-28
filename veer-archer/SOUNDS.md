# Sounds of Vanar Veer Dhira

No sound comes from Realm of Shadows or Zombie Express. Everything recorded below is CC0 (free, also for sale, no credit needed), from https://opengameart.org/content/<page>. Checked 23 December 2026.

| Used for | Page |
|---|---|
| Music: `music.wav` (main layer) and `drums.wav` (extra layer, comes in when a fight gets hard) | a-newcomer-indian-tense-music |
| Demon dog | dog-sounds, dog-snarl-grunt-grumble, monster-snarls (only its first growl) |
| Foot soldier | male-gruntyelling-sounds (taken under its CC0 option), grunts-male-death-and-pain |
| Lizard | small-dino-raspy-calls, steam-release-sounds, alien-sounds-0 |
| Shaman | evil-cackle-laugh-2, witch-cackle, goblins-sound-pack |
| Cave troll | orc-voice, cc0-deep-monster-roar, male-gruntyelling-sounds, grunts-male-death-and-pain |
| Jungle air (level 2) `jungle.wav` | ambient-bird-sounds, cicada-sounds, bird-chirping-sounds |
| Stone gargoyle (level 2) | 80-CC0 creature SFX packs, 75-cc0-breaking-falling-hit-sfx; wings: large-wings-flap |
| Horned brute (level 2) | osare-minotaur-sounds (taken under its CC0 option), 80-CC0 creature SFX packs |
| Staff and hits | 100-cc0-metal-and-wood-sfx, 35-wooden-crackshitsdestructions, punch, swish-bamboo-stick-weapon-swhoshes |
| Fire, stone, steps, thunder, coins, pots, chest | fire-staff-sound-effects, chunky-explosion, 75-cc0-breaking-falling-hit-sfx, 100-cc0-sfx-2, 80-cc0-rpg-sfx, fantasy-accessory-sfx-library |

Made by our own code: `theme.wav`, the flute melody on the way (composed for this game, `game/tools/make_theme.py`; no licence needed), level up, treasure bells, name card (`arrive`), morning air, breath, chariot.

- `game/tools/cut_sounds.py` cuts and layers the recordings in `art/sound_sources/`; then `game/tools/make_sounds.py` makes our own and measures all files. Run both in that order.
- A new demon needs `<kind>_show`, `_attack`, `_hurt` and `_die`, plus its counts in `SET` in `game/scripts/sfx.gd`.
- Rule: only the dog may sound like a dog. The user noticed that deep animal growls all sound alike; give people-shaped demons human voices and other creatures their own kind of sound.
- `art/old_sounds/` holds the replaced files (Zombie Express copies and early computer-made ones). Not used by the game.
