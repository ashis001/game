class_name Balance
extends RefCounted
## Every number that decides how hard the endless campaign is lives here, so tuning
## difficulty is a one-file edit.
##
## The curve: everything grows by GROWTH per level (enemy health, coin income, prices).
## Level 1–2 are softened (RAMP) so new players win first try. From level 3 on, enemies
## are tuned ahead of a player who never upgrades, so a boss usually takes 2–3 attempts:
## coins from each attempt are kept, spent on weapon/power upgrades, and the next try wins.
## A new weapon tier unlocks every TIER_EVERY levels; its base power is slightly above the
## previous tier fully upgraded, so a new tier always feels like a step up.

const GROWTH := 1.18            # per-level growth of enemy health and of coin income/prices
const DMG_GROWTH := 1.11        # per-level growth of enemy damage
const RAMP := [0.6, 0.82, 1.0]  # softening for level 1, 2, 3+
const TIER_EVERY := 4           # a new weapon tier every 4 campaign levels
const TIER_STEP := 2.2          # tier T base = tier T-1 base × 2.2 (≈ 6% above T-1 at max upgrade)
const WEAPON_UP_STEP := 0.12    # +12% of the tier's base per upgrade level
const WEAPON_MAX := 10

static func _ramp(level: int) -> float:
	return RAMP[clampi(level - 1, 0, RAMP.size() - 1)]

static func enemy_hp(level: int) -> float:
	return pow(GROWTH, level - 1) * _ramp(level)

static func enemy_dmg(level: int) -> float:
	return pow(DMG_GROWTH, level - 1) * _ramp(level)

## Bosses get an extra margin from level 3 (the "needs an upgrade" wall), and every
## 5th level is a Champion boss with a further boost.
static func boss_hp(level: int) -> float:
	var m := enemy_hp(level) * (1.0 if level < 3 else 1.25)
	if level % 5 == 0:
		m *= 1.3
	return m

static func boss_dmg(level: int) -> float:
	return enemy_dmg(level) * (1.0 if level < 3 else 1.1) * (1.15 if level % 5 == 0 else 1.0)

## Coin income and every coin price grow together, so the shop stays reachable forever.
static func coin_scale(level: int) -> float:
	return pow(GROWTH, level - 1)

static func round_price(v: float) -> int:
	if v < 100.0:
		return int(round(v / 5.0) * 5)
	if v < 1000.0:
		return int(round(v / 10.0) * 10)
	return int(round(v / 50.0) * 50)

static func potion_price(level: int) -> int:
	return round_price(40.0 * coin_scale(level))

# ---------------- weapon tiers ----------------

const TIER_NAMES := ["Iron", "Steel", "Knight's", "Runed", "Dragonbone", "Celestial", "Abyssal", "Godforged"]
const RARITY := [
	["Common", Color(0.82, 0.82, 0.8)], ["Uncommon", Color(0.45, 0.9, 0.45)], ["Rare", Color(0.35, 0.65, 1.0)],
	["Epic", Color(0.75, 0.45, 1.0)], ["Legendary", Color(1.0, 0.7, 0.25)], ["Mythic", Color(1.0, 0.35, 0.35)],
]

## Campaign level at which tier `t` (1-based) of a weapon family opens in the Blacksmith.
static func tier_unlock_level(t: int, family_start: int) -> int:
	return family_start + TIER_EVERY * (t - 1)

## Highest tier the player may buy at this campaign level.
static func max_tier(level: int, family_start: int) -> int:
	if level < family_start:
		return 0
	return 1 + (level - family_start) / TIER_EVERY

static func tier_name(t: int) -> String:
	var i := t - 1
	if i < TIER_NAMES.size():
		return TIER_NAMES[i]
	return "%s +%d" % [TIER_NAMES[-1], i - TIER_NAMES.size() + 1]

static func rarity(t: int) -> Array:
	return RARITY[clampi(t - 1, 0, RARITY.size() - 1)]

## Damage multiplier of a weapon at tier `t`, upgrade level `u` (1..WEAPON_MAX).
static func weapon_power(t: int, u: int) -> float:
	return pow(TIER_STEP, max(t, 1) - 1) * (1.0 + WEAPON_UP_STEP * (clampi(u, 1, WEAPON_MAX) - 1))

## Coin price of buying tier `t` (tier 1 of the starter sword is free).
static func tier_price(t: int, family_start: int) -> int:
	var lvl := tier_unlock_level(t, family_start)
	return round_price(700.0 * coin_scale(lvl) * (1.0 + 0.25 * (t - 1)))

static func weapon_upgrade_price(t: int, u: int, family_start: int) -> int:
	var lvl := tier_unlock_level(t, family_start)
	return round_price(70.0 * coin_scale(lvl) * pow(1.28, u - 1))

# ---------------- training & powers ----------------

## Core training (health, might, stamina) keeps rising with the campaign: 10 ranks plus 2 per level.
static func training_cap(base_cap: int, endless: bool, level: int) -> int:
	return base_cap + (2 * (level - 1) if endless else 0)

static func training_price(base: int, rank: int) -> int:
	return round_price(base * pow(1.32, rank))

static func power_cap(level: int) -> int:
	return 5 + level / 3

static func power_price(base: int, rank: int) -> int:
	return round_price(max(300, base) * 0.6 * pow(1.38, rank))
