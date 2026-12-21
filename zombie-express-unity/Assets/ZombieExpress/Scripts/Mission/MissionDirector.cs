using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.AI;

namespace ZombieExpress
{
    public enum MissionPhase { Arrival, Scavenge, Defend, Board, Departing, Done, Failed }

    /// <summary>
    /// Station mission loop:
    ///   arrive → scavenge fuel (bring each can to the engine) → each refuel wakes a horde wave
    ///   → defend the train while engine pressure builds → (rescue the mechanic) → board → depart.
    /// Also owns repair points, supply crates, results bookkeeping and the fail state.
    /// </summary>
    public class MissionDirector : MonoBehaviour
    {
        public static MissionDirector I;
        public static int Kills;
        public static readonly int[] Gained = new int[8];

        public GameData.MissionDef Def;
        public MissionPhase Phase { get; private set; }
        public int Carried;              // fuel cans in the backpack, not yet poured
        public bool MechanicRescued;
        public float StartTime;
        public int WavesCleared;

        public string ChapterTitle => Def != null ? Def.title : "";
        public string ObjectiveText { get; private set; } = "";
        public string WaveText { get; private set; } = "";
        public bool ShowTrainBars => Phase == MissionPhase.Defend || Phase == MissionPhase.Board ||
                                     (Phase == MissionPhase.Scavenge && Train.I != null && Train.I.Fuel > 0);
        public Vector3? Waypoint { get; private set; }
        public string WaypointIcon { get; private set; } = "jerrycan";

        StationBuilder _station;
        Transform _root;
        readonly List<FuelCan> _cans = new List<FuelCan>();
        GameObject _mechanic;
        Transform _refuelPoint, _boardPoint;
        NavMeshAgent _mechAgent;
        CharacterAnim _mechAnim;
        bool _mechFollowing;
        int _wavesStarted;
        static float StopDistance => StationBuilder.StopDistance;   // loco front stops beside the platform

        public static MissionDirector Create(Transform parent, StationBuilder station, GameData.MissionDef def)
        {
            var go = new GameObject("MissionDirector");
            go.transform.SetParent(parent, false);
            I = go.AddComponent<MissionDirector>();
            I._root = parent;
            I._station = station;
            I.Def = def;
            Kills = 0;
            for (int i = 0; i < Gained.Length; i++) Gained[i] = 0;
            return I;
        }

        public static void Gain(Res r, int amount)
        {
            SaveSystem.Add(r, amount);
            if (amount > 0) Gained[(int)r] += amount;
        }

        // ---------------------------------------------------------------------------------------- setup
        public void Begin()
        {
            StartTime = Time.time;
            var zd = ZombieDirector.I;
            zd.Difficulty = Def.difficulty;
            zd.AmbientSpawning = false;
            foreach (var p in _station.EdgeSpawns) zd.AddEdgeSpawn(p);

            PlaceFuel();
            PlaceCrates();
            PlaceRepairPoints();
            PlaceRefuelAndBoard();
            if (Def.rescueMechanic && !SaveSystem.Data.survivors.Contains("mechanic")) PlaceMechanic();
            PlaceStartingHorde();
            StartCoroutine(Arrival());
        }

        void PlaceFuel()
        {
            foreach (var p in _station.FuelSpots)
            {
                var go = new GameObject("FuelCan");
                go.transform.SetParent(_root, false);
                go.transform.position = p;
                // CC0 Poly Haven jerrycan, repainted hazard red so it reads as the objective from the top-down camera
                var model = Art.Spawn("PH_metal_jerrycan", go.transform, Vector3.zero, 0, 0.62f, Art.FitAxis.Height, false, false);
                model.name = "model";
                Art.Tint(model, new Color(1f, 0.35f, 0.25f));
                _cans.Add(go.AddComponent<FuelCan>());
                // a few infected guard each can
                ZombieDirector.I.SpawnGroup(p + new Vector3(Random.Range(-5f, 5f), 0, Random.Range(-5f, 5f)),
                                            Mathf.RoundToInt(2 * Def.difficulty), Def.night ? ZType.Runner : ZType.Walker);
            }
        }

        void PlaceCrates()
        {
            var spots = new (Vector3 pos, string model, Res[] loot, Vector2Int[] ranges, bool med)[]
            {
                (new Vector3(11.5f, 0, -8.5f), "PH_old_military_crate", new[] { Res.Ammo, Res.Scrap }, new[] { new Vector2Int(25, 40), new Vector2Int(3, 6) }, false),
                (new Vector3(23.5f, 0, 13f), "PH_wooden_crate_01", new[] { Res.Wood, Res.Food }, new[] { new Vector2Int(4, 8), new Vector2Int(2, 4) }, false),
                (new Vector3(-11.5f, 0, -12f), "PH_metal_tool_chest", new[] { Res.Parts, Res.Scrap }, new[] { new Vector2Int(1, 2), new Vector2Int(6, 12) }, false),
                (new Vector3(6.2f, 0.9f, 23.5f), "PH_wooden_crate_01", new[] { Res.Medicine, Res.Food }, new[] { new Vector2Int(1, 2), new Vector2Int(1, 3) }, true),
                (new Vector3(-20f, 0, 31f), "PH_old_military_crate", new[] { Res.Ammo, Res.Scrap }, new[] { new Vector2Int(20, 35), new Vector2Int(4, 8) }, false),
                (new Vector3(27f, 0, -34f), "PH_wooden_crate_01", new[] { Res.Scrap, Res.Wood }, new[] { new Vector2Int(8, 14), new Vector2Int(3, 6) }, false),
                (new Vector3(16f, 0, 31.5f), "PH_metal_tool_chest", new[] { Res.Scrap, Res.Rare }, new[] { new Vector2Int(5, 9), new Vector2Int(0, 1) }, true),
                (new Vector3(-12.5f, 0, 26f), "PH_old_military_crate", new[] { Res.Ammo, Res.Food }, new[] { new Vector2Int(15, 30), new Vector2Int(2, 3) }, false),
            };
            var layoutSpots = _station.CrateSpots;
            for (int i = 0; i < spots.Length; i++)
                if (i < layoutSpots.Count) spots[i].pos = layoutSpots[i];
            foreach (var s in spots)
            {
                var go = new GameObject("Crate");
                go.transform.SetParent(_root, false);
                go.transform.position = s.pos;
                var m = Art.Spawn(s.model, go.transform, Vector3.zero, Random.Range(-25f, 25f), s.model == "PH_wooden_crate_01" ? 0.85f : 1.2f);
                m.name = "model";
                var c = go.AddComponent<SupplyCrate>();
                c.LootTypes = s.loot;
                c.LootRanges = s.ranges;
                c.GivesMedkit = s.med;
                c.Prompt = "SEARCH";
                c.Icon = "wooden-crate";
                c.Radius = 2.2f;
                c.PointOffset = Vector3.up * 0.5f;
            }
        }

        void PlaceRepairPoints()
        {
            var train = Train.I;
            for (int i = 0; i < train.Cars.Count; i++)
            {
                var car = train.Cars[i];
                var go = new GameObject("Repair_" + car.Kind);
                go.transform.SetParent(car.transform, false);
                go.transform.localPosition = new Vector3(-2.4f, 0.9f, 0);   // apron side, facing the camera
                var ap = go.AddComponent<ActionPoint>();
                ap.Prompt = "REPAIR " + car.Kind;
                ap.Icon = "wrench";
                ap.HoldTime = 1.6f;
                ap.Radius = 2.6f;
                var c = car;
                ap.Condition = p => c.Hp < c.MaxHp - 1f && c.Alive && (SaveSystem.Data.repairKits > 0 || SaveSystem.Has(Res.Scrap, 6));
                ap.SpeedFn = p => SaveSystem.Data.survivors.Contains("mechanic") ? 0.55f : 1f;
                ap.OnUse = p =>
                {
                    bool kit = SaveSystem.Data.repairKits > 0;
                    if (kit) SaveSystem.Data.repairKits--; else SaveSystem.Spend(Res.Scrap, 6);
                    c.Repair(kit ? c.MaxHp : 90f);
                    AudioKit.Play("repair", c.transform.position, 0.9f);
                    HUD.Toast(kit ? "REPAIR KIT USED" : "-6 SCRAP  +90 ARMOR", UIKit.Green, "wrench");
                };
            }
        }

        void PlaceRefuelAndBoard()
        {
            var loco = Train.I.Cars[0];
            var refuel = new GameObject("Refuel");
            refuel.transform.SetParent(loco.transform, false);
            refuel.transform.localPosition = new Vector3(-2.4f, 0.9f, 0.5f);
            _refuelPoint = refuel.transform;
            var ap = refuel.AddComponent<ActionPoint>();
            ap.Prompt = "REFUEL ENGINE";
            ap.Icon = "jerrycan";
            ap.HoldTime = 1.8f;
            ap.Radius = 3f;
            ap.Condition = p => (Carried > 0 || SaveSystem.Has(Res.Fuel, 1)) && Train.I.Fuel < Train.FuelNeeded &&
                                 Phase != MissionPhase.Departing && Phase != MissionPhase.Arrival;
            ap.OnUse = p =>
            {
                // crafted fuel containers from the workshop can stand in for scavenged cans
                if (Carried == 0 && SaveSystem.Spend(Res.Fuel, 1)) { Carried = 1; HUD.Toast("USED STORED FUEL", UIKit.Orange, "jerrycan"); }
                PourFuel();
            };

            var board = new GameObject("Board");
            board.transform.SetParent(loco.transform, false);
            board.transform.localPosition = new Vector3(-2.4f, 0.9f, -4.6f);   // cab door
            _boardPoint = board.transform;
            var bp = board.AddComponent<ActionPoint>();
            bp.Prompt = "BOARD & DEPART";
            bp.Icon = "steam-locomotive";
            bp.HoldTime = 1.2f;
            bp.Radius = 3f;
            bp.Condition = p => Phase == MissionPhase.Board;
            bp.OnUse = p => StartCoroutine(Depart());
        }

        void PlaceMechanic()
        {
            _mechanic = new GameObject("Mechanic");
            _mechanic.transform.SetParent(_root, false);
            _mechanic.transform.position = _station.MechanicSpot;
            var model = Art.Spawn("Survivor", _mechanic.transform, Vector3.zero, 260f, 1.75f, Art.FitAxis.Height, false, false);
            Art.Tint(model, new Color(0.95f, 0.7f, 0.4f));
            _mechAnim = new CharacterAnim(model);
            _mechAnim.Loop(1f, 0f, "Idle_Neutral", "Idle");
            var ap = _mechanic.AddComponent<ActionPoint>();
            ap.Prompt = "RESCUE MECHANIC";
            ap.Icon = "person";
            ap.HoldTime = 2.2f;
            ap.Radius = 2.6f;
            ap.PointOffset = Vector3.up;
            ap.Condition = p => !MechanicRescued;
            ap.OnUse = p => RescueMechanic();
            // barricaded in the depot, with infected scratching at the door
            ZombieDirector.I.SpawnGroup(_station.MechanicSpot + new Vector3(-4, 0, 3), Mathf.RoundToInt(3 * Def.difficulty), ZType.Brute);
        }

        void PlaceStartingHorde()
        {
            var zd = ZombieDirector.I;
            zd.SpawnGroup(new Vector3(-17, 0, 6), 3);
            zd.SpawnGroup(new Vector3(20, 0, -20), 3, ZType.Spitter);
            zd.SpawnGroup(new Vector3(-4, 0, -36), 2, ZType.Exploder);
            if (Def.night) zd.SpawnGroup(new Vector3(12, 0, 34), 3, ZType.Screamer);
        }

        // ---------------------------------------------------------------------------------------- flow
        IEnumerator Arrival()
        {
            Phase = MissionPhase.Arrival;
            var train = Train.I;
            var player = GameBoot.I.Player;
            var cam = CameraRig.I;
            player.SetHidden(true);
            cam.Cinematic = true;
            cam.Target = train.Cars[0].transform;
            train.EngineRunning = true;
            train.Speed = 12f;
            ObjectiveText = "ARRIVING AT " + (Def.night ? "KESTREL YARD" : "KESTREL STATION");
            HUD.Banner(Def.title, UIKit.Yellow, 3.2f);
            AudioKit.Play2D("horn", 0.8f);
            while (true)
            {
                float rem = StopDistance - train.Distance;
                if (rem <= 0.05f) break;
                train.TargetSpeed = Mathf.Min(12f, Mathf.Sqrt(2f * 2.6f * rem));
                train.Speed = Mathf.Min(train.Speed, train.TargetSpeed + 0.5f);
                yield return null;
            }
            train.Speed = train.TargetSpeed = 0;
            train.Distance = StopDistance;
            AudioKit.Play2D("brake", 0.6f);
            train.EngineRunning = false;
            yield return new WaitForSeconds(0.5f);

            player.Teleport(train.SidePoint(0, -2f, 3.6f) + Vector3.up * 1.0f, 90f);
            player.SetHidden(false);
            cam.Target = player.transform;
            cam.Cinematic = false;
            ZombieDirector.I.AmbientSpawning = true;
            Phase = MissionPhase.Scavenge;
            HUD.Banner("FIND FUEL FOR THE ENGINE", UIKit.Orange, 2.6f);
            AudioKit.Play2D("objective", 0.8f);
        }

        public void CollectFuel(Vector3 pos)
        {
            Carried++;
            HUD.Toast("FUEL CAN COLLECTED", UIKit.Orange, "jerrycan");
            Noise.Emit(pos, 16f);
            if (Phase == MissionPhase.Scavenge && Train.I.Fuel + Carried >= Train.FuelNeeded)
                HUD.Banner("RETURN TO THE ENGINE", UIKit.Orange, 2f);
        }

        void PourFuel()
        {
            var train = Train.I;
            while (Carried > 0 && train.Fuel < Train.FuelNeeded)
            {
                Carried--;
                train.Fuel++;
                Gained[(int)Res.Fuel]++;
                // every refuel fires the boiler — the noise calls the next horde wave
                _wavesStarted++;
                if (_wavesStarted <= ZombieDirector.I.WaveCount && !ZombieDirector.I.WaveActive)
                    StartWave(_wavesStarted);
            }
            Carried = 0;
            train.EngineRunning = true;
            AudioKit.Play("fuel", train.FrontPosition, 1f);
            HUD.Toast("ENGINE REFUELED " + train.Fuel + "/" + Train.FuelNeeded, UIKit.Orange, "jerrycan");
            train.SetTurretActive(true);
            if (Phase == MissionPhase.Scavenge && train.Fuel >= Train.FuelNeeded) Phase = MissionPhase.Defend;
        }

        void StartWave(int w)
        {
            var zd = ZombieDirector.I;
            int count = Mathf.RoundToInt((8 + w * 5) * Def.difficulty);
            zd.StartWave(w, count);
            HUD.Banner("WAVE " + w + "/" + zd.WaveCount + ": HORDE INCOMING", UIKit.Red, 2.8f);
            AudioKit.Play2D("scream", 0.6f);
            CameraRig.I.AddTrauma(0.25f);
        }

        void OnEnable() { if (ZombieDirector.I) ZombieDirector.I.WaveCleared += OnWaveCleared; }
        void Start() { if (ZombieDirector.I) { ZombieDirector.I.WaveCleared -= OnWaveCleared; ZombieDirector.I.WaveCleared += OnWaveCleared; } }
        void OnDisable() { if (ZombieDirector.I) ZombieDirector.I.WaveCleared -= OnWaveCleared; }

        void OnWaveCleared(int w)
        {
            WavesCleared = Mathf.Max(WavesCleared, w);
            HUD.Banner("WAVE " + w + " CLEARED", UIKit.Green, 2f);
            SaveSystem.AddXp(15 * w);
            // a wave that was queued while another was running starts now
            if (_wavesStarted > w && _wavesStarted <= ZombieDirector.I.WaveCount) StartWave(w + 1);
        }

        void RescueMechanic()
        {
            MechanicRescued = true;
            HUD.Banner("MECHANIC RESCUED!", UIKit.Green, 2.2f);
            HUD.Toast("REPAIRS ARE NOW FASTER", UIKit.Green, "gear-hammer");
            AudioKit.Play2D("objective", 0.8f);
            SaveSystem.AddXp(40);
            if (NavMesh.SamplePosition(_mechanic.transform.position, out var hit, 3f, NavMesh.AllAreas))
            {
                _mechanic.transform.position = hit.position;
                _mechAgent = _mechanic.AddComponent<NavMeshAgent>();
                _mechAgent.speed = 5.2f;
                _mechAgent.radius = 0.35f;
                _mechAgent.height = 1.8f;
                _mechAgent.SetDestination(Train.I.SidePoint(3, 0, 3.6f));
                _mechFollowing = true;
                _mechAnim.Loop(1.1f, 0.15f, "Run", "Run_Gun", "Walk");
            }
            else BoardMechanic();
        }

        void BoardMechanic()
        {
            _mechFollowing = false;
            if (!SaveSystem.Data.survivors.Contains("mechanic")) SaveSystem.Data.survivors.Add("mechanic");
            if (_mechanic) Destroy(_mechanic);
            Train.I.ApplyUpgradeVisuals();
            HUD.Toast("MECHANIC JOINED THE CREW", UIKit.Green, "person");
        }

        IEnumerator Depart()
        {
            Phase = MissionPhase.Departing;
            var train = Train.I;
            var player = GameBoot.I.Player;
            if (_mechFollowing) BoardMechanic();
            player.SetHidden(true);
            ZombieDirector.I.StopAll();
            CameraRig.I.Target = train.Cars[0].transform;
            CameraRig.I.Cinematic = true;
            train.Depart(train.MaxSpeed);
            HUD.Banner("ALL ABOARD!", UIKit.Yellow, 2.4f);
            ObjectiveText = "LEAVING THE STATION";
            float t = 0;
            while (t < 7f) { t += Time.deltaTime; yield return null; }
            Complete();
        }

        void Complete()
        {
            Phase = MissionPhase.Done;
            var d = SaveSystem.Data;
            if (!d.completed.Contains(Def.id)) d.completed.Add(Def.id);
            int idx = System.Array.IndexOf(GameData.Missions, Def);
            d.nextMission = Mathf.Min(GameData.Missions.Length - 1, Mathf.Max(d.nextMission, idx + 1));
            // bonus scrap for an undamaged train
            float hpFrac = Train.I.TotalHp / Train.I.TotalMaxHp;
            int bonus = Mathf.RoundToInt(20 * hpFrac * Def.difficulty);
            Gain(Res.Scrap, bonus);
            bool lvl = SaveSystem.AddXp(60 + Kills * 2);
            SaveSystem.Save();
            GameBoot.I.ShowResults(true, bonus, lvl);
        }

        public void Fail(string reason)
        {
            if (Phase == MissionPhase.Failed || Phase == MissionPhase.Done) return;
            Phase = MissionPhase.Failed;
            ZombieDirector.I.StopAll();
            SaveSystem.Save();
            GameBoot.I.ShowDefeat(reason);
        }

        // ---------------------------------------------------------------------------------------- tick
        void Update()
        {
            var g = GameBoot.I;
            if (g == null || g.State != GameState.Playing) return;
            var train = Train.I;
            var player = g.Player;

            if (_mechFollowing && _mechAgent && !_mechAgent.pathPending && _mechAgent.remainingDistance < 1.2f) BoardMechanic();

            if (train && Phase != MissionPhase.Arrival && Phase != MissionPhase.Departing)
            {
                // the boiler builds pressure in proportion to the fuel poured in
                float cap = train.Fuel / (float)Train.FuelNeeded;
                if (train.Fuel > 0) train.Pressure = Mathf.MoveTowards(train.Pressure, cap, Time.deltaTime / 75f * (1f + 0.3f * SaveSystem.Data.engine));
                if (!train.Cars[0].Alive) Fail("THE ENGINE WAS DESTROYED");
                else if (train.TotalHp < train.TotalMaxHp * 0.18f) Fail("THE TRAIN WAS OVERRUN");
            }

            bool wavesDone = WavesCleared >= ZombieDirector.I.WaveCount;
            if (Phase == MissionPhase.Defend && train.Pressure >= 0.999f && wavesDone && !ZombieDirector.I.WaveActive)
            {
                Phase = MissionPhase.Board;
                HUD.Banner("ENGINE READY — BOARD THE TRAIN", UIKit.Green, 3f);
                AudioKit.Play2D("horn", 0.7f);
            }

            UpdateObjective(train, player, wavesDone);
        }

        void UpdateObjective(Train train, PlayerController player, bool wavesDone)
        {
            var zd = ZombieDirector.I;
            string mech = Def.rescueMechanic && !MechanicRescued && _mechanic != null ? "  //  RESCUE THE MECHANIC" : "";
            Waypoint = null;
            WaveText = zd.WaveActive ? "WAVE " + zd.Wave + "/" + zd.WaveCount + ": HORDE INCOMING  (" + zd.WaveRemaining + ")"
                     : WavesCleared > 0 && !wavesDone ? "WAVE " + WavesCleared + "/" + zd.WaveCount + " CLEARED" : "";
            switch (Phase)
            {
                case MissionPhase.Scavenge:
                    if (Carried > 0)
                    {
                        ObjectiveText = "DEFEND THE TRAIN  //  REFUEL THE ENGINE (" + (train.Fuel + Carried) + "/" + Train.FuelNeeded + ")";
                        Waypoint = _refuelPoint.position;
                        WaypointIcon = "steam-locomotive";
                    }
                    else
                    {
                        ObjectiveText = (train.Fuel > 0 ? "DEFEND THE TRAIN  //  " : "") + "FIND FUEL (" + train.Fuel + "/" + Train.FuelNeeded + ")" + mech;
                        FuelCan best = null;
                        float bd = float.MaxValue;
                        foreach (var c in _cans)
                        {
                            if (c == null) continue;
                            float d = (c.transform.position - player.transform.position).sqrMagnitude;
                            if (d < bd) { bd = d; best = c; }
                        }
                        if (best) { Waypoint = best.transform.position; WaypointIcon = "jerrycan"; }
                        else if (_mechanic && !MechanicRescued) { Waypoint = _mechanic.transform.position; WaypointIcon = "person"; }
                    }
                    break;
                case MissionPhase.Defend:
                    ObjectiveText = "DEFEND THE TRAIN  //  ENGINE PRESSURE " + Mathf.RoundToInt(train.Pressure * 100) + "%" + mech;
                    if (_mechanic && !MechanicRescued && !zd.WaveActive) { Waypoint = _mechanic.transform.position; WaypointIcon = "person"; }
                    break;
                case MissionPhase.Board:
                    ObjectiveText = "BOARD THE TRAIN AND DEPART" + mech;
                    Waypoint = _boardPoint.position;
                    WaypointIcon = "steam-locomotive";
                    break;
            }
        }
    }
}
