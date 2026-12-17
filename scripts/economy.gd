extends Node
## Wallet + catalog (autoload "Shop").
## Coins: earned by playing, spent on weapons, training upgrades, powers, potions.
## Gems:  rare (bosses, daily reward, ads) or bought; spent on revives, skins, coin bundles.

signal wallet_changed

## Weapon families and the campaign level where each one's tier 1 opens. Every family then
## gains a new tier every Balance.TIER_EVERY levels (see balance.gd for the power curve).
const FAMILY_START := {"sword": 1, "staff": 2, "greatsword": 3, "dual": 4}
const FAMILY_ORDER := ["sword", "staff", "greatsword", "dual"]
const WEAPON_MAX := Balance.WEAPON_MAX

const UPGRADES := {
	"vitality": {"name": "Vitality", "desc": "+10% max health", "max": 10, "base": 120, "endless": true},
	"might": {"name": "Might", "desc": "+7% damage with every weapon", "max": 10, "base": 150, "endless": true},
	"endurance": {"name": "Endurance", "desc": "+10% stamina, faster recovery", "max": 10, "base": 100, "endless": true},
	"focus": {"name": "Battle Focus", "desc": "Weapon Art charges 12% faster", "max": 6, "base": 180},
	"satchel": {"name": "Potion Satchel", "desc": "+1 potion slot, potions heal 5% more", "max": 4, "base": 260},
	"fortune": {"name": "Fortune", "desc": "+10% coins from everything", "max": 8, "base": 220},
}
const UPGRADE_ORDER := ["vitality", "might", "endurance", "focus", "satchel", "fortune"]

const POWERS := {
	"titan": {"name": "Titan Blade", "desc": "Transform: wield a giant sword of light for 9 seconds", "unlock": 1, "price": 0, "cd": 22.0, "color": Color(1.0, 0.85, 0.4)},
	"lightning": {"name": "Thunder Call", "desc": "Lightning strikes the 3 nearest foes", "unlock": 2, "price": 0, "cd": 14.0, "color": Color(0.6, 0.8, 1.0)},
	"frost": {"name": "Frost Nova", "desc": "Blast of ice: damages and slows all nearby enemies", "unlock": 4, "price": 700, "cd": 18.0, "color": Color(0.55, 0.9, 1.0)},
	"heal": {"name": "Healing Light", "desc": "Restore 35% health over 3 seconds", "unlock": 5, "price": 900, "cd": 30.0, "color": Color(0.5, 1.0, 0.6)},
	"meteor": {"name": "Meteor", "desc": "Call down a meteor for massive area damage", "unlock": 7, "price": 1500, "cd": 24.0, "color": Color(1.0, 0.5, 0.2)},
}
const POWER_ORDER := ["titan", "lightning", "frost", "heal", "meteor"]

const GEM_ITEMS := {
	"revive": 10,
	"skin_shadow": 80,
	"skin_gold": 150,
	"coins_small": 30,    # -> 600 coins
	"coins_big": 120,     # -> 3000 coins
}

## Real-money products. Prices shown here are placeholders for test mode; the live
## price comes from Google Play once billing is connected.
const PRODUCTS := {
	"gems_80": {"name": "Pouch of Gems", "gems": 80, "price": "₹79"},
	"gems_450": {"name": "Chest of Gems", "gems": 450, "price": "₹399", "tag": "POPULAR"},
	"gems_1000": {"name": "Hoard of Gems", "gems": 1000, "price": "₹799", "tag": "BEST VALUE"},
	"starter": {"name": "Warden's Starter Pack", "gems": 100, "coins": 1500, "weapon": "staff", "price": "₹149", "once": true, "tag": "ONE TIME"},
	"double_coins": {"name": "Coin Doubler (forever)", "perk": "double_coins", "price": "₹299", "once": true},
}

var coins := 0:
	set(v):
		coins = max(0, v)
		Save.set_value("coins", coins)
		wallet_changed.emit()
var gems := 0:
	set(v):
		gems = max(0, v)
		Save.set_value("gems", gems)
		wallet_changed.emit()

func _ready() -> void:
	coins = int(Save.get_value("coins", 0))
	# old saves kept "shards"; they become gems one time
	if Save.cfg.has_section_key("save", "shards") and not Save.cfg.has_section_key("save", "gems"):
		gems = int(Save.get_value("shards", 0))
	else:
		gems = int(Save.get_value("gems", 0))

func reload() -> void:
	coins = int(Save.get_value("coins", 0))
	gems = int(Save.get_value("gems", 0))

# ---------------- coins with perks ----------------

func coin_mult() -> float:
	return 1.0 + 0.1 * rank("fortune")

## Coins paid by a reward (missions, daily): not counted as "earned" by missions.
func grant_coins(n: int) -> void:
	coins += n

func add_coins(n: int) -> int:
	var got := int(round(n * coin_mult()))
	coins += got
	return got

func can_afford(price: int, gem := false) -> bool:
	return (gems if gem else coins) >= price

func spend(price: int, gem := false) -> bool:
	if not can_afford(price, gem):
		return false
	if gem:
		gems -= price
	else:
		coins -= price
	Sfx.play("buy")
	return true

# ---------------- training upgrades ----------------

func rank(id: String) -> int:
	return int(Save.get_value("up_" + id, 0))

func upgrade_cost(id: String) -> int:
	return Balance.training_price(UPGRADES[id]["base"], rank(id))

## Core training keeps rising with the campaign so there is always something to work toward.
func upgrade_max(id: String) -> int:
	return Balance.training_cap(UPGRADES[id]["max"], UPGRADES[id].get("endless", false), campaign_level())

func buy_upgrade(id: String) -> bool:
	if rank(id) >= upgrade_max(id) or not spend(upgrade_cost(id)):
		return false
	Missions.track("upgrade")
	Save.set_value("up_" + id, rank(id) + 1)
	return true

# ---------------- weapons (families × tiers × upgrade levels) ----------------

func potion_price() -> int:
	return Balance.potion_price(campaign_level())

## Owned tier of a weapon family (0 = not owned). Old saves that owned a weapon get tier 1.
func weapon_tier(id: String) -> int:
	var t := int(Save.get_value("wtier_" + id, -1))
	if t < 0:
		t = 1 if (id == "sword" or (Save.get_value("weapons", ["sword"]) as Array).has(id)) else 0
	return t

func weapon_level(id: String) -> int:
	return int(Save.get_value("wlvl_" + id, 1))

func owned_weapons() -> Array:
	var out := []
	for id in FAMILY_ORDER:
		if weapon_tier(id) > 0:
			out.append(id)
	return out

func weapon_power(id: String) -> float:
	return Balance.weapon_power(weapon_tier(id), weapon_level(id))

## Highest tier the campaign has opened for this family.
func tier_available(id: String) -> int:
	return Balance.max_tier(campaign_level(), FAMILY_START[id])

func next_tier_unlock_level(id: String) -> int:
	return Balance.tier_unlock_level(weapon_tier(id) + 1, FAMILY_START[id])

func tier_price(id: String, t: int) -> int:
	if id == "sword" and t == 1:
		return 0
	return Balance.tier_price(t, FAMILY_START[id])

func weapon_upgrade_cost(id: String) -> int:
	return Balance.weapon_upgrade_price(weapon_tier(id), weapon_level(id), FAMILY_START[id])

func grant_weapon(id: String) -> void:
	if weapon_tier(id) < 1:
		Save.set_value("wtier_" + id, 1)
		Save.set_value("wlvl_" + id, 1)

## Buy the next tier of a family (tier 1 = buying the weapon). Upgrade level starts over at 1,
## but the new tier's base already beats the old tier fully upgraded.
func buy_next_tier(id: String) -> bool:
	var t := weapon_tier(id) + 1
	if t > tier_available(id) or not spend(tier_price(id, t)):
		return false
	Save.set_value("wtier_" + id, t)
	Save.set_value("wlvl_" + id, 1)
	return true

func buy_weapon(id: String) -> bool:
	return weapon_tier(id) == 0 and buy_next_tier(id)

func upgrade_weapon(id: String) -> bool:
	if weapon_tier(id) < 1 or weapon_level(id) >= WEAPON_MAX or not spend(weapon_upgrade_cost(id)):
		return false
	Missions.track("upgrade")
	Save.set_value("wlvl_" + id, weapon_level(id) + 1)
	return true

## Full display name, e.g. "Runed Knightblade".
func weapon_title(id: String, base_name: String, t := -1) -> String:
	if t < 0:
		t = weapon_tier(id)
	return "%s %s" % [Balance.tier_name(max(t, 1)), base_name]

# ---------------- powers ----------------

func campaign_level() -> int:
	return int(Save.get_value("campaign_level", 1))

func power_rank(id: String) -> int:
	return int(Save.get_value("pw_" + id, 0))

func power_unlocked(id: String) -> bool:
	return campaign_level() >= POWERS[id]["unlock"]

func power_upgrade_cost(id: String) -> int:
	return Balance.power_price(POWERS[id]["price"], power_rank(id))

func power_max() -> int:
	return Balance.power_cap(campaign_level())

func buy_power(id: String) -> bool:
	if power_rank(id) > 0 or not power_unlocked(id):
		return false
	if POWERS[id]["price"] > 0 and not spend(POWERS[id]["price"]):
		return false
	Save.set_value("pw_" + id, 1)
	if equipped_power() == "":
		equip_power(id)
	return true

func upgrade_power(id: String) -> bool:
	if power_rank(id) == 0 or power_rank(id) >= power_max() or not spend(power_upgrade_cost(id)):
		return false
	Missions.track("upgrade")
	Save.set_value("pw_" + id, power_rank(id) + 1)
	return true

func equipped_power() -> String:
	var p := str(Save.get_value("power", ""))
	return p if power_rank(p) > 0 else ""

func equip_power(id: String) -> void:
	Save.set_value("power", id)

## Power strength: +20% per rank above 1; cooldown -6% per rank (never below 45%).
func power_mult(id: String) -> float:
	return 1.0 + 0.2 * max(0, power_rank(id) - 1)

func power_cd(id: String) -> float:
	return POWERS[id]["cd"] * max(0.45, 1.0 - 0.06 * max(0, power_rank(id) - 1))

# ---------------- gems ----------------

func buy_coins_with_gems(item: String) -> bool:
	if not spend(GEM_ITEMS[item], true):
		return false
	coins += gem_coin_amount(item)
	return true

## Gem→coin bundles scale with the campaign so they stay worth buying in the endless game.
func gem_coin_amount(item: String) -> int:
	return Balance.round_price((600.0 if item == "coins_small" else 3000.0) * Balance.coin_scale(campaign_level()))

func buy_skin(skin: String) -> bool:
	var key := "skin_" + skin
	if Save.get_value(key, false):
		return false
	if not spend(GEM_ITEMS[key], true):
		return false
	Save.set_value(key, true)
	return true

## Applies a completed real-money purchase (called by Monetize).
func grant_product(id: String) -> void:
	var p: Dictionary = PRODUCTS[id]
	if p.get("once", false):
		Save.set_value("bought_" + id, true)
	if p.has("gems"):
		gems += p["gems"]
	if p.has("coins"):
		coins += p["coins"]
	if p.has("weapon"):
		grant_weapon(p["weapon"])
	if p.has("perk"):
		Save.set_value("perk_" + p["perk"], true)
	Sfx.play("buy")

func product_owned(id: String) -> bool:
	return PRODUCTS[id].get("once", false) and Save.get_value("bought_" + id, false)

func has_perk(perk: String) -> bool:
	return Save.get_value("perk_" + perk, false)

# ---------------- daily reward (login streak) ----------------

const DAILY := [[100, 0], [150, 0], [200, 5], [250, 0], [300, 10], [400, 0], [600, 25]]   # [coins, gems]

func _today() -> int:
	return int(Time.get_unix_time_from_system() / 86400.0)

func daily_available() -> bool:
	return int(Save.get_value("daily_last", -1)) < _today()

func daily_day() -> int:
	var last := int(Save.get_value("daily_last", -1))
	var streak := int(Save.get_value("daily_streak", 0))
	if last < _today() - 1:
		streak = 0
	return streak % DAILY.size()

func claim_daily(mult := 1) -> Array:
	var d := daily_day()
	var r: Array = DAILY[d]
	coins += r[0] * mult
	gems += r[1] * mult
	Save.set_value("daily_streak", d + 1)
	Save.set_value("daily_last", _today())
	Sfx.play("buy")
	return [r[0] * mult, r[1] * mult]
