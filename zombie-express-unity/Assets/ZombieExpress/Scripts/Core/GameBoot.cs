using UnityEngine;

namespace ZombieExpress
{
    public enum GameState { Menu, Playing, Paused, Results, Dead }

    /// <summary>
    /// The single scene object. Builds persistent services (audio, fx, camera, UI) once, then
    /// builds / tears down the world for each mission. The menu shows the parked train at the
    /// station as a live backdrop.
    /// </summary>
    public class GameBoot : MonoBehaviour
    {
        public static GameBoot I;
        public GameState State { get; private set; } = GameState.Menu;
        public PlayerController Player { get; private set; }
        public bool Night { get; private set; }
        public GameData.MissionDef Mission { get; private set; }
        public StationBuilder Station { get; private set; }

        Transform _services, _world;
        Menus _menus;
        float _menuOrbit;

        void Awake()
        {
            if (I != null && I != this) { Destroy(gameObject); return; }
            I = this;
            Application.targetFrameRate = 60;
            Screen.sleepTimeout = SleepTimeout.NeverSleep;
            SaveSystem.Load();
            ApplyQuality();

            _services = new GameObject("Services").transform;
            _services.SetParent(transform, false);
            UIKit.EnsureEventSystem();
            AudioKit.Init(_services);
            Fx.Init(_services);
            CameraRig.Create(_services);
            HUD.Create(_services);
            _menus = Menus.Create(_services);
        }

        void Start()
        {
            BuildWorld(GameData.Missions[Mathf.Clamp(SaveSystem.Data.nextMission, 0, GameData.Missions.Length - 1)]);
            EnterMenu();
        }

        // ------------------------------------------------------------------------------------ world
        void BuildWorld(GameData.MissionDef mission)
        {
            TearDownWorld();
            Mission = mission;
            Night = mission.night;
            _world = new GameObject("World").transform;
            Random.InitState(System.Environment.TickCount);

            Station = new StationBuilder();
            Station.Build(_world, Night);
            var path = new TrackPath(StationBuilder.TrackControl, 12);
            // park the train at its stop so the NavMesh is carved around it
            Train.Create(_world, path, StationBuilder.StopDistance);
            Station.BakeNavMesh();
            ZombieDirector.Create(_world);
            Player = PlayerController.Create(_world, Station.PlayerStart + Vector3.up * 0.8f);
            Player.SetupStats();

            var cam = CameraRig.I;
            cam.Bounds = Station.PlayBounds;
            cam.Target = Player.transform;
            if (Station.Env != null) cam.ApplyEnv(Station.Env);
            else cam.SetGrade(Night ? 0.55f : 0.35f, Night ? new Color(0.78f, 0.86f, 1f) : new Color(1f, 0.97f, 0.92f), Night ? -8f : 6f);
            cam.ApplyFraming(StationBuilder.CameraDefaults);
            cam.Cam.backgroundColor = RenderSettings.fogColor;
            AudioKit.SetIntensity(0f);
        }

        void TearDownWorld()
        {
            if (Station != null) Station.Release();
            if (_world != null)
            {
                _world.gameObject.SetActive(false);
                Destroy(_world.gameObject);
            }
            Zombie.All.Clear();
            Interactable.All.Clear();
            Pickup.All.Clear();
            Noise.Clear();
            ZombieDirector.I = null;
            MissionDirector.I = null;
            Train.I = null;
            Player = null;
            GameInput.ResetAll();
        }

        // ------------------------------------------------------------------------------------ states
        public void EnterMenu()
        {
            Time.timeScale = 1f;
            State = GameState.Menu;
            HUD.I.Show(false);
            Player.SetHidden(true);
            var cam = CameraRig.I;
            cam.Cinematic = true;
            cam.Target = Train.I.Cars[1].transform;
            _menus.ShowMain();
        }

        public void StartMission(int index)
        {
            var def = GameData.Missions[Mathf.Clamp(index, 0, GameData.Missions.Length - 1)];
            if (def != Mission || Zombie.All.Count > 0 || MissionDirector.I != null) BuildWorld(def);
            _menus.HideAll();
            HUD.I.Show(true);
            State = GameState.Playing;
            Time.timeScale = 1f;
            CameraRig.I.ApplyFraming(StationBuilder.CameraDefaults);
            Train.I.Distance = StationBuilder.StopDistance - 70f;
            var md = MissionDirector.Create(_world, Station, def);
            md.Begin();
        }

        public void Pause(bool on)
        {
            if (on && State == GameState.Playing)
            {
                State = GameState.Paused;
                Time.timeScale = 0f;
                GameInput.ResetAll();
                _menus.ShowPause();
            }
            else if (!on && State == GameState.Paused)
            {
                State = GameState.Playing;
                Time.timeScale = 1f;
                _menus.HideAll();
            }
        }

        public void OnPlayerDied()
        {
            if (State != GameState.Playing) return;
            CameraRig.I.AddTrauma(0.6f);
            Invoke(nameof(PlayerDeathScreen), 1.6f);
        }

        void PlayerDeathScreen()
        {
            if (MissionDirector.I != null) MissionDirector.I.Fail("YOU WERE KILLED");
            else ShowDefeat("YOU WERE KILLED");
        }

        public void ShowResults(bool success, int bonus, bool levelled)
        {
            State = GameState.Results;
            HUD.I.Show(false);
            _menus.ShowResults(success, bonus, levelled);
        }

        public void ShowDefeat(string reason)
        {
            State = GameState.Dead;
            Time.timeScale = 1f;
            HUD.I.Show(false);
            _menus.ShowDefeat(reason);
        }

        public void ReturnToMenu()
        {
            SaveSystem.Save();
            BuildWorld(GameData.Missions[Mathf.Clamp(SaveSystem.Data.nextMission, 0, GameData.Missions.Length - 1)]);
            EnterMenu();
        }

        public void RetryMission()
        {
            BuildWorld(Mission);
            StartMission(System.Array.IndexOf(GameData.Missions, Mission));
        }

        public void ApplyQuality()
        {
            var s = SaveSystem.Data.settings;
            int q = Mathf.Clamp(s.quality, 0, 2);
            // URP asset quality levels come from the project template (Low / Medium / High …)
            int levels = QualitySettings.names.Length;
            if (levels > 0) QualitySettings.SetQualityLevel(Mathf.Clamp(Mathf.RoundToInt(q / 2f * (levels - 1)), 0, levels - 1), true);
            // the camera sits ~33 m from the action, so shadows must reach past it
            QualitySettings.shadowDistance = q == 0 ? 50f : q == 1 ? 65f : 80f;
            InstancedScatter.Density = q == 0 ? 0.4f : q == 1 ? 0.7f : 1f;
            if (CameraRig.I) CameraRig.I.SetPostEnabled(q > 0);
            AudioKit.ApplyVolume();
        }

        void Update()
        {
            if (GameInput.Pause)
            {
                if (State == GameState.Playing) Pause(true);
                else if (State == GameState.Paused) Pause(false);
            }
            if (State == GameState.Menu && CameraRig.I)
            {
                _menuOrbit += Time.unscaledDeltaTime * 4f;
                CameraRig.I.Yaw = 28f + Mathf.Sin(_menuOrbit * Mathf.Deg2Rad * 3f) * 25f;
            }
        }

        void OnApplicationPause(bool paused)
        {
            if (!paused) return;
            SaveSystem.Save();
            if (State == GameState.Playing) Pause(true);
        }

        void OnApplicationQuit() => SaveSystem.Save();
    }
}
