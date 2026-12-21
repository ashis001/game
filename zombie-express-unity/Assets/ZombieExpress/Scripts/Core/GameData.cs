using System;
using System.Collections.Generic;
using UnityEngine;

namespace ZombieExpress
{
    public enum Res { Fuel, Scrap, Wood, Food, Medicine, Ammo, Parts, Rare }

    public enum ZType { Walker, Runner, Brute, Spitter, Exploder, Screamer }

    /// <summary>Static weapon data. Every weapon has its own feel: rate, spread, pellets, recoil, range.</summary>
    [Serializable]
    public class WeaponDef
    {
        public string id, name, model, icon;
        public float damage, fireRate, reload, spread, range, recoil, switchTime, critChance;
        public int magazine, pellets = 1;
        public bool automatic, infiniteReserve;
        public float noiseRadius = 26f;
        public float modelLength = 0.85f;
    }

    [Serializable]
    public class ZombieDef
    {
        public ZType type;
        public string label, model;
        public float hp, speed, wanderSpeed, damage, attackRange, attackCooldown, height, girth = 1f;
        public float bulk = 1f;                  // extra model width; girth is the collider
        public string[] variants;                // other bodies for the same type, picked at random
        public Color tint = Color.white;
        public int scrapDrop, xp;
        public bool showLabel;
    }

    [Serializable]
    public class UpgradeDef
    {
        public string id, name, desc, icon;
        public int maxLevel;
        public Res costRes;
        public int baseCost;
        public Res costRes2;
        public int baseCost2;
        public int CostFor(int level) => baseCost * (level + 1);
        public int Cost2For(int level) => baseCost2 * (level + 1);
    }

    [Serializable]
    public class RecipeDef
    {
        public string id, name, icon;
        public Res[] inputs;
        public int[] amounts;
        public Res output;
        public int outputAmount;
        public bool medkit, repairKit;
    }

    public static class GameData
    {
        public static readonly WeaponDef[] Weapons =
        {
            new WeaponDef { id = "ar", name = "ASSAULT RIFLE", model = "AssaultRifle", icon = "ak47", damage = 22, fireRate = 9f,
                magazine = 30, reload = 1.8f, spread = 3.2f, range = 38f, recoil = 0.12f, switchTime = 0.35f, critChance = 0.12f,
                automatic = true, modelLength = 0.95f },
            new WeaponDef { id = "shotgun", name = "SHOTGUN", model = "Shotgun", icon = "shotgun", damage = 13, fireRate = 1.3f,
                magazine = 6, reload = 2.3f, spread = 13f, range = 15f, recoil = 0.45f, switchTime = 0.45f, critChance = 0.08f,
                pellets = 8, automatic = false, noiseRadius = 32f, modelLength = 1.0f },
            new WeaponDef { id = "pistol", name = "PISTOL", model = "Pistol", icon = "pistol-gun", damage = 30, fireRate = 4.5f,
                magazine = 12, reload = 1.15f, spread = 1.8f, range = 30f, recoil = 0.1f, switchTime = 0.25f, critChance = 0.2f,
                automatic = false, infiniteReserve = true, noiseRadius = 18f, modelLength = 0.35f },
        };

        public static readonly ZombieDef[] Zombies =
        {
            new ZombieDef { type = ZType.Walker, label = "WALKER", model = "ZombieWorker", variants = new[] { "ZombieOld", "ZombieWoman" }, hp = 70, speed = 1.6f, wanderSpeed = 0.7f,
                damage = 10, attackRange = 1.5f, attackCooldown = 1.3f, height = 1.85f, scrapDrop = 2, xp = 10 },
            new ZombieDef { type = ZType.Runner, label = "RUNNER", model = "ZombieRunner", hp = 45, speed = 5.0f, wanderSpeed = 1.0f,
                damage = 8, attackRange = 1.4f, attackCooldown = 0.9f, height = 1.8f, scrapDrop = 2, xp = 14 },
            new ZombieDef { type = ZType.Brute, label = "BRUTE", model = "ZombieBrute", hp = 480, speed = 1.9f, wanderSpeed = 0.8f,
                damage = 32, attackRange = 2.4f, attackCooldown = 2.4f, height = 2.75f, girth = 1.25f, bulk = 1.15f, scrapDrop = 12, xp = 60, showLabel = true },
            new ZombieDef { type = ZType.Spitter, label = "SPITTER", model = "ZombieSpitter", hp = 80, speed = 2.2f, wanderSpeed = 0.7f,
                damage = 14, attackRange = 11f, attackCooldown = 2.6f, height = 1.9f, girth = 1.2f, scrapDrop = 5, xp = 25, showLabel = true },
            new ZombieDef { type = ZType.Exploder, label = "EXPLODER", model = "ZombieExploder", hp = 55, speed = 2.7f, wanderSpeed = 0.8f,
                damage = 48, attackRange = 1.8f, attackCooldown = 1f, height = 1.95f, girth = 1.4f, scrapDrop = 4, xp = 20, showLabel = true },
            new ZombieDef { type = ZType.Screamer, label = "SCREAMER", model = "ZombieScreamer", hp = 90, speed = 2.4f, wanderSpeed = 0.8f,
                damage = 9, attackRange = 1.5f, attackCooldown = 1.2f, height = 1.9f, girth = 0.9f, scrapDrop = 6, xp = 30, showLabel = true },
        };

        public static ZombieDef Zombie(ZType t)
        {
            foreach (var z in Zombies) if (z.type == t) return z;
            return Zombies[0];
        }

        public static readonly UpgradeDef[] TrainUpgrades =
        {
            new UpgradeDef { id = "armor", name = "ARMOR PLATING", desc = "Bolted plates on every car. -15% train damage per level.",
                icon = "shield", maxLevel = 3, costRes = Res.Scrap, baseCost = 30, costRes2 = Res.Parts, baseCost2 = 1 },
            new UpgradeDef { id = "turret", name = "DEFENSE TURRET", desc = "Auto-turret on the gun car. More damage and fire rate per level.",
                icon = "turret", maxLevel = 3, costRes = Res.Scrap, baseCost = 40, costRes2 = Res.Parts, baseCost2 = 2 },
            new UpgradeDef { id = "engine", name = "ENGINE", desc = "Faster pressure build-up during defense and better fuel efficiency.",
                icon = "steam-locomotive", maxLevel = 3, costRes = Res.Parts, baseCost = 2, costRes2 = Res.Scrap, baseCost2 = 20 },
            new UpgradeDef { id = "storage", name = "STORAGE", desc = "Extra cargo racks. +20% loot from every container per level.",
                icon = "wooden-crate", maxLevel = 3, costRes = Res.Wood, baseCost = 8, costRes2 = Res.Scrap, baseCost2 = 15 },
        };

        public static readonly UpgradeDef[] WeaponUpgrades =
        {
            new UpgradeDef { id = "wdmg", name = "DAMAGE", desc = "+12% damage for every weapon per level.", icon = "bullets",
                maxLevel = 5, costRes = Res.Scrap, baseCost = 20, costRes2 = Res.Parts, baseCost2 = 0 },
            new UpgradeDef { id = "wreload", name = "RELOAD SPEED", desc = "-12% reload time per level.", icon = "anticlockwise-rotation",
                maxLevel = 3, costRes = Res.Parts, baseCost = 1, costRes2 = Res.Scrap, baseCost2 = 10 },
            new UpgradeDef { id = "wmag", name = "EXTENDED MAGS", desc = "+20% magazine capacity per level.", icon = "heavy-bullets",
                maxLevel = 3, costRes = Res.Scrap, baseCost = 25, costRes2 = Res.Parts, baseCost2 = 1 },
            new UpgradeDef { id = "wrecoil", name = "RECOIL CONTROL", desc = "-20% spread and recoil per level.", icon = "crosshair",
                maxLevel = 3, costRes = Res.Scrap, baseCost = 18, costRes2 = Res.Parts, baseCost2 = 0 },
        };

        public static readonly RecipeDef[] Recipes =
        {
            new RecipeDef { id = "ammo", name = "AMMUNITION x30", icon = "bullets", inputs = new[] { Res.Scrap }, amounts = new[] { 6 },
                output = Res.Ammo, outputAmount = 30 },
            new RecipeDef { id = "medkit", name = "MEDICAL KIT", icon = "first-aid-kit", inputs = new[] { Res.Medicine, Res.Wood },
                amounts = new[] { 2, 1 }, medkit = true },
            new RecipeDef { id = "fuel", name = "FUEL CONTAINER", icon = "jerrycan", inputs = new[] { Res.Scrap, Res.Wood },
                amounts = new[] { 10, 4 }, output = Res.Fuel, outputAmount = 1 },
            new RecipeDef { id = "repair", name = "REPAIR KIT", icon = "wrench", inputs = new[] { Res.Scrap, Res.Parts },
                amounts = new[] { 8, 1 }, repairKit = true },
            new RecipeDef { id = "parts", name = "MECHANICAL PARTS", icon = "gear-hammer", inputs = new[] { Res.Scrap, Res.Rare },
                amounts = new[] { 15, 1 }, output = Res.Parts, outputAmount = 2 },
        };

        public static readonly string[] ResIcons = { "jerrycan", "wrench", "wood-pile", "meat", "pill", "bullets", "gear-hammer", "spark-plug" };
        public static readonly string[] ResNames = { "FUEL", "SCRAP", "WOOD", "FOOD", "MEDICINE", "AMMO", "PARTS", "RARE" };
        public static readonly Color[] ResColors =
        {
            new Color(0.95f, 0.35f, 0.25f), new Color(0.8f, 0.8f, 0.78f), new Color(0.75f, 0.55f, 0.32f), new Color(0.9f, 0.6f, 0.45f),
            new Color(0.55f, 0.9f, 0.6f), new Color(1f, 0.8f, 0.3f), new Color(0.7f, 0.75f, 0.85f), new Color(0.6f, 0.85f, 1f)
        };

        public class MissionDef
        {
            public string id, title, subtitle;
            public bool night;
            public float difficulty;
            public bool rescueMechanic;
        }

        public static readonly MissionDef[] Missions =
        {
            new MissionDef { id = "c1m1", title = "CHAPTER 1: THE LAST DEPARTURE", subtitle = "Kestrel Station", night = false, difficulty = 1f,
                rescueMechanic = true },
            new MissionDef { id = "c1m2", title = "CHAPTER 1: NIGHT RUN", subtitle = "Kestrel Station - after dark", night = true,
                difficulty = 1.45f, rescueMechanic = false },
            new MissionDef { id = "c1m3", title = "CHAPTER 1: SCRAP HARVEST", subtitle = "Kestrel Station - the horde returns", night = false,
                difficulty = 1.9f, rescueMechanic = false },
        };
    }

    // ------------------------------------------------------------------------------------- save data

    [Serializable]
    public class GameSettings
    {
        public int quality = 1;           // 0 low, 1 medium, 2 high
        public float sensitivity = 1f;
        public bool aimAssist = true;
        public bool vibration = true;
        public float buttonScale = 1f;
        public float masterVolume = 0.9f;
        public float musicVolume = 0.55f;
        public bool screenShake = true;
        public bool forceTouchControls = false;
    }

    [Serializable]
    public class SaveData
    {
        public const int CurrentVersion = 2;
        public int version = CurrentVersion;
        public int chapter = 1;
        public int nextMission = 0;
        public List<string> completed = new List<string>();
        public int[] res = new int[8];
        public int medkits = 1;
        public int repairKits = 0;
        public int armor, turret = 1, engine, storage;
        public int wDamage, wReload, wMag, wRecoil;
        public List<string> survivors = new List<string>();
        public int level = 1, xp;
        public int totalKills;
        public GameSettings settings = new GameSettings();
        public string savedAtUtc;

        public static SaveData Fresh()
        {
            var d = new SaveData();
            d.res[(int)Res.Ammo] = 120;
            d.res[(int)Res.Scrap] = 20;
            return d;
        }

        public int Upgrade(string id)
        {
            switch (id)
            {
                case "armor": return armor;
                case "turret": return turret;
                case "engine": return engine;
                case "storage": return storage;
                case "wdmg": return wDamage;
                case "wreload": return wReload;
                case "wmag": return wMag;
                case "wrecoil": return wRecoil;
            }
            return 0;
        }

        public void SetUpgrade(string id, int v)
        {
            switch (id)
            {
                case "armor": armor = v; break;
                case "turret": turret = v; break;
                case "engine": engine = v; break;
                case "storage": storage = v; break;
                case "wdmg": wDamage = v; break;
                case "wreload": wReload = v; break;
                case "wmag": wMag = v; break;
                case "wrecoil": wRecoil = v; break;
            }
        }

        public int XpForNext => 100 + (level - 1) * 60;
    }
}
