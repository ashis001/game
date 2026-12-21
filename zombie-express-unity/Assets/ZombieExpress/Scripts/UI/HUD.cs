using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace ZombieExpress
{
    /// <summary>
    /// In-game HUD laid out after the reference: portrait + health/stamina + level (top-left),
    /// resource row, chapter/objective plate (top-centre), settings/pause + minimap (top-right),
    /// floating move stick (left), fire/aim stick and action buttons (right), contextual action
    /// button, damage numbers, elite enemy labels, toasts and an objective waypoint arrow.
    /// </summary>
    public class HUD : MonoBehaviour
    {
        public static HUD I;
        RectTransform _root, _canvasRt;
        Image _hp, _stamina, _xp, _portraitRing;
        Text _hpText, _level, _fuelText, _scrapText, _ammoText, _medText;
        Text _chapter, _objective, _wave;
        Image _pressure, _trainHp;
        RectTransform _pressureRow, _trainRow;
        Text _pressureText, _trainText;
        RectTransform _minimap, _mapContent, _playerArrow;
        readonly List<Image> _mapDots = new List<Image>();
        readonly List<Image> _mapCars = new List<Image>();
        Image _mapObjective;
        RectTransform _interact;
        Image _interactRing, _interactIcon;
        Text _interactText;
        Image _weaponIcon;
        Text _weaponName, _reloadText;
        Image _reloadBar;
        RectTransform _controls;
        RectTransform _waypoint;
        Text _waypointText;
        Text _banner;
        float _bannerT;
        readonly List<Text> _toasts = new List<Text>();
        readonly List<float> _toastT = new List<float>();
        readonly List<Text> _numbers = new List<Text>();
        readonly List<Vector3> _numberPos = new List<Vector3>();
        readonly List<float> _numberT = new List<float>();
        int _numberNext;
        readonly List<RectTransform> _labels = new List<RectTransform>();

        public static HUD Create(Transform parent)
        {
            var c = UIKit.MakeCanvas("HUD", parent, 10);
            I = c.gameObject.AddComponent<HUD>();
            I._canvasRt = (RectTransform)c.transform;
            I.Build();
            return I;
        }

        public void Show(bool on) => _root.gameObject.SetActive(on);

        void Build()
        {
            _root = UIKit.Stretch("Root", transform);
            BuildStatus();
            BuildObjective();
            BuildTopRight();
            BuildControls();
            BuildFloating();
        }

        // ------------------------------------------------------------------------------------------ build
        void BuildStatus()
        {
            var tl = new Vector2(0, 1);
            var frame = UIKit.Box("Portrait", _root, tl, new Vector2(100, -92), new Vector2(136, 136), UIKit.PanelLight, Art.PlatePanel());
            var pic = UIKit.Anchored("pic", frame.transform, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(118, 118));
            UIKit.Img(pic, Color.white, Art.UISprite("UI/portrait"), false);
            _portraitRing = frame;

            var panel = UIKit.Box("StatusPanel", _root, tl, new Vector2(330, -70), new Vector2(330, 92), UIKit.Panel, Art.PlatePanel());
            UIKit.Icon(panel.transform, "heart-plus", new Vector2(0, 1), new Vector2(26, -24), 26, UIKit.Green);
            _hp = UIKit.Bar(panel.transform, new Vector2(0, 1), new Vector2(150, -24), new Vector2(220, 24), UIKit.Green, new Color(0, 0, 0, 0.6f));
            _hpText = UIKit.Label(panel.transform, "100/100", 24, UIKit.Text, TextAnchor.MiddleRight, true, new Vector2(1, 1), new Vector2(-44, -24), new Vector2(80, 30));
            UIKit.Icon(panel.transform, "sprint", new Vector2(0, 1), new Vector2(26, -54), 22, UIKit.Yellow);
            _stamina = UIKit.Bar(panel.transform, new Vector2(0, 1), new Vector2(150, -54), new Vector2(220, 12), UIKit.Yellow, new Color(0, 0, 0, 0.6f));
            _level = UIKit.Label(panel.transform, "LV. 1  MECHANIC", 26, UIKit.Text, TextAnchor.MiddleLeft, true, new Vector2(0, 0), new Vector2(160, 16), new Vector2(300, 30));
            _xp = UIKit.Bar(panel.transform, new Vector2(1, 0), new Vector2(-50, 12), new Vector2(80, 6), UIKit.Orange, new Color(0, 0, 0, 0.6f));

            // resource row
            var row = UIKit.Anchored("Resources", _root, tl, new Vector2(330, -150), new Vector2(560, 50));
            _fuelText = ResChip(row, 0, "jerrycan", UIKit.Red);
            _scrapText = ResChip(row, 1, "wrench", UIKit.Text);
            _ammoText = ResChip(row, 2, "bullets", UIKit.Yellow);
            _medText = ResChip(row, 3, "first-aid-kit", UIKit.Green);
        }

        Text ResChip(RectTransform row, int i, string icon, Color c)
        {
            var chip = UIKit.Anchored("chip" + i, row, new Vector2(0, 0.5f), new Vector2(-150 + i * 132 + 66, 0), new Vector2(124, 46));
            UIKit.Img(chip, new Color(0, 0, 0, 0.45f), Art.RoundedRect(8));
            UIKit.Icon(chip, icon, new Vector2(0, 0.5f), new Vector2(24, 0), 32, c);
            return UIKit.Label(chip, "0", 30, UIKit.Text, TextAnchor.MiddleLeft, true, new Vector2(0, 0.5f), new Vector2(92, 0), new Vector2(86, 40));
        }

        void BuildObjective()
        {
            var plate = UIKit.Box("Objective", _root, new Vector2(0.5f, 1), new Vector2(0, -78), new Vector2(620, 128), UIKit.Panel, Art.PlatePanel());
            var titleBg = UIKit.Box("TitleBg", plate.transform, new Vector2(0.5f, 1), new Vector2(0, -2), new Vector2(560, 46),
                                    new Color(0.18f, 0.2f, 0.2f, 0.95f), Art.PlatePanel());
            _chapter = UIKit.Label(titleBg.transform, "CHAPTER 1", 36, UIKit.Yellow, TextAnchor.MiddleCenter, true);
            _objective = UIKit.Label(plate.transform, "", 28, UIKit.Text, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 1), new Vector2(0, -68), new Vector2(600, 34));
            _wave = UIKit.Label(plate.transform, "", 28, UIKit.Red, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 1), new Vector2(0, -100), new Vector2(600, 34));

            _pressureRow = UIKit.Anchored("Pressure", _root, new Vector2(0.5f, 1), new Vector2(0, -164), new Vector2(520, 28));
            UIKit.Icon(_pressureRow, "steam-locomotive", new Vector2(0, 0.5f), new Vector2(-18, 0), 30, UIKit.Orange);
            _pressure = UIKit.Bar(_pressureRow, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(420, 18), UIKit.Orange, new Color(0, 0, 0, 0.6f));
            _pressureText = UIKit.Label(_pressureRow, "ENGINE PRESSURE", 20, UIKit.Text, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 0.5f), new Vector2(0, 0), new Vector2(420, 24));
            _trainRow = UIKit.Anchored("TrainHp", _root, new Vector2(0.5f, 1), new Vector2(0, -196), new Vector2(520, 28));
            UIKit.Icon(_trainRow, "shield", new Vector2(0, 0.5f), new Vector2(-18, 0), 28, UIKit.Green);
            _trainHp = UIKit.Bar(_trainRow, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(420, 18), UIKit.Green, new Color(0, 0, 0, 0.6f));
            _trainText = UIKit.Label(_trainRow, "TRAIN", 20, UIKit.Text, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(420, 24));
        }

        void BuildTopRight()
        {
            var tr = new Vector2(1, 1);
            var gear = UIKit.Box("Settings", _root, tr, new Vector2(-400, -60), new Vector2(76, 76), UIKit.PanelLight, Art.RoundedRect(12, true));
            gear.raycastTarget = true;
            UIKit.Icon(gear.transform, "cog", new Vector2(0.5f, 0.5f), Vector2.zero, 52, UIKit.Text);
            gear.gameObject.AddComponent<Button>().onClick.AddListener(() => { GameInput.QueuePause(); });
            var pause = UIKit.Box("Pause", _root, tr, new Vector2(-400, -148), new Vector2(76, 76), UIKit.PanelLight, Art.RoundedRect(12, true));
            pause.raycastTarget = true;
            UIKit.Icon(pause.transform, "pause-button", new Vector2(0.5f, 0.5f), Vector2.zero, 44, UIKit.Text);
            pause.gameObject.AddComponent<Button>().onClick.AddListener(() => GameInput.QueuePause());

            // circular minimap
            var ring = UIKit.Box("MinimapRing", _root, tr, new Vector2(-176, -166), new Vector2(300, 300), new Color(0.35f, 0.4f, 0.42f, 0.9f), Art.Circle(256));
            var mask = UIKit.Anchored("Mask", ring.transform, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(284, 284));
            UIKit.Img(mask, new Color(0.1f, 0.14f, 0.15f, 0.92f), Art.Circle(256), false);
            mask.gameObject.AddComponent<Mask>().showMaskGraphic = true;
            _minimap = mask;
            _mapContent = UIKit.Anchored("Content", mask, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(284, 284));
            // grid lines for a tactical feel
            for (int i = -2; i <= 2; i++)
            {
                UIKit.Img(UIKit.Anchored("gx", mask, new Vector2(0.5f, 0.5f), new Vector2(i * 56, 0), new Vector2(1, 284)), new Color(0.5f, 0.7f, 0.7f, 0.15f));
                UIKit.Img(UIKit.Anchored("gy", mask, new Vector2(0.5f, 0.5f), new Vector2(0, i * 56), new Vector2(284, 1)), new Color(0.5f, 0.7f, 0.7f, 0.15f));
            }
            _mapObjective = UIKit.Img(UIKit.Anchored("obj", _mapContent, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(22, 22)), UIKit.Orange, Art.Icon("jerrycan"), false);
            _playerArrow = UIKit.Anchored("player", mask, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(26, 26));
            UIKit.Img(_playerArrow, UIKit.Yellow, Art.Circle(64), false);
            var cone = UIKit.Anchored("cone", _playerArrow, new Vector2(0.5f, 0.5f), new Vector2(0, 26), new Vector2(10, 30));
            UIKit.Img(cone, new Color(1f, 0.85f, 0.3f, 0.6f), Art.RoundedRect(4));
        }

        void BuildControls()
        {
            _controls = UIKit.Stretch("Controls", _root);
            float s = SaveSystem.Data.settings.buttonScale;
            _controls.localScale = Vector3.one;

            // move stick: the whole lower-left quarter is the touch zone
            var zone = UIKit.Rect("MoveZone", _controls, new Vector2(0, 0), new Vector2(0.4f, 0.62f), new Vector2(0, 0), Vector2.zero, Vector2.zero);
            UIKit.Img(zone, new Color(0, 0, 0, 0.001f), null, false, true);
            var stickBase = UIKit.Anchored("StickBase", zone, new Vector2(0, 0), new Vector2(250, 240), new Vector2(250, 250) * s);
            UIKit.Img(stickBase, new Color(1, 1, 1, 0.12f), Art.Circle(256, 6), false);
            UIKit.Img(UIKit.Anchored("inner", stickBase, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(230, 230) * s), new Color(0, 0, 0, 0.25f), Art.Circle(256), false);
            var knob = UIKit.Anchored("Knob", stickBase, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(110, 110) * s);
            UIKit.Img(knob, new Color(0.85f, 0.88f, 0.88f, 0.55f), Art.Circle(128), false);
            var vs = zone.gameObject.AddComponent<VirtualStick>();
            vs.Base = stickBase; vs.Knob = knob; vs.Radius = 100f * s;

            Vector2 br = new Vector2(1, 0);
            // fire button doubles as the aim stick (drag to aim, hold to fire)
            var fire = UIKit.Anchored("Fire", _controls, br, new Vector2(-250, 230), new Vector2(230, 230) * s);
            UIKit.Img(fire, new Color(0.12f, 0.14f, 0.15f, 0.8f), Art.Circle(256), false, true);
            UIKit.Img(UIKit.Anchored("ring", fire, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(230, 230) * s), new Color(1f, 0.75f, 0.35f, 0.7f), Art.Circle(256, 8), false);
            var fireKnob = UIKit.Anchored("Knob", fire, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(120, 120) * s);
            UIKit.Img(fireKnob, new Color(1f, 0.6f, 0.2f, 0.25f), Art.Circle(128), false);
            UIKit.Icon(fire, "bullets", new Vector2(0.5f, 0.5f), Vector2.zero, 100 * s, new Color(1f, 0.85f, 0.55f));
            var fs = fire.gameObject.AddComponent<VirtualStick>();
            fs.IsAim = true; fs.Base = fire; fs.Knob = fireKnob; fs.Radius = 100f * s;

            ActionButton("Reload", "anticlockwise-rotation", br, new Vector2(-470, 120), 118 * s, () => GameInput.QueueReload());
            ActionButton("Melee", "bowie-knife", br, new Vector2(-480, 285), 118 * s, () => GameInput.QueueMelee());
            ActionButton("Dodge", "dodge", br, new Vector2(-110, 440), 118 * s, () => GameInput.QueueDodge());
            ActionButton("Medkit", "first-aid-kit", br, new Vector2(-300, 470), 96 * s, () => GameInput.QueueMedkit());
            var sprint = ActionButton("Sprint", "sprint", new Vector2(0, 0), new Vector2(470, 110), 110 * s, null);
            sprint.OnHold = h => GameInput.TouchSprint = h;

            // weapon switch: current weapon icon + name + ammo
            var wpn = UIKit.Box("Weapon", _controls, br, new Vector2(-130, 92), new Vector2(230, 140) * s, UIKit.Panel, Art.PlatePanel());
            wpn.raycastTarget = true;
            _weaponIcon = UIKit.Icon(wpn.transform, "ak47", new Vector2(0.5f, 0.5f), new Vector2(0, 14), 86 * s, UIKit.Text);
            _weaponName = UIKit.Label(wpn.transform, "", 22, UIKit.Yellow, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 0), new Vector2(0, 22), new Vector2(220, 28));
            _reloadBar = UIKit.Bar(wpn.transform, new Vector2(0.5f, 0), new Vector2(0, 6), new Vector2(180, 6), UIKit.Yellow, new Color(0, 0, 0, 0.5f));
            var hb = wpn.gameObject.AddComponent<HoldButton>();
            hb.OnPress = () => GameInput.QueueSwitch();
            _reloadText = UIKit.Label(_root, "", 30, UIKit.Yellow, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 0.5f), new Vector2(0, -120), new Vector2(300, 40));

            // contextual action (COLLECT FUEL / SEARCH / REFUEL / REPAIR / BOARD)
            _interact = UIKit.Anchored("Interact", _root, new Vector2(0.5f, 0), new Vector2(330, 150), new Vector2(150, 150) * s);
            var ib = UIKit.Img(_interact, new Color(0.22f, 0.16f, 0.06f, 0.92f), Art.Circle(256), false, true);
            UIKit.Img(UIKit.Anchored("rim", _interact, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(150, 150) * s), UIKit.Orange, Art.Circle(256, 7), false);
            _interactRing = UIKit.Img(UIKit.Anchored("progress", _interact, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(164, 164) * s), UIKit.Yellow, Art.Circle(256, 10), false);
            _interactRing.type = Image.Type.Filled;
            _interactRing.fillMethod = Image.FillMethod.Radial360;
            _interactRing.fillOrigin = 2;
            _interactIcon = UIKit.Icon(_interact, "jerrycan", new Vector2(0.5f, 0.5f), new Vector2(0, 8), 76 * s, UIKit.Yellow);
            _interactText = UIKit.Label(_interact, "", 30, UIKit.Text, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 0), new Vector2(0, -26), new Vector2(360, 36));
            var ih = _interact.gameObject.AddComponent<HoldButton>();
            ih.OnPress = () => GameInput.QueueInteract();
            ih.OnHold = h => GameInput.InteractHeldTouch = h;
            _interact.gameObject.SetActive(false);
        }

        HoldButton ActionButton(string name, string icon, Vector2 anchor, Vector2 pos, float size, System.Action onPress)
        {
            var b = UIKit.Anchored(name, _controls, anchor, pos, new Vector2(size, size));
            UIKit.Img(b, new Color(0.12f, 0.14f, 0.15f, 0.82f), Art.Circle(256), false, true);
            UIKit.Img(UIKit.Anchored("rim", b, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(size, size)), new Color(0.75f, 0.8f, 0.8f, 0.55f), Art.Circle(256, 5), false);
            UIKit.Icon(b, icon, new Vector2(0.5f, 0.5f), Vector2.zero, size * 0.55f, UIKit.Text);
            var hb = b.gameObject.AddComponent<HoldButton>();
            hb.OnPress = onPress;
            return hb;
        }

        void BuildFloating()
        {
            _banner = UIKit.Label(_root, "", 64, UIKit.Red, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 0.5f), new Vector2(0, 170), new Vector2(1400, 90));
            _banner.gameObject.AddComponent<Outline>().effectColor = new Color(0, 0, 0, 0.7f);
            for (int i = 0; i < 6; i++)
            {
                var t = UIKit.Label(_root, "", 28, UIKit.Text, TextAnchor.MiddleRight, true, new Vector2(1, 1), new Vector2(-190, -360 - i * 40), new Vector2(560, 38));
                t.gameObject.SetActive(false);
                _toasts.Add(t);
                _toastT.Add(0);
            }
            for (int i = 0; i < 24; i++)
            {
                var t = UIKit.Label(_root, "", 34, UIKit.Text, TextAnchor.MiddleCenter, true, new Vector2(0, 0), Vector2.zero, new Vector2(260, 50));
                t.gameObject.AddComponent<Outline>().effectColor = new Color(0, 0, 0, 0.8f);
                t.gameObject.SetActive(false);
                _numbers.Add(t);
                _numberPos.Add(Vector3.zero);
                _numberT.Add(0);
            }
            for (int i = 0; i < 6; i++)
            {
                var l = UIKit.Anchored("EliteLabel", _root, new Vector2(0, 0), Vector2.zero, new Vector2(160, 46));
                UIKit.Label(l, "BRUTE", 30, UIKit.Text, TextAnchor.UpperCenter, true);
                UIKit.Bar(l, new Vector2(0.5f, 0), new Vector2(0, 4), new Vector2(120, 10), UIKit.Red, new Color(0, 0, 0, 0.7f));
                l.gameObject.SetActive(false);
                _labels.Add(l);
            }
            _waypoint = UIKit.Anchored("Waypoint", _root, new Vector2(0, 0), Vector2.zero, new Vector2(70, 70));
            UIKit.Img(_waypoint, new Color(1f, 0.6f, 0.15f, 0.9f), Art.Circle(128, 6), false);
            UIKit.Icon(_waypoint, "crosshair", new Vector2(0.5f, 0.5f), Vector2.zero, 40, UIKit.Orange);
            _waypointText = UIKit.Label(_waypoint, "", 24, UIKit.Text, TextAnchor.MiddleCenter, true, new Vector2(0.5f, 0), new Vector2(0, -16), new Vector2(120, 30));
            _waypoint.gameObject.SetActive(false);
        }

        // ------------------------------------------------------------------------------------------ static API
        public static void Toast(string msg, Color c, string icon = null)
        {
            if (I == null) return;
            // shift older toasts down
            for (int i = I._toasts.Count - 1; i > 0; i--)
            {
                I._toasts[i].text = I._toasts[i - 1].text;
                I._toasts[i].color = I._toasts[i - 1].color;
                I._toastT[i] = I._toastT[i - 1];
                I._toasts[i].gameObject.SetActive(I._toasts[i - 1].gameObject.activeSelf);
            }
            I._toasts[0].text = msg;
            I._toasts[0].color = c;
            I._toastT[0] = 2.6f;
            I._toasts[0].gameObject.SetActive(true);
        }

        public static void Banner(string msg, Color c, float time = 2.6f)
        {
            if (I == null) return;
            I._banner.text = msg;
            I._banner.color = c;
            I._bannerT = time;
        }

        public static void DamageNumber(Vector3 world, float amount, bool crit)
        {
            if (I == null) return;
            int i = I._numberNext;
            I._numberNext = (i + 1) % I._numbers.Count;
            var t = I._numbers[i];
            t.text = crit ? "CRIT " + Mathf.RoundToInt(amount) : Mathf.RoundToInt(amount).ToString();
            t.color = crit ? new Color(1f, 0.3f, 0.2f) : new Color(1f, 0.95f, 0.85f);
            t.fontSize = crit ? 44 : 32;
            I._numberPos[i] = world + new Vector3(Random.Range(-0.3f, 0.3f), 0, Random.Range(-0.3f, 0.3f));
            I._numberT[i] = 0.8f;
            t.gameObject.SetActive(true);
        }

        public static void LevelUp()
        {
            Banner("LEVEL UP!  LV. " + SaveSystem.Data.level, UIKit.Yellow, 2f);
            AudioKit.Play2D("levelup", 0.8f);
            var p = GameBoot.I ? GameBoot.I.Player : null;
            if (p) p.SetupStats();
        }

        // ------------------------------------------------------------------------------------------ update
        bool ScreenPos(Vector3 world, out Vector2 local)
        {
            var cam = CameraRig.I ? CameraRig.I.Cam : null;
            local = Vector2.zero;
            if (cam == null) return false;
            Vector3 sp = cam.WorldToScreenPoint(world);
            if (sp.z < 0) return false;
            RectTransformUtility.ScreenPointToLocalPointInRectangle(_root, sp, null, out local);
            local += _root.rect.size * 0.5f;   // children are anchored bottom-left
            return true;
        }

        void Update()
        {
            var g = GameBoot.I;
            if (g == null || !_root.gameObject.activeSelf) return;
            var p = g.Player;
            var d = SaveSystem.Data;
            float dt = Time.unscaledDeltaTime;
            bool touch = GameInput.TouchMode;
            if (_controls.gameObject.activeSelf != touch) _controls.gameObject.SetActive(touch);

            if (p != null)
            {
                _hp.fillAmount = Mathf.Lerp(_hp.fillAmount, p.Health / p.MaxHealth, 0.3f);
                _hp.color = p.Health / p.MaxHealth < 0.3f ? Color.Lerp(UIKit.Red, UIKit.Orange, Mathf.PingPong(Time.time * 3, 1)) : UIKit.Green;
                _hpText.text = Mathf.CeilToInt(p.Health) + "/" + Mathf.RoundToInt(p.MaxHealth);
                _stamina.fillAmount = p.Stamina / p.MaxStamina;
                var w = p.Weapons;
                string reserve = w.Current.infiniteReserve ? "\u221E" : SaveSystem.Get(Res.Ammo).ToString();
                _ammoText.text = w.Mag + "/" + reserve;
                _ammoText.color = w.Mag == 0 ? UIKit.Red : UIKit.Text;
                _weaponIcon.sprite = Art.Icon(w.Current.icon);
                _weaponName.text = w.Current.name;
                _reloadBar.fillAmount = w.Reloading ? w.ReloadProgress : (float)w.Mag / Mathf.Max(1, w.MagSize(w.Index));
                _reloadText.text = w.Reloading ? "RELOADING" : (w.Mag == 0 ? "RELOAD!" : "");

                // contextual button
                var f = p.Focus;
                bool showInteract = f != null && g.State == GameState.Playing;
                if (_interact.gameObject.activeSelf != showInteract) _interact.gameObject.SetActive(showInteract);
                if (showInteract)
                {
                    _interactText.text = f.Prompt;
                    _interactIcon.sprite = Art.Icon(f.Icon);
                    _interactRing.fillAmount = p.InteractProgress;
                    _interact.localScale = Vector3.one * (1f + 0.04f * Mathf.Sin(Time.unscaledTime * 6f));
                }
            }
            _level.text = "LV. " + d.level + "  MECHANIC";
            _xp.fillAmount = d.xp / (float)d.XpForNext;
            _scrapText.text = SaveSystem.Get(Res.Scrap).ToString();
            _medText.text = d.medkits.ToString();

            var m = MissionDirector.I;
            if (m != null)
            {
                _fuelText.text = (Train.I ? Train.I.Fuel : 0) + "/" + Train.FuelNeeded;
                _chapter.text = m.ChapterTitle;
                _objective.text = m.ObjectiveText;
                _wave.text = m.WaveText;
                bool defend = m.ShowTrainBars;
                _pressureRow.gameObject.SetActive(defend);
                _trainRow.gameObject.SetActive(defend);
                if (defend && Train.I)
                {
                    _pressure.fillAmount = Train.I.Pressure;
                    _pressureText.text = "ENGINE PRESSURE " + Mathf.RoundToInt(Train.I.Pressure * 100) + "%";
                    float th = Train.I.TotalHp / Train.I.TotalMaxHp;
                    _trainHp.fillAmount = th;
                    _trainHp.color = Time.time - Train.I.LastDamageTime < 0.3f ? UIKit.Red : (th < 0.35f ? UIKit.Orange : UIKit.Green);
                    _trainText.text = "TRAIN " + Mathf.RoundToInt(th * 100) + "%";
                }
            }

            UpdateMinimap(p, m);
            UpdateWaypoint(p, m);
            UpdateLabels();

            for (int i = 0; i < _toasts.Count; i++)
            {
                if (!_toasts[i].gameObject.activeSelf) continue;
                _toastT[i] -= dt;
                var c = _toasts[i].color;
                c.a = Mathf.Clamp01(_toastT[i] / 0.5f);
                _toasts[i].color = c;
                if (_toastT[i] <= 0) _toasts[i].gameObject.SetActive(false);
            }
            for (int i = 0; i < _numbers.Count; i++)
            {
                if (!_numbers[i].gameObject.activeSelf) continue;
                _numberT[i] -= dt;
                if (_numberT[i] <= 0 || !ScreenPos(_numberPos[i] + Vector3.up * (0.8f - _numberT[i]) * 1.6f, out var lp))
                {
                    _numbers[i].gameObject.SetActive(false);
                    continue;
                }
                var rt = (RectTransform)_numbers[i].transform;
                rt.anchoredPosition = lp;
                float pop = _numberT[i] > 0.65f ? Mathf.Lerp(1f, 1.4f, (_numberT[i] - 0.65f) / 0.15f) : 1f;
                rt.localScale = Vector3.one * pop;
                var c = _numbers[i].color;
                c.a = Mathf.Clamp01(_numberT[i] / 0.3f);
                _numbers[i].color = c;
            }
            if (_bannerT > 0)
            {
                _bannerT -= dt;
                var c = _banner.color;
                c.a = Mathf.Clamp01(_bannerT / 0.6f);
                _banner.color = c;
                _banner.transform.localScale = Vector3.one * (1f + Mathf.Max(0, _bannerT - 2.2f) * 0.5f);
                if (_bannerT <= 0) _banner.text = "";
            }
        }

        void UpdateMinimap(PlayerController p, MissionDirector m)
        {
            if (p == null || CameraRig.I == null) return;
            const float scale = 3.4f;   // px per metre
            Vector3 center = p.transform.position;
            Quaternion inv = Quaternion.Euler(0, 0, CameraRig.I.Yaw);
            Vector2 ToMap(Vector3 w) => inv * new Vector2((w.x - center.x) * scale, (w.z - center.z) * scale);

            _playerArrow.localRotation = Quaternion.Euler(0, 0, -(Mathf.Atan2(p.AimDirection.x, p.AimDirection.z) * Mathf.Rad2Deg) + CameraRig.I.Yaw);
            int di = 0;
            foreach (var z in Zombie.All)
            {
                if (!z.Alive) continue;
                Vector2 mp = ToMap(z.transform.position);
                if (mp.magnitude > 150) continue;
                if (di >= _mapDots.Count)
                    _mapDots.Add(UIKit.Img(UIKit.Anchored("z", _mapContent, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(12, 12)), UIKit.Red, Art.Circle(32), false));
                var dot = _mapDots[di++];
                dot.gameObject.SetActive(true);
                dot.rectTransform.anchoredPosition = mp;
                dot.rectTransform.sizeDelta = Vector2.one * (z.Def.showLabel ? 18 : 11);
                dot.color = z.Def.showLabel ? UIKit.Orange : UIKit.Red;
            }
            for (; di < _mapDots.Count; di++) _mapDots[di].gameObject.SetActive(false);

            if (Train.I)
            {
                for (int i = 0; i < Train.I.Cars.Count; i++)
                {
                    if (i >= _mapCars.Count)
                        _mapCars.Add(UIKit.Img(UIKit.Anchored("car", _mapContent, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(10, 38)),
                                               UIKit.Yellow, Art.RoundedRect(3), true));
                    var car = Train.I.Cars[i];
                    var img = _mapCars[i];
                    img.rectTransform.anchoredPosition = ToMap(car.transform.position);
                    img.rectTransform.sizeDelta = new Vector2(10, car.Length * scale * 0.95f);
                    img.rectTransform.localRotation = Quaternion.Euler(0, 0, -car.transform.eulerAngles.y + CameraRig.I.Yaw);
                    img.color = car.Alive ? (car.HurtFlash > 0 ? UIKit.Red : (i == 0 ? UIKit.Yellow : new Color(0.85f, 0.75f, 0.4f))) : Color.gray;
                }
            }
            if (m != null && m.Waypoint.HasValue)
            {
                Vector2 mp = Vector2.ClampMagnitude(ToMap(m.Waypoint.Value), 128);
                _mapObjective.gameObject.SetActive(true);
                _mapObjective.rectTransform.anchoredPosition = mp;
                _mapObjective.sprite = Art.Icon(m.WaypointIcon);
            }
            else _mapObjective.gameObject.SetActive(false);
        }

        void UpdateWaypoint(PlayerController p, MissionDirector m)
        {
            if (p == null || m == null || !m.Waypoint.HasValue || GameBoot.I.State != GameState.Playing)
            {
                _waypoint.gameObject.SetActive(false);
                return;
            }
            Vector3 target = m.Waypoint.Value + Vector3.up * 1.5f;
            float dist = Vector3.Distance(p.transform.position, m.Waypoint.Value);
            if (dist < 4f) { _waypoint.gameObject.SetActive(false); return; }
            _waypoint.gameObject.SetActive(true);
            var cam = CameraRig.I.Cam;
            Vector3 sp = cam.WorldToScreenPoint(target);
            bool behind = sp.z < 0;
            if (behind) sp = -sp;
            Vector2 size = _root.rect.size;
            RectTransformUtility.ScreenPointToLocalPointInRectangle(_root, sp, null, out var lp);
            lp += size * 0.5f;
            Vector2 margin = new Vector2(90, 110);
            bool onScreen = !behind && lp.x > margin.x && lp.x < size.x - margin.x && lp.y > margin.y && lp.y < size.y - margin.y * 2.4f;
            if (!onScreen)
            {
                Vector2 c = size * 0.5f;
                Vector2 dir = (lp - c).normalized;
                float k = Mathf.Min((size.x * 0.5f - margin.x) / Mathf.Max(0.001f, Mathf.Abs(dir.x)),
                                    (size.y * 0.5f - margin.y * 1.7f) / Mathf.Max(0.001f, Mathf.Abs(dir.y)));
                lp = c + dir * k;
            }
            _waypoint.anchoredPosition = lp;
            _waypointText.text = Mathf.RoundToInt(dist) + "m";
        }

        void UpdateLabels()
        {
            int li = 0;
            var p = GameBoot.I.Player;
            foreach (var z in Zombie.All)
            {
                if (li >= _labels.Count) break;
                if (!z.Alive || !z.Def.showLabel || p == null) continue;
                if (Vector3.Distance(z.transform.position, p.transform.position) > 26f) continue;
                if (!ScreenPos(z.transform.position + Vector3.up * (z.Def.height + 0.5f), out var lp)) continue;
                var l = _labels[li++];
                l.gameObject.SetActive(true);
                l.anchoredPosition = lp;
                var t = l.GetComponentInChildren<Text>();
                t.text = z.Def.label;
                t.color = z.Def.type == ZType.Spitter ? new Color(0.7f, 1f, 0.4f) : z.Def.type == ZType.Exploder ? UIKit.Orange : UIKit.Red;
                var fills = l.GetComponentsInChildren<Image>();
                if (fills.Length > 1) fills[1].fillAmount = z.Hp / z.MaxHp;
            }
            for (; li < _labels.Count; li++) _labels[li].gameObject.SetActive(false);
        }
    }
}
