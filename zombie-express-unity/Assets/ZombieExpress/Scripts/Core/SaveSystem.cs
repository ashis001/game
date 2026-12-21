using System;
using System.IO;
using UnityEngine;

namespace ZombieExpress
{
    /// <summary>
    /// Local JSON save with versioning, validation, atomic writes (temp file then swap)
    /// and a .bak copy of the last good save that is used when the main file is corrupt.
    /// </summary>
    public static class SaveSystem
    {
        static SaveData _data;
        public static SaveData Data
        {
            get
            {
                if (_data == null) Load();
                return _data;
            }
        }

        public static string FilePath => Path.Combine(Application.persistentDataPath, "ze_save.json");
        public static bool HasProgress => File.Exists(FilePath) && Data.nextMission + Data.completed.Count > 0;

        public static event Action<Res, int, int> ResourceChanged;   // type, new amount, delta

        public static void Load()
        {
            _data = TryRead(FilePath) ?? TryRead(FilePath + ".bak");
            if (_data == null) _data = SaveData.Fresh();
            Validate(_data);
        }

        static SaveData TryRead(string path)
        {
            try
            {
                if (!File.Exists(path)) return null;
                string json = File.ReadAllText(path);
                if (string.IsNullOrWhiteSpace(json)) return null;
                var d = JsonUtility.FromJson<SaveData>(json);
                return d;
            }
            catch (Exception e)
            {
                Debug.LogWarning("[Save] Could not read " + path + ": " + e.Message);
                return null;
            }
        }

        static void Validate(SaveData d)
        {
            if (d.res == null || d.res.Length != 8)
            {
                var r = new int[8];
                if (d.res != null) Array.Copy(d.res, r, Mathf.Min(8, d.res.Length));
                d.res = r;
            }
            for (int i = 0; i < d.res.Length; i++) d.res[i] = Mathf.Clamp(d.res[i], 0, 99999);
            if (d.completed == null) d.completed = new System.Collections.Generic.List<string>();
            if (d.survivors == null) d.survivors = new System.Collections.Generic.List<string>();
            if (d.settings == null) d.settings = new GameSettings();
            d.nextMission = Mathf.Clamp(d.nextMission, 0, GameData.Missions.Length - 1);
            d.armor = Mathf.Clamp(d.armor, 0, 3); d.turret = Mathf.Clamp(d.turret, 0, 3);
            d.engine = Mathf.Clamp(d.engine, 0, 3); d.storage = Mathf.Clamp(d.storage, 0, 3);
            d.wDamage = Mathf.Clamp(d.wDamage, 0, 5); d.wReload = Mathf.Clamp(d.wReload, 0, 3);
            d.wMag = Mathf.Clamp(d.wMag, 0, 3); d.wRecoil = Mathf.Clamp(d.wRecoil, 0, 3);
            d.level = Mathf.Max(1, d.level);
            d.settings.quality = Mathf.Clamp(d.settings.quality, 0, 2);
            d.settings.buttonScale = Mathf.Clamp(d.settings.buttonScale, 0.7f, 1.4f);
            d.settings.sensitivity = Mathf.Clamp(d.settings.sensitivity, 0.3f, 2.5f);
            if (d.version < SaveData.CurrentVersion)
            {
                // v1 -> v2: weapon recoil upgrade added, turret starts at level 1
                if (d.turret == 0) d.turret = 1;
                d.version = SaveData.CurrentVersion;
            }
        }

        public static void Save()
        {
            if (_data == null) return;
            try
            {
                _data.savedAtUtc = DateTime.UtcNow.ToString("o");
                string json = JsonUtility.ToJson(_data, true);
                string tmp = FilePath + ".tmp";
                File.WriteAllText(tmp, json);
                if (File.Exists(FilePath)) File.Copy(FilePath, FilePath + ".bak", true);
                if (File.Exists(FilePath)) File.Delete(FilePath);
                File.Move(tmp, FilePath);
            }
            catch (Exception e)
            {
                Debug.LogError("[Save] Write failed: " + e.Message);
            }
        }

        public static void NewGame()
        {
            var settings = _data != null ? _data.settings : new GameSettings();
            _data = SaveData.Fresh();
            _data.settings = settings;
            Save();
        }

        // ------------------------------------------------------------------ inventory helpers
        public static int Get(Res r) => Data.res[(int)r];

        public static void Add(Res r, int amount)
        {
            if (amount == 0) return;
            Data.res[(int)r] = Mathf.Max(0, Data.res[(int)r] + amount);
            ResourceChanged?.Invoke(r, Data.res[(int)r], amount);
        }

        public static bool Has(Res r, int amount) => Get(r) >= amount;

        public static bool Spend(Res r, int amount)
        {
            if (!Has(r, amount)) return false;
            Add(r, -amount);
            return true;
        }

        public static bool AddXp(int xp)
        {
            Data.xp += xp;
            bool leveled = false;
            while (Data.xp >= Data.XpForNext)
            {
                Data.xp -= Data.XpForNext;
                Data.level++;
                leveled = true;
            }
            return leveled;
        }
    }
}
