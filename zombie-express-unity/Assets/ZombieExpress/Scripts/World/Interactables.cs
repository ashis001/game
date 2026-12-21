using System.Collections.Generic;
using UnityEngine;

namespace ZombieExpress
{
    /// <summary>Base for anything the player can use with the contextual action button.</summary>
    public abstract class Interactable : MonoBehaviour
    {
        public static readonly List<Interactable> All = new List<Interactable>();
        public float Radius = 2.4f;
        public float HoldTime = 1f;
        public string Prompt = "USE";
        public string Icon = "hand";
        public Vector3 PointOffset = new Vector3(0, 0, 0);
        public Vector3 InteractPoint => transform.position + PointOffset;

        protected virtual void OnEnable() => All.Add(this);
        protected virtual void OnDisable() => All.Remove(this);

        public virtual bool CanInteract(PlayerController p) => true;
        public virtual float HoldSpeedMultiplier(PlayerController p) => 1f;
        public virtual void OnHoldStart(PlayerController p) { }
        public abstract void Interact(PlayerController p);
    }

    /// <summary>Searchable container: crates, lockers, toolboxes, car trunks. Loot scales with storage upgrade.</summary>
    public class SupplyCrate : Interactable
    {
        public Res[] LootTypes = { Res.Scrap, Res.Ammo };
        public Vector2Int[] LootRanges = { new Vector2Int(4, 9), new Vector2Int(15, 30) };
        public bool GivesMedkit;
        public bool GivesFuel;
        bool _searched;
        GameObject _glow;

        void Start()
        {
            Prompt = "SEARCH";
            Icon = "wooden-crate";
            HoldTime = 1.1f;
            _glow = new GameObject("lootGlow");
            _glow.transform.SetParent(transform, false);
            _glow.transform.localPosition = Vector3.up * 0.05f;
            var q = Art.Quad("glow", _glow.transform, Vector3.zero, new Vector2(2.2f, 2.2f),
                             Art.Particle(true, Art.Ring, new Color(1f, 0.75f, 0.3f, 0.55f)));
            q.transform.localPosition = new Vector3(0, 0.02f, 0);
        }

        void Update()
        {
            if (_glow && !_searched)
                _glow.transform.localScale = Vector3.one * (0.9f + 0.1f * Mathf.Sin(Time.time * 3f));
        }

        public override bool CanInteract(PlayerController p) => !_searched;

        public override float HoldSpeedMultiplier(PlayerController p) =>
            SaveSystem.Data.survivors.Contains("scavenger") ? 0.6f : 1f;

        public override void OnHoldStart(PlayerController p) => AudioKit.Play("search", transform.position, 0.6f);

        public override void Interact(PlayerController p)
        {
            _searched = true;
            if (_glow) Destroy(_glow);
            float mul = 1f + 0.2f * SaveSystem.Data.storage;
            for (int i = 0; i < LootTypes.Length; i++)
            {
                int amount = Mathf.RoundToInt(Random.Range(LootRanges[i].x, LootRanges[i].y + 1) * mul);
                if (amount <= 0) continue;
                MissionDirector.Gain(LootTypes[i], amount);
                HUD.Toast("+" + amount + " " + GameData.ResNames[(int)LootTypes[i]], GameData.ResColors[(int)LootTypes[i]],
                          GameData.ResIcons[(int)LootTypes[i]]);
            }
            if (GivesMedkit)
            {
                SaveSystem.Data.medkits++;
                HUD.Toast("+1 MEDICAL KIT", new Color(0.5f, 1f, 0.6f), "first-aid-kit");
            }
            if (GivesFuel) MissionDirector.I.CollectFuel(transform.position);
            AudioKit.Play("pickup", transform.position, 0.9f);
            Fx.Dust(transform.position + Vector3.up * 0.5f, 0.7f);
            SaveSystem.AddXp(4);
            // open lid look: tilt slightly and darken
            var model = transform.Find("model");
            if (model) Art.Tint(model.gameObject, new Color(0.65f, 0.65f, 0.65f));
        }
    }

    /// <summary>Fuel canister: the core objective item of the station mission.</summary>
    public class FuelCan : Interactable
    {
        void Start()
        {
            Prompt = "COLLECT FUEL";
            Icon = "jerrycan";
            HoldTime = 0.6f;
            var beacon = new GameObject("beacon");
            beacon.transform.SetParent(transform, false);
            beacon.transform.localPosition = new Vector3(0, 0.6f, 0);
            var l = beacon.AddComponent<Light>();
            l.type = LightType.Point;
            l.color = new Color(1f, 0.6f, 0.2f);
            l.range = 3.5f;
            l.intensity = 2.2f;
            l.shadows = LightShadows.None;
            beacon.AddComponent<Flicker>();
            Art.Quad("ring", transform, new Vector3(0, 0.03f, 0), new Vector2(2.4f, 2.4f),
                     Art.Particle(true, Art.Ring, new Color(1f, 0.55f, 0.15f, 0.8f)));
        }

        void Update()
        {
            var m = transform.Find("model");
            if (m) m.localRotation = Quaternion.Euler(0, Time.time * 40f, 0);
        }

        public override void Interact(PlayerController p)
        {
            MissionDirector.I.CollectFuel(transform.position);
            AudioKit.Play("fuel", transform.position, 1f);
            Fx.Glow(transform.position + Vector3.up * 0.5f, new Color(1f, 0.6f, 0.2f, 0.9f), 3f, 0.5f);
            Destroy(gameObject);
        }
    }

    /// <summary>Generic callback interactable (refuel engine, board train, repair car, rescue survivor).</summary>
    public class ActionPoint : Interactable
    {
        public System.Func<PlayerController, bool> Condition;
        public System.Action<PlayerController> OnUse;
        public System.Func<PlayerController, float> SpeedFn;

        public override bool CanInteract(PlayerController p) => Condition == null || Condition(p);
        public override float HoldSpeedMultiplier(PlayerController p) => SpeedFn != null ? SpeedFn(p) : 1f;
        public override void Interact(PlayerController p) => OnUse?.Invoke(p);
    }

    /// <summary>Loot dropped by zombies: magnetises to the player and auto-collects.</summary>
    public class Pickup : MonoBehaviour
    {
        public static readonly List<Pickup> All = new List<Pickup>();
        public Res Type;
        public int Amount;
        float _age;
        Vector3 _vel;

        public static void Drop(Res type, int amount, Vector3 pos, Transform parent)
        {
            var go = new GameObject("pickup_" + type);
            go.transform.SetParent(parent, false);
            go.transform.position = pos + Vector3.up * 0.6f;
            var p = go.AddComponent<Pickup>();
            p.Type = type;
            p.Amount = amount;
            p._vel = new Vector3(Random.Range(-2f, 2f), 4f, Random.Range(-2f, 2f));
            Color c = GameData.ResColors[(int)type];
            var core = GameObject.CreatePrimitive(PrimitiveType.Cube);
            Destroy(core.GetComponent<Collider>());
            core.transform.SetParent(go.transform, false);
            core.transform.localScale = Vector3.one * 0.22f;
            core.GetComponent<Renderer>().sharedMaterial = Art.Solid(c * 0.6f, 0.5f, 0.6f, c * 1.6f);
            Art.Quad("glow", go.transform, Vector3.zero, new Vector2(0.9f, 0.9f), Art.Particle(true, Art.SoftDot, new Color(c.r, c.g, c.b, 0.6f)));
        }

        void OnEnable() => All.Add(this);
        void OnDisable() => All.Remove(this);

        void Update()
        {
            _age += Time.deltaTime;
            var p = GameBoot.I ? GameBoot.I.Player : null;
            Vector3 pos = transform.position;
            if (_age < 0.6f)
            {
                _vel += Vector3.down * 14f * Time.deltaTime;
                pos += _vel * Time.deltaTime;
                if (pos.y < 0.35f) { pos.y = 0.35f; _vel *= 0.4f; _vel.y = Mathf.Abs(_vel.y) * 0.4f; }
            }
            else if (p != null && p.Alive && !p.Hidden)
            {
                Vector3 to = p.transform.position + Vector3.up - pos;
                float d = to.magnitude;
                if (d < 5.5f) pos += to.normalized * Mathf.Lerp(14f, 4f, d / 5.5f) * Time.deltaTime;
                if (d < 0.7f)
                {
                    MissionDirector.Gain(Type, Amount);
                    HUD.Toast("+" + Amount + " " + GameData.ResNames[(int)Type], GameData.ResColors[(int)Type], GameData.ResIcons[(int)Type]);
                    AudioKit.Play("pickup", pos, 0.5f, 0.15f);
                    Destroy(gameObject);
                    return;
                }
                pos.y = 0.35f + Mathf.Sin(_age * 4f) * 0.08f;
            }
            transform.position = pos;
            transform.GetChild(0).localRotation = Quaternion.Euler(_age * 90f, _age * 140f, 0);
            if (_age > 40f) Destroy(gameObject);
        }
    }
}
