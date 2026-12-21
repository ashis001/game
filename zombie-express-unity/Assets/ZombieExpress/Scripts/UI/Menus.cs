using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace ZombieExpress
{
    /// <summary>
    /// All full-screen menus: main menu, train depot (missions / train / armory / workshop / crew),
    /// settings, pause, results and defeat. Built in code with UIKit; each screen is rebuilt when shown
    /// so costs and levels are always current.
    /// </summary>
    public class Menus : MonoBehaviour
    {
        RectTransform _root;
        RectTransform _screen;
        string _depotTab = "missions";
        System.Action _settingsBack;

        public static Menus Create(Transform parent)
        {
            var c = UIKit.MakeCanvas("Menus", parent, 20);
            var m = c.gameObject.AddComponent<Menus>();
            m._root = UIKit.Stretch("Root", c.transform);
            return m;
        }

        public void HideAll()
        {
            if (_screen) Destroy(_screen.gameObject);
            _screen = null;
        }

        RectTransform NewScreen(float dim)
        {
            HideAll();
            _screen = UIKit.Stretch("Screen", _root);
            UIKit.Img(_screen, new Color(0.02f, 0.03f, 0.04f, dim), null, false, true);
            return _screen;
        }

        // ------------------------------------------------------------------------------------ main menu
        public void ShowMain()
        {
            var s = NewScreen(0.25f);
            // left gradient panel
            var side = UIKit.Rect("Side", s, new Vector2(0, 0), new Vector2(0, 1), new Vector2(0, 0.5f), Vector2.zero, new Vector2(760, 0));
            UIKit.Img(side, new Color(0.03f, 0.04f, 0.05f, 0.82f));
            UIKit.Label(side, "ZOMBIE", 150, UIKit.Text, TextAnchor.MiddleLeft, true, new Vector2(0, 1), new Vector2(380, -170), new Vector2(640, 150));
            UIKit.Label(side, "EXPRESS", 150, UIKit.Orange, TextAnchor.MiddleLeft, true, new Vector2(0, 1), new Vector2(380, -300), new Vector2(640, 150));
            UIKit.Label(side, "LAST TRAIN OUT", 46, UIKit.Yellow, TextAnchor.MiddleLeft, true, new Vector2(0, 1), new Vector2(380, -395), new Vector2(640, 60));
            var d = SaveSystem.Data;
            var next = GameData.Missions[Mathf.Clamp(d.nextMission, 0, GameData.Missions.Length - 1)];

            float y = -500;
            if (SaveSystem.HasProgress)
            {
                UIKit.Button(side, "CONTINUE", new Vector2(0, 1), new Vector2(330, y), new Vector2(540, 96), UIKit.Orange,
                             () => GameBoot.I.StartMission(d.nextMission), 44, "steam-locomotive");
                UIKit.Label(side, next.title + "  ·  " + next.subtitle, 22, UIKit.Dim, TextAnchor.MiddleLeft, false,
                            new Vector2(0, 1), new Vector2(340, y - 64), new Vector2(560, 30));
                y -= 130;
            }
            UIKit.Button(side, SaveSystem.HasProgress ? "NEW GAME" : "START", new Vector2(0, 1), new Vector2(330, y), new Vector2(540, 96),
                         SaveSystem.HasProgress ? UIKit.Red : UIKit.Orange, () =>
                         {
                             if (SaveSystem.HasProgress) ConfirmNewGame();
                             else { SaveSystem.NewGame(); GameBoot.I.StartMission(0); }
                         }, 44, "person");
            y -= 116;
            UIKit.Button(side, "TRAIN DEPOT", new Vector2(0, 1), new Vector2(330, y), new Vector2(540, 96), UIKit.Yellow, () => ShowDepot("missions"), 44, "wrench");
            y -= 116;
            UIKit.Button(side, "SETTINGS", new Vector2(0, 1), new Vector2(330, y), new Vector2(540, 96), UIKit.Dim, () => ShowSettings(ShowMain), 44, "cog");
            UIKit.Label(s, "Level " + d.level + "   ·   " + d.totalKills + " infected destroyed   ·   " + d.survivors.Count + " crew",
                        24, UIKit.Dim, TextAnchor.MiddleRight, false, new Vector2(1, 0), new Vector2(-420, 40), new Vector2(800, 34));
        }

        void ConfirmNewGame()
        {
            var s = NewScreen(0.7f);
            var p = UIKit.Box("Confirm", s, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(900, 420), UIKit.Panel, Art.PlatePanel());
            UIKit.Label(p.transform, "START A NEW GAME?", 64, UIKit.Red, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 1), new Vector2(0, -80), new Vector2(860, 80));
            UIKit.Label(p.transform, "All progress, resources, upgrades and crew will be lost.", 28, UIKit.Text, TextAnchor.MiddleCenter, false,
                        new Vector2(0.5f, 1), new Vector2(0, -170), new Vector2(800, 40));
            UIKit.Button(p.transform, "CANCEL", new Vector2(0.5f, 0), new Vector2(-200, 90), new Vector2(340, 90), UIKit.Dim, ShowMain);
            UIKit.Button(p.transform, "NEW GAME", new Vector2(0.5f, 0), new Vector2(200, 90), new Vector2(340, 90), UIKit.Red, () =>
            {
                SaveSystem.NewGame();
                GameBoot.I.ReturnToMenu();
                GameBoot.I.StartMission(0);
            });
        }

        // ------------------------------------------------------------------------------------ depot
        public void ShowDepot(string tab)
        {
            _depotTab = tab;
            var s = NewScreen(0.78f);
            UIKit.Label(s, "TRAIN DEPOT", 72, UIKit.Orange, TextAnchor.MiddleLeft, true, new Vector2(0, 1), new Vector2(460, -70), new Vector2(800, 90));
            UIKit.Button(s, "BACK", new Vector2(1, 1), new Vector2(-150, -70), new Vector2(220, 80), UIKit.Dim, ShowMain, 36);
            ResourceStrip(s, new Vector2(0.5f, 1), new Vector2(120, -70));

            string[] tabs = { "missions", "train", "armory", "workshop", "crew" };
            string[] names = { "MISSIONS", "TRAIN", "ARMORY", "WORKSHOP", "CREW" };
            string[] icons = { "steam-locomotive", "shield", "rifle", "gear-hammer", "person" };
            for (int i = 0; i < tabs.Length; i++)
            {
                string t = tabs[i];
                var b = UIKit.Button(s, names[i], new Vector2(0, 1), new Vector2(200, -200 - i * 108), new Vector2(330, 92),
                                     t == tab ? UIKit.Orange : UIKit.Line, () => ShowDepot(t), 36, icons[i]);
                if (t == tab) b.GetComponent<Image>().color = new Color(0.24f, 0.2f, 0.14f, 0.98f);
            }
            var content = UIKit.Rect("Content", s, new Vector2(0, 0), new Vector2(1, 1), new Vector2(0.5f, 0.5f), Vector2.zero, Vector2.zero);
            content.offsetMin = new Vector2(400, 60);
            content.offsetMax = new Vector2(-60, -140);
            switch (tab)
            {
                case "missions": MissionsTab(content); break;
                case "train": UpgradeTab(content, GameData.TrainUpgrades, true); break;
                case "armory": UpgradeTab(content, GameData.WeaponUpgrades, false); break;
                case "workshop": WorkshopTab(content); break;
                case "crew": CrewTab(content); break;
            }
        }

        void ResourceStrip(Transform parent, Vector2 anchor, Vector2 pos)
        {
            var strip = UIKit.Anchored("Resources", parent, anchor, pos, new Vector2(980, 60));
            UIKit.Img(strip, new Color(0, 0, 0, 0.45f), Art.RoundedRect(10));
            for (int i = 0; i < 8; i++)
            {
                float x = -430 + i * 122;
                UIKit.Icon(strip, GameData.ResIcons[i], new Vector2(0.5f, 0.5f), new Vector2(x - 26, 0), 34, GameData.ResColors[i]);
                UIKit.Label(strip, SaveSystem.Get((Res)i).ToString(), 30, UIKit.Text, TextAnchor.MiddleLeft, true,
                            new Vector2(0.5f, 0.5f), new Vector2(x + 34, 0), new Vector2(80, 40));
            }
        }

        RectTransform Card(Transform parent, int index, int cols, Vector2 size, float gap = 24)
        {
            int r = index / cols, c = index % cols;
            var card = UIKit.Anchored("Card", parent, new Vector2(0, 1), Vector2.zero, size);
            card.pivot = new Vector2(0, 1);
            card.anchoredPosition = new Vector2(c * (size.x + gap), -r * (size.y + gap));
            UIKit.Img(card, UIKit.Panel, Art.PlatePanel());
            return card;
        }

        void MissionsTab(RectTransform content)
        {
            var d = SaveSystem.Data;
            for (int i = 0; i < GameData.Missions.Length; i++)
            {
                var m = GameData.Missions[i];
                bool unlocked = i <= d.nextMission;
                bool done = d.completed.Contains(m.id);
                var card = Card(content, i, 1, new Vector2(1380, 210));
                UIKit.Icon(card, m.night ? "pill" : "steam-locomotive", new Vector2(0, 0.5f), new Vector2(90, 0), 110, m.night ? new Color(0.6f, 0.7f, 1f) : UIKit.Orange);
                UIKit.Label(card, m.title, 46, unlocked ? UIKit.Text : UIKit.Dim, TextAnchor.MiddleLeft, true, new Vector2(0, 1), new Vector2(600, -55), new Vector2(820, 60));
                UIKit.Label(card, m.subtitle + "   ·   Threat x" + m.difficulty.ToString("0.0") + (m.rescueMechanic ? "   ·   Survivor to rescue" : ""),
                            26, UIKit.Dim, TextAnchor.MiddleLeft, false, new Vector2(0, 1), new Vector2(600, -110), new Vector2(820, 36));
                if (done) UIKit.Label(card, "COMPLETED", 30, UIKit.Green, TextAnchor.MiddleLeft, true, new Vector2(0, 0), new Vector2(600, 40), new Vector2(820, 40));
                int idx = i;
                var b = UIKit.Button(card, unlocked ? (done ? "REPLAY" : "DEPART") : "LOCKED", new Vector2(1, 0.5f), new Vector2(-170, 0), new Vector2(280, 96),
                                     unlocked ? UIKit.Orange : UIKit.Line, () => GameBoot.I.StartMission(idx), 40);
                b.interactable = unlocked;
            }
        }

        void UpgradeTab(RectTransform content, UpgradeDef[] list, bool train) => UpgradeTabImpl(content, list, train);

        void UpgradeTabImpl(RectTransform content, UpgradeDef[] list, bool train)
        {
            var d = SaveSystem.Data;
            for (int i = 0; i < list.Length; i++)
            {
                var u = list[i];
                int lvl = d.Upgrade(u.id);
                bool maxed = lvl >= u.maxLevel;
                var card = Card(content, i, 2, new Vector2(680, 300));
                UIKit.Icon(card, u.icon, new Vector2(0, 1), new Vector2(80, -80), 96, train ? UIKit.Orange : UIKit.Yellow);
                UIKit.Label(card, u.name, 44, UIKit.Text, TextAnchor.MiddleLeft, true, new Vector2(0, 1), new Vector2(390, -54), new Vector2(480, 56));
                // level pips
                for (int p = 0; p < u.maxLevel; p++)
                    UIKit.Img(UIKit.Anchored("pip", card, new Vector2(0, 1), new Vector2(170 + p * 46, -102), new Vector2(38, 14)),
                              p < lvl ? UIKit.Orange : new Color(1, 1, 1, 0.15f), Art.RoundedRect(3));
                UIKit.Label(card, u.desc, 24, UIKit.Dim, TextAnchor.UpperLeft, false, new Vector2(0, 1), new Vector2(340, -168), new Vector2(620, 70));
                string cost = maxed ? "MAX LEVEL" :
                    u.CostFor(lvl) + " " + GameData.ResNames[(int)u.costRes] + (u.baseCost2 > 0 ? "  +  " + u.Cost2For(lvl) + " " + GameData.ResNames[(int)u.costRes2] : "");
                bool afford = !maxed && SaveSystem.Has(u.costRes, u.CostFor(lvl)) && (u.baseCost2 == 0 || SaveSystem.Has(u.costRes2, u.Cost2For(lvl)));
                UIKit.Label(card, cost, 26, afford ? UIKit.Yellow : (maxed ? UIKit.Green : UIKit.Red), TextAnchor.MiddleLeft, true,
                            new Vector2(0, 0), new Vector2(260, 48), new Vector2(480, 40));
                var b = UIKit.Button(card, maxed ? "MAXED" : "UPGRADE", new Vector2(1, 0), new Vector2(-130, 50), new Vector2(220, 74),
                                     afford ? UIKit.Orange : UIKit.Line, () =>
                                     {
                                         int l = SaveSystem.Data.Upgrade(u.id);
                                         if (SaveSystem.Spend(u.costRes, u.CostFor(l)))
                                         {
                                             if (u.baseCost2 > 0) SaveSystem.Spend(u.costRes2, u.Cost2For(l));
                                             SaveSystem.Data.SetUpgrade(u.id, l + 1);
                                             SaveSystem.Save();
                                             AudioKit.Play2D("repair", 0.8f);
                                             if (Train.I) Train.I.ApplyUpgradeVisuals();
                                             if (GameBoot.I.Player) GameBoot.I.Player.SetupStats();
                                         }
                                         ShowDepot(_depotTab);
                                     }, 32);
                b.interactable = afford;
            }
        }

        void WorkshopTab(RectTransform content)
        {
            UIKit.Label(content, "Craft supplies from scavenged materials. Medical kits: " + SaveSystem.Data.medkits +
                        "   ·   Repair kits: " + SaveSystem.Data.repairKits, 26, UIKit.Dim, TextAnchor.MiddleLeft, false,
                        new Vector2(0, 1), new Vector2(690, 20), new Vector2(1380, 36));
            for (int i = 0; i < GameData.Recipes.Length; i++)
            {
                var r = GameData.Recipes[i];
                var card = Card(content, i, 3, new Vector2(440, 330));
                card.anchoredPosition -= new Vector2(0, 30);
                UIKit.Icon(card, r.icon, new Vector2(0.5f, 1), new Vector2(0, -80), 100, UIKit.Yellow);
                UIKit.Label(card, r.name, 36, UIKit.Text, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 1), new Vector2(0, -160), new Vector2(420, 46));
                string cost = "";
                bool afford = true;
                for (int k = 0; k < r.inputs.Length; k++)
                {
                    cost += (k > 0 ? "  +  " : "") + r.amounts[k] + " " + GameData.ResNames[(int)r.inputs[k]];
                    if (!SaveSystem.Has(r.inputs[k], r.amounts[k])) afford = false;
                }
                UIKit.Label(card, cost, 24, afford ? UIKit.Yellow : UIKit.Red, TextAnchor.MiddleCenter, false, new Vector2(0.5f, 1), new Vector2(0, -206), new Vector2(420, 34));
                var b = UIKit.Button(card, "CRAFT", new Vector2(0.5f, 0), new Vector2(0, 56), new Vector2(240, 74), afford ? UIKit.Orange : UIKit.Line, () =>
                {
                    for (int k = 0; k < r.inputs.Length; k++) if (!SaveSystem.Has(r.inputs[k], r.amounts[k])) return;
                    for (int k = 0; k < r.inputs.Length; k++) SaveSystem.Spend(r.inputs[k], r.amounts[k]);
                    if (r.medkit) SaveSystem.Data.medkits++;
                    else if (r.repairKit) SaveSystem.Data.repairKits++;
                    else SaveSystem.Add(r.output, r.outputAmount);
                    SaveSystem.Save();
                    AudioKit.Play2D("repair", 0.7f);
                    ShowDepot("workshop");
                }, 32);
                b.interactable = afford;
            }
        }

        static readonly (string id, string name, string role, string bonus, string icon)[] Crew =
        {
            ("mechanic", "ROSA VANCE", "MECHANIC", "Repairs take 45% less time. Keeps the workshop car running.", "wrench"),
            ("scavenger", "ELI MORROW", "SCAVENGER", "Searches containers 40% faster.", "backpack"),
            ("medic", "DR. AMARA OKON", "MEDIC", "Medical kits heal more.", "first-aid-kit"),
            ("gunner", "SGT. HOLT", "GUNNER", "Mans the turret car between stations.", "machine-gun"),
        };

        void CrewTab(RectTransform content)
        {
            var d = SaveSystem.Data;
            for (int i = 0; i < Crew.Length; i++)
            {
                var c = Crew[i];
                bool have = d.survivors.Contains(c.id);
                var card = Card(content, i, 2, new Vector2(680, 240));
                UIKit.Icon(card, have ? c.icon : "person", new Vector2(0, 0.5f), new Vector2(90, 0), 110, have ? UIKit.Green : new Color(1, 1, 1, 0.2f));
                UIKit.Label(card, have ? c.name : "UNKNOWN SURVIVOR", 42, have ? UIKit.Text : UIKit.Dim, TextAnchor.MiddleLeft, true,
                            new Vector2(0, 1), new Vector2(420, -56), new Vector2(480, 54));
                UIKit.Label(card, have ? c.role : "Not yet found", 28, have ? UIKit.Orange : UIKit.Dim, TextAnchor.MiddleLeft, true,
                            new Vector2(0, 1), new Vector2(420, -100), new Vector2(480, 36));
                UIKit.Label(card, have ? c.bonus : "Rescue survivors at stations to grow your crew.", 24, UIKit.Dim, TextAnchor.UpperLeft, false,
                            new Vector2(0, 1), new Vector2(420, -150), new Vector2(480, 70));
            }
        }

        // ------------------------------------------------------------------------------------ settings
        public void ShowSettings(System.Action back)
        {
            _settingsBack = back;
            var s = NewScreen(0.8f);
            var set = SaveSystem.Data.settings;
            UIKit.Label(s, "SETTINGS", 72, UIKit.Orange, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 1), new Vector2(0, -90), new Vector2(800, 90));
            var p = UIKit.Box("Panel", s, new Vector2(0.5f, 0.5f), new Vector2(0, -30), new Vector2(1100, 720), UIKit.Panel, Art.PlatePanel());
            int row = 0;
            void Cycle(string label, string value, UnityEngine.Events.UnityAction onClick)
            {
                float y = -70 - row * 88;
                UIKit.Label(p.transform, label, 34, UIKit.Text, TextAnchor.MiddleLeft, true, new Vector2(0, 1), new Vector2(300, y), new Vector2(480, 50));
                UIKit.Button(p.transform, value, new Vector2(1, 1), new Vector2(-230, y), new Vector2(360, 72), UIKit.Orange, onClick, 32);
                row++;
            }
            string[] q = { "LOW", "MEDIUM", "HIGH" };
            Cycle("GRAPHICS QUALITY", q[Mathf.Clamp(set.quality, 0, 2)], () => { set.quality = (set.quality + 1) % 3; GameBoot.I.ApplyQuality(); Save(); });
            Cycle("MASTER VOLUME", Mathf.RoundToInt(set.masterVolume * 100) + "%", () => { set.masterVolume = Step(set.masterVolume); AudioKit.ApplyVolume(); Save(); });
            Cycle("MUSIC VOLUME", Mathf.RoundToInt(set.musicVolume * 100) + "%", () => { set.musicVolume = Step(set.musicVolume); AudioKit.ApplyVolume(); Save(); });
            Cycle("STICK SENSITIVITY", set.sensitivity.ToString("0.0") + "x", () => { set.sensitivity = set.sensitivity >= 1.6f ? 0.6f : set.sensitivity + 0.2f; Save(); });
            Cycle("AIM ASSIST", set.aimAssist ? "ON" : "OFF", () => { set.aimAssist = !set.aimAssist; Save(); });
            Cycle("VIBRATION", set.vibration ? "ON" : "OFF", () => { set.vibration = !set.vibration; Save(); });
            Cycle("SCREEN SHAKE", set.screenShake ? "ON" : "OFF", () => { set.screenShake = !set.screenShake; Save(); });
            Cycle("TOUCH CONTROLS", set.forceTouchControls ? "ALWAYS" : "AUTO", () => { set.forceTouchControls = !set.forceTouchControls; Save(); });
            UIKit.Button(s, "BACK", new Vector2(0.5f, 0), new Vector2(0, 80), new Vector2(320, 88), UIKit.Dim, () => _settingsBack?.Invoke(), 38);
        }

        static float Step(float v) => v >= 0.99f ? 0f : Mathf.Min(1f, Mathf.Round((v + 0.1f) * 10f) / 10f);
        void Save() { SaveSystem.Save(); ShowSettings(_settingsBack); }

        // ------------------------------------------------------------------------------------ in-game
        public void ShowPause()
        {
            var s = NewScreen(0.7f);
            UIKit.Label(s, "PAUSED", 96, UIKit.Orange, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 1), new Vector2(0, -170), new Vector2(800, 120));
            var m = MissionDirector.I;
            if (m != null)
                UIKit.Label(s, m.ChapterTitle + "\n" + m.ObjectiveText, 30, UIKit.Text, TextAnchor.MiddleCenter, false,
                            new Vector2(0.5f, 1), new Vector2(0, -280), new Vector2(1200, 90));
            UIKit.Button(s, "RESUME", new Vector2(0.5f, 0.5f), new Vector2(0, -20), new Vector2(480, 96), UIKit.Orange, () => GameBoot.I.Pause(false), 44);
            UIKit.Button(s, "SETTINGS", new Vector2(0.5f, 0.5f), new Vector2(0, -136), new Vector2(480, 96), UIKit.Dim, () => ShowSettings(ShowPause), 44);
            UIKit.Button(s, "ABANDON MISSION", new Vector2(0.5f, 0.5f), new Vector2(0, -252), new Vector2(480, 96), UIKit.Red, () =>
            {
                Time.timeScale = 1f;
                GameBoot.I.ReturnToMenu();
            }, 40);
            UIKit.Label(s, "Resources found so far are kept.", 24, UIKit.Dim, TextAnchor.MiddleCenter, false,
                        new Vector2(0.5f, 0.5f), new Vector2(0, -330), new Vector2(800, 34));
        }

        public void ShowResults(bool success, int bonus, bool levelled)
        {
            var s = NewScreen(0.72f);
            var m = MissionDirector.I;
            UIKit.Label(s, "STATION CLEARED", 104, UIKit.Green, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 1), new Vector2(0, -130), new Vector2(1400, 130));
            if (m != null)
                UIKit.Label(s, m.ChapterTitle, 38, UIKit.Yellow, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 1), new Vector2(0, -220), new Vector2(1200, 50));
            var p = UIKit.Box("Panel", s, new Vector2(0.5f, 0.5f), new Vector2(0, -40), new Vector2(1100, 500), UIKit.Panel, Art.PlatePanel());
            var lines = new List<(string, string, Color)>();
            float time = m != null ? Time.time - m.StartTime : 0;
            lines.Add(("INFECTED DESTROYED", MissionDirector.Kills.ToString(), UIKit.Red));
            lines.Add(("TIME", Mathf.FloorToInt(time / 60) + ":" + Mathf.FloorToInt(time % 60).ToString("00"), UIKit.Text));
            if (Train.I) lines.Add(("TRAIN INTEGRITY", Mathf.RoundToInt(Train.I.TotalHp / Train.I.TotalMaxHp * 100) + "%  (+" + bonus + " SCRAP)", UIKit.Green));
            string loot = "";
            for (int i = 1; i < 8; i++) if (MissionDirector.Gained[i] > 0) loot += (loot.Length > 0 ? "   " : "") + "+" + MissionDirector.Gained[i] + " " + GameData.ResNames[i];
            lines.Add(("SUPPLIES", loot.Length > 0 ? loot : "-", UIKit.Yellow));
            if (m != null && m.MechanicRescued) lines.Add(("SURVIVOR RESCUED", "ROSA VANCE · MECHANIC", UIKit.Green));
            if (levelled) lines.Add(("LEVEL UP", "LV. " + SaveSystem.Data.level, UIKit.Orange));
            for (int i = 0; i < lines.Count; i++)
            {
                float y = -70 - i * 66;
                UIKit.Label(p.transform, lines[i].Item1, 32, UIKit.Dim, TextAnchor.MiddleLeft, true, new Vector2(0, 1), new Vector2(290, y), new Vector2(480, 50));
                UIKit.Label(p.transform, lines[i].Item2, 32, lines[i].Item3, TextAnchor.MiddleRight, true, new Vector2(1, 1), new Vector2(-330, y), new Vector2(580, 50));
            }
            UIKit.Button(s, "TRAIN DEPOT", new Vector2(0.5f, 0), new Vector2(-270, 100), new Vector2(480, 96), UIKit.Yellow, () =>
            {
                GameBoot.I.ReturnToMenu();
                ShowDepot("train");
            }, 42, "wrench");
            UIKit.Button(s, "NEXT STATION", new Vector2(0.5f, 0), new Vector2(270, 100), new Vector2(480, 96), UIKit.Orange,
                         () => { GameBoot.I.ReturnToMenu(); GameBoot.I.StartMission(SaveSystem.Data.nextMission); }, 42, "steam-locomotive");
        }

        public void ShowDefeat(string reason)
        {
            var s = NewScreen(0.75f);
            UIKit.Label(s, "MISSION FAILED", 110, UIKit.Red, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 0.5f), new Vector2(0, 200), new Vector2(1400, 130));
            UIKit.Label(s, reason, 44, UIKit.Text, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 0.5f), new Vector2(0, 100), new Vector2(1400, 60));
            UIKit.Label(s, "Supplies you found were kept. Upgrade the train and try again.", 28, UIKit.Dim, TextAnchor.MiddleCenter, false,
                        new Vector2(0.5f, 0.5f), new Vector2(0, 40), new Vector2(1200, 40));
            UIKit.Button(s, "RETRY", new Vector2(0.5f, 0.5f), new Vector2(-270, -100), new Vector2(480, 96), UIKit.Orange, () => GameBoot.I.RetryMission(), 44);
            UIKit.Button(s, "TRAIN DEPOT", new Vector2(0.5f, 0.5f), new Vector2(270, -100), new Vector2(480, 96), UIKit.Yellow, () =>
            {
                GameBoot.I.ReturnToMenu();
                ShowDepot("train");
            }, 44, "wrench");
        }
    }
}
