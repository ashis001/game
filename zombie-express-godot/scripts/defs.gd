class_name Defs
const Z := {
	"walker": {"models": ["Worker", "Old", "Woman"], "hp": 70.0, "speed": 1.6, "wander": 0.7, "dmg": 10.0, "range": 1.5, "cd": 1.3, "h": 1.85, "r": 0.38, "scrap": 2, "xp": 10},
	"runner": {"models": ["Runner"], "hp": 45.0, "speed": 5.0, "wander": 1.0, "dmg": 8.0, "range": 1.4, "cd": 0.9, "h": 1.8, "r": 0.36, "scrap": 2, "xp": 14},
	"brute": {"models": ["Brute"], "hp": 480.0, "speed": 1.9, "wander": 0.8, "dmg": 32.0, "range": 2.4, "cd": 2.4, "h": 2.75, "r": 0.62, "scrap": 12, "xp": 60, "label": "BRUTE"},
	"boss": {"models": ["Brute"], "hp": 3400.0, "speed": 2.1, "wander": 0.8, "dmg": 40.0, "range": 3.1, "cd": 2.2, "h": 3.9, "r": 0.85, "scrap": 60, "xp": 300, "label": "THE STOKER"},
	"spitter": {"models": ["Spitter"], "hp": 80.0, "speed": 2.2, "wander": 0.7, "dmg": 14.0, "range": 11.0, "cd": 2.6, "h": 1.9, "r": 0.45, "scrap": 5, "xp": 25, "label": "SPITTER"},
	"exploder": {"models": ["Exploder"], "hp": 55.0, "speed": 2.7, "wander": 0.8, "dmg": 48.0, "range": 1.8, "cd": 1.0, "h": 1.95, "r": 0.5, "scrap": 4, "xp": 20, "label": "EXPLODER"},
	"screamer": {"models": ["Screamer"], "hp": 90.0, "speed": 2.4, "wander": 0.8, "dmg": 9.0, "range": 1.5, "cd": 1.2, "h": 1.9, "r": 0.38, "scrap": 6, "xp": 30, "label": "SCREAMER"}}
const W := [
	{"id": "ar", "name": "ASSAULT RIFLE", "model": "AssaultRifle", "icon": "w_AssaultRifle", "dmg": 22.0, "rate": 9.0, "mag": 30, "reload": 1.8, "spread": 3.2, "range": 38.0, "recoil": 0.12, "crit": 0.12, "auto": true, "pellets": 1, "noise": 26.0, "len": 0.95, "grip": Vector2(-0.13, -0.17), "fore": 0.34},
	{"id": "shotgun", "name": "SHOTGUN", "model": "Shotgun", "icon": "w_Shotgun", "dmg": 13.0, "rate": 1.3, "mag": 6, "reload": 2.3, "spread": 13.0, "range": 15.0, "recoil": 0.45, "crit": 0.08, "auto": false, "pellets": 8, "noise": 32.0, "len": 1.0, "grip": Vector2(-0.20, -0.09), "fore": 0.4},
	{"id": "pistol", "name": "PISTOL", "model": "Pistol", "icon": "w_Pistol", "dmg": 30.0, "rate": 4.5, "mag": 12, "reload": 1.15, "spread": 1.8, "range": 30.0, "recoil": 0.1, "crit": 0.2, "auto": false, "pellets": 1, "noise": 18.0, "len": 0.35, "grip": Vector2(-0.09, -0.13), "fore": 0.0, "free": true}]
## Rare finds on horde kills, worth running for: one at a time, gone in twenty seconds.
const POWER := {"one": {"name": "ONE SHOT, ONE KILL", "icon": "crosshair", "time": 14.0, "c": Color(1, 0.35, 0.25)}, "ammo": {"name": "FULL LOAD", "icon": "heavy-bullets", "time": 0.0, "c": Color(1, 0.83, 0.35)},
	"blast": {"name": "FIRESTORM", "icon": "minigun", "time": 0.0, "c": Color(1, 0.55, 0.15)}, "scrap": {"name": "DOUBLE LOOT", "icon": "cog", "time": 25.0, "c": Color(0.75, 0.85, 0.95)}, "fix": {"name": "EMERGENCY REPAIRS", "icon": "gear-hammer", "time": 0.0, "c": Color(0.45, 0.9, 0.45)}}
const RES := ["fuel", "scrap", "wood", "food", "medicine", "ammo", "parts", "rare"]
const ICON := {"fuel": "jerrycan", "scrap": "wrench", "wood": "wood-pile", "food": "meat", "medicine": "pill", "ammo": "bullets", "parts": "gear-hammer", "rare": "spark-plug"}
const COLOR := {"fuel": Color(0.95, 0.35, 0.25), "scrap": Color(0.8, 0.8, 0.78), "wood": Color(0.75, 0.55, 0.32), "food": Color(0.9, 0.6, 0.45), "medicine": Color(0.55, 0.9, 0.6), "ammo": Color(1, 0.8, 0.3), "parts": Color(0.7, 0.75, 0.85), "rare": Color(0.6, 0.85, 1)}
const UP := [
	{"id": "armor", "name": "ARMOR PLATING", "desc": "Bolted plates on every car. -15% train damage per level.", "icon": "shield", "max": 3, "cost": {"scrap": 30, "parts": 1}},
	{"id": "turret", "name": "DEFENSE TURRET", "desc": "More damage and a faster rate of fire per level.", "icon": "turret", "max": 3, "cost": {"scrap": 40, "parts": 2}},
	{"id": "engine", "name": "ENGINE", "desc": "The boiler reaches full pressure sooner.", "icon": "steam-locomotive", "max": 3, "cost": {"parts": 2, "scrap": 20}},
	{"id": "storage", "name": "STORAGE", "desc": "+20% loot from every container per level.", "icon": "wooden-crate", "max": 3, "cost": {"wood": 8, "scrap": 15}},
	{"id": "wdmg", "name": "WEAPON DAMAGE", "desc": "+12% damage for every weapon per level.", "icon": "bullets", "max": 5, "cost": {"scrap": 20}},
	{"id": "wreload", "name": "RELOAD SPEED", "desc": "-12% reload time per level.", "icon": "anticlockwise-rotation", "max": 3, "cost": {"parts": 1, "scrap": 10}},
	{"id": "wmag", "name": "EXTENDED MAGS", "desc": "+20% magazine size per level.", "icon": "heavy-bullets", "max": 3, "cost": {"scrap": 25, "parts": 1}},
	{"id": "wrecoil", "name": "RECOIL CONTROL", "desc": "-20% spread and recoil per level.", "icon": "crosshair", "max": 3, "cost": {"scrap": 18}}]
const CRAFT := [
	{"name": "AMMUNITION x30", "icon": "bullets", "cost": {"scrap": 6}, "give": {"ammo": 30}},
	{"name": "MEDICAL KIT", "icon": "first-aid-kit", "cost": {"medicine": 2, "wood": 1}, "kit": "medkits"},
	{"name": "FUEL CONTAINER", "icon": "jerrycan", "cost": {"scrap": 10, "wood": 4}, "give": {"fuel": 1}},
	{"name": "REPAIR KIT", "icon": "wrench", "cost": {"scrap": 8, "parts": 1}, "kit": "repair_kits"},
	{"name": "MECHANICAL PARTS x2", "icon": "gear-hammer", "cost": {"scrap": 15, "rare": 1}, "give": {"parts": 2}}]
## The line, stop by stop. goal: what wakes the waves (three of each); meter: what fills while you hold out.
const M := [
	{"id": "c1m1", "level": "station", "place": "Kestrel Station", "title": "THE LAST DEPARTURE", "sub": "Kestrel Station", "night": false, "diff": 1.0, "mechanic": true, "goal": "fuel", "par": 480, "map": Vector2(0.13, 0.62), "text": "Engine 1907 is the last train still running, and it is dry. Find three cans of fuel before the valley hears you."},
	{"id": "saw", "level": "sawmill", "place": "Blackwater Sawmill", "title": "TIMBER", "sub": "Blackwater Sawmill", "night": false, "diff": 1.15, "mechanic": false, "goal": "logs", "par": 450, "map": Vector2(0.29, 0.30), "text": "Someone dragged whole trunks across the line. Cut through three log jams while the mill's old crew closes in from the fog."},
	{"id": "c1m2", "level": "station", "place": "Kestrel Station", "title": "NIGHT RUN", "sub": "Kestrel Station, after dark", "night": true, "diff": 1.3, "mechanic": false, "goal": "fuel", "par": 480, "map": Vector2(0.25, 0.80), "text": "A cracked boiler brought the 1907 back to Kestrel after sunset. Runners hunt in the dark, and something out there screams."},
	{"id": "harrow", "level": "harrow", "place": "Harrow Bridge", "title": "THIRTY-ONE", "sub": "Harrow Bridge", "night": false, "diff": 1.32, "mechanic": false, "goal": "rescue", "par": 480, "map": Vector2(0.47, 0.60), "text": "The people you came for are scattered on both banks of the Harrow. Find all three groups and bring them to the train. The bridges are the only way over."},
	{"id": "iron", "level": "iron", "place": "The Ironworks", "title": "FIRE AND IRON", "sub": "Ironworks Freight Yard, midnight", "night": true, "diff": 1.42, "mechanic": false, "goal": "power", "par": 480, "map": Vector2(0.63, 0.34), "text": "The yard gate is shut and the power is dead. Start three generators between the furnaces, then hold the train until the gate opens."},
	{"id": "coast", "level": "coast", "place": "The Coast", "title": "LAST TRAIN OUT", "sub": "Saltmere Pier, sunset", "night": false, "diff": 1.55, "mechanic": false, "goal": "beacon", "par": 540, "boss": true, "meter": "SHIP APPROACHING", "map": Vector2(0.80, 0.58), "text": "End of the line. Light three signal fires so the Margaret can find the pier, and hold the shore until she docks. The whole valley has followed you here."}]
const GOAL := {
	"fuel": {"verb": "FIND FUEL", "start": "FIND FUEL FOR THE ENGINE", "icon": "jerrycan", "done": "ENGINE REFUELED"},
	"logs": {"verb": "CLEAR THE TRACK", "start": "CLEAR THE LOGS OFF THE TRACK", "icon": "wood-pile", "done": "LOG JAM CLEARED", "prompt": "CUT THROUGH THE LOGS", "hold": 3.2},
	"rescue": {"verb": "FIND THE SURVIVORS", "start": "FIND THE THREE GROUPS OF SURVIVORS", "icon": "person", "done": "SURVIVORS ABOARD", "prompt": "LEAD THEM TO THE TRAIN", "hold": 1.4},
	"power": {"verb": "START THE GENERATORS", "start": "START THE THREE GENERATORS", "icon": "gear-hammer", "done": "GENERATOR RUNNING", "prompt": "START THE GENERATOR", "hold": 2.6},
	"beacon": {"verb": "LIGHT THE SIGNAL FIRES", "start": "LIGHT THREE SIGNAL FIRES", "icon": "spark-plug", "done": "SIGNAL FIRE BURNING", "prompt": "LIGHT THE SIGNAL FIRE", "hold": 2.0}}
## One point per level gained. Three branches, three ranks each.
const SKILL := [
	{"id": "tough", "branch": "SURVIVOR", "name": "THICK SKIN", "desc": "+20 health per rank.", "icon": "heart-plus"},
	{"id": "swift", "branch": "SURVIVOR", "name": "LIGHT FEET", "desc": "Move 5% faster and tire 15% slower per rank.", "icon": "sprint"},
	{"id": "medic", "branch": "SURVIVOR", "name": "FIELD MEDIC", "desc": "Medkits heal 20% more and wounds close sooner per rank.", "icon": "first-aid-kit"},
	{"id": "deadeye", "branch": "GUNNER", "name": "DEADEYE", "desc": "+6% critical hit chance per rank.", "icon": "crosshair"},
	{"id": "rapid", "branch": "GUNNER", "name": "HAIR TRIGGER", "desc": "+7% rate of fire per rank.", "icon": "bullets"},
	{"id": "bruiser", "branch": "GUNNER", "name": "BRUISER", "desc": "Rifle-butt strikes hit 40% harder per rank.", "icon": "shield"},
	{"id": "fixer", "branch": "ENGINEER", "name": "FIXER", "desc": "Work 15% faster and restore 25% more armor per rank.", "icon": "wrench"},
	{"id": "gunnery", "branch": "ENGINEER", "name": "GUNNERY", "desc": "The train's turret deals 25% more damage per rank.", "icon": "turret"},
	{"id": "scrapper", "branch": "ENGINEER", "name": "SCRAPPER", "desc": "The infected drop 25% more scrap and ammo per rank.", "icon": "gear-hammer"}]
const PROLOGUE := ["The valley fell in a single night.", "Roads jammed. Radios went quiet.\nOnly one engine still ran: the 1907.", "Thirty-one people are waiting at Harrow Bridge.\nYou are the only driver left."]
const EPILOGUE := ["Thirty-one people sailed at sunset.", "Engine 1907 still stands at Saltmere Pier,\nsteam up, lamp lit.", "In case anyone else\nis still out there."]
const CREDITS := [["ZOMBIE EXPRESS", "Last Train Out"], ["MADE WITH", "Godot Engine, Blender, MakeHuman"], ["ZOMBIE ANIMATIONS", "Poly Pizza model xqEzosAVYX, CC BY 4.0"], ["3D MODELS", "Water tower, sandbags and baggage cart from polyfork.dev, CC BY 4.0\nPoly Haven, Quaternius and Kay Lousberg, CC0"], ["ICONS", "Lorc, Delapouite and contributors, game-icons.net, CC BY 3.0"], ["RECORDED SOUND", "The Free Firearm Sound Library, 100 CC0 SFX, 25 CC0 Bang / Firework SFX, Fantozzi's Footsteps\nand the zombie, monster, reload and fire recordings shared on OpenGameArt.org, CC0"], ["MUSIC", "Post Apocalyptic Wastelands by Juhani Junkala, Ambient Horror Track 01, Zombies March,\nLast Fight and The End from Dead Z Pandemic, OpenGameArt.org, CC0"], ["TYPE", "Bebas Neue and Oswald, SIL Open Font License"], ["THANK YOU", "for getting them home"]]
const STORY := [
	{"arrive": [["WREN, RADIO", "Cole, the 1907 is running on fumes. Kestrel Station is your last stop for fuel."], ["COLE", "I see it. Looks dead quiet."]], "step": [["COLE", "Three cans and we roll. Cover me, old girl."], ["WREN, RADIO", "A mechanic called Otis was hiding in the yard. If he's alive, bring him."]],
		"can": ["WREN, RADIO", "That's one. Pouring it will wake the boiler, and everything else."], "wave": ["COLE", "They heard the engine. Here they come!"], "ready": ["WREN, RADIO", "Pressure's up! Get aboard, Cole!"], "leave": [["COLE", "Hold on, Harrow Bridge. I'm coming."]]},
	{"arrive": [["COLE", "Whoa. Brakes! There are trunks across the line."], ["WREN, RADIO", "Blackwater Sawmill. Nobody has answered from there in a week."]], "step": [["COLE", "Three jams. I can cut a way through."], ["WREN, RADIO", "That saw will carry for miles in this fog. Watch the trees."]],
		"can": ["COLE", "First one's clear. Two more."], "wave": ["WREN, RADIO", "Movement in the fog, all around you!"], "ready": ["COLE", "Track's clear and she's hot. Time to go!"], "leave": [["COLE", "Something's wrong with the boiler, Wren. Hear that?"]]},
	{"arrive": [["WREN, RADIO", "Boiler's leaking, Cole. You won't make Harrow Bridge tonight."], ["COLE", "Then back to Kestrel. In the dark."]], "step": [["COLE", "Stay in the light. Move fast."], ["WREN, RADIO", "Listen for the screamer. Put it down first, or it calls them all."]],
		"can": ["COLE", "Got one. Something's moving out there."], "wave": ["COLE", "Eyes everywhere. Hold the train!"], "ready": ["WREN, RADIO", "She's hot again! Go, go!"], "leave": [["WREN, RADIO", "They can see your headlight from the bridge, Cole. They're cheering."]]},
	{"arrive": [["COLE", "Harrow Bridge. I can see tents."], ["WREN, RADIO", "The camp was hit at dawn. They scattered into three groups, some across the river."]], "step": [["WREN, RADIO", "Use the road bridges. It's the only way over the water."], ["COLE", "Thirty-one people. I'm not leaving with thirty."]],
		"can": ["SURVIVOR", "You came! We heard the whistle!"], "wave": ["COLE", "Get to the train! I'll hold them at the bridge!"], "ready": ["WREN, RADIO", "That's everyone, Cole. Thirty-one. Move!"], "leave": [["SURVIVOR", "There's a ship. The Margaret. She waits at the coast, but not for long."]]},
	{"arrive": [["COLE", "The ironworks. Somebody left the furnaces burning."], ["WREN, RADIO", "The yard gate is shut across the main line, and it needs power."]], "step": [["COLE", "Three generators. Stay in your seats, everyone."], ["WREN, RADIO", "Big ones work the furnace floor. Don't let them corner you."]],
		"can": ["COLE", "One's running. Lights are coming back."], "wave": ["WREN, RADIO", "The noise is drawing them out of the halls!"], "ready": ["COLE", "Gate's open! Full steam!"], "leave": [["WREN, RADIO", "Next stop is the end of the line, Cole. The sea."]]},
	{"arrive": [["COLE", "Would you look at that. The sea."], ["WREN, RADIO", "The Margaret is standing off the point. She won't come in until she sees three fires."]], "step": [["COLE", "Then we give her three fires."], ["WREN, RADIO", "The whole valley followed your whistle. Something big is leading them."]],
		"can": ["COLE", "One lit! She's turning!"], "wave": ["WREN, RADIO", "Here they come, down the whole shore!"], "boss": ["COLE", "That thing stoked the furnaces. And it's been following us since."], "ready": ["WREN, RADIO", "She's docked! Get them down the pier, Cole!"], "leave": [["WREN, RADIO", "All thirty-one. You did it, Cole."], ["COLE", "We did. Make it thirty-three, Wren."]]}]
