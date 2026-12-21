using System.Collections.Generic;
using UnityEngine;

namespace ZombieExpress
{
    /// <summary>Railway centre line as a sampled polyline with arc-length lookup.</summary>
    public class TrackPath
    {
        readonly List<Vector3> _pts = new List<Vector3>();
        readonly List<float> _len = new List<float>();
        public float Length => _len.Count > 0 ? _len[_len.Count - 1] : 0f;

        public TrackPath(IList<Vector3> controlPoints, int samplesPerSegment = 12)
        {
            // Catmull-Rom through the control points for smooth curves
            for (int i = 0; i < controlPoints.Count - 1; i++)
            {
                Vector3 p0 = controlPoints[Mathf.Max(0, i - 1)], p1 = controlPoints[i], p2 = controlPoints[i + 1],
                        p3 = controlPoints[Mathf.Min(controlPoints.Count - 1, i + 2)];
                for (int s = 0; s < samplesPerSegment; s++)
                {
                    float t = s / (float)samplesPerSegment;
                    _pts.Add(0.5f * (2f * p1 + (-p0 + p2) * t + (2f * p0 - 5f * p1 + 4f * p2 - p3) * t * t +
                                     (-p0 + 3f * p1 - 3f * p2 + p3) * t * t * t));
                }
            }
            _pts.Add(controlPoints[controlPoints.Count - 1]);
            float acc = 0;
            _len.Add(0);
            for (int i = 1; i < _pts.Count; i++) { acc += Vector3.Distance(_pts[i - 1], _pts[i]); _len.Add(acc); }
        }

        public void Evaluate(float s, out Vector3 pos, out Vector3 tangent)
        {
            s = Mathf.Clamp(s, 0, Length);
            int lo = 0, hi = _len.Count - 1;
            while (hi - lo > 1)
            {
                int mid = (lo + hi) / 2;
                if (_len[mid] < s) lo = mid; else hi = mid;
            }
            float seg = _len[hi] - _len[lo];
            float k = seg > 0 ? (s - _len[lo]) / seg : 0;
            pos = Vector3.Lerp(_pts[lo], _pts[hi], k);
            tangent = (_pts[hi] - _pts[lo]).normalized;
        }

        /// <summary>Distance along the path of the sample nearest to a world position (z-monotonic track).</summary>
        public float Project(Vector3 p)
        {
            float best = float.MaxValue, bs = 0;
            for (int i = 0; i < _pts.Count; i++)
            {
                float d = (new Vector2(_pts[i].x - p.x, _pts[i].z - p.z)).sqrMagnitude;
                if (d < best) { best = d; bs = _len[i]; }
            }
            return bs;
        }
    }

    /// <summary>One carriage: its own durability, armour, damage smoke and repair point.</summary>
    public class TrainCar : MonoBehaviour, IDamageable
    {
        public string Kind;
        public float Hp, MaxHp;
        public float Length;
        public bool Alive => Hp > 0;
        public BoxCollider Box { get; private set; }
        ParticleSystem _damageSmoke;
        bool _burning;
        float _hurtT;

        public void Init(string kind, float maxHp, float length)
        {
            Kind = kind;
            MaxHp = Hp = maxHp;
            Length = length;
            Box = GetComponent<BoxCollider>();
        }

        public Vector3 ClosestPoint(Vector3 p) => Box ? Box.ClosestPoint(p) : transform.position;

        public void TakeDamage(Damage d)
        {
            if (!Alive || GameBoot.I.State != GameState.Playing) return;
            float armor = 1f - 0.15f * SaveSystem.Data.armor;
            Hp = Mathf.Max(0, Hp - d.amount * armor);
            _hurtT = 0.2f;
            if (d.point != Vector3.zero) Fx.Sparks(d.point + Vector3.up * 0.8f, (d.point - transform.position).normalized, 4);
            if (Hp < MaxHp * 0.5f && _damageSmoke == null)
                _damageSmoke = Fx.MakeSmoke(transform, new Vector3(0, 3f, 0), 1.4f, new Color(0.12f, 0.12f, 0.12f, 0.6f), 6f);
            if (Hp <= 0 && !_burning)
            {
                _burning = true;
                Fx.MakeFire(transform, new Vector3(0, 2.2f, 0), 1.6f, true);
                Fx.Explosion(transform.position + Vector3.up * 2f, 2.5f, new Color(1f, 0.5f, 0.2f));
                AudioKit.Play("explode", transform.position, 0.8f);
                Train.I.OnCarDestroyed(this);
            }
            Train.I.NotifyDamaged(this);
        }

        public void Repair(float amount)
        {
            Hp = Mathf.Min(MaxHp, Hp + amount);
            if (Hp >= MaxHp * 0.5f && _damageSmoke != null) { Destroy(_damageSmoke.gameObject); _damageSmoke = null; }
            Fx.Sparks(transform.position + Vector3.up * 1.5f, Vector3.up, 10);
        }

        public float HurtFlash => _hurtT;
        void Update() { if (_hurtT > 0) _hurtT -= Time.deltaTime; }
    }

    /// <summary>
    /// The armoured train: locomotive + fuel tank car + storage boxcar + workshop + turret car,
    /// moving along a path-based railway with acceleration, braking, wheel spin, chimney smoke,
    /// headlight, horn and engine audio. Holds fuel, engine pressure and visual upgrades.
    /// </summary>
    public class Train : MonoBehaviour
    {
        public static Train I;
        public TrackPath Path;
        public readonly List<TrainCar> Cars = new List<TrainCar>();
        public TrainCar Loco => Cars.Count > 0 ? Cars[0] : null;
        public float Distance;          // arc length of the locomotive front
        public float Speed, TargetSpeed;
        public float MaxSpeed = 16f;
        public int Fuel;
        public const int FuelNeeded = 3;
        public float Pressure;          // engine warm-up during defense, 0..1
        public bool EngineRunning;
        public float TotalHp { get { float s = 0; foreach (var c in Cars) s += c.Hp; return s; } }
        public float TotalMaxHp { get { float s = 0; foreach (var c in Cars) s += c.MaxHp; return s; } }
        public Vector3 FrontPosition => Cars.Count > 0 ? Cars[0].transform.position : transform.position;
        public Vector3 BackPosition => Cars.Count > 0 ? Cars[Cars.Count - 1].transform.position : transform.position;
        public System.Action<TrainCar> CarDestroyed;
        public float LastDamageTime = -10f;

        readonly List<float> _offsets = new List<float>();
        RunningGear _gear;
        ParticleSystem _chimney;
        Light _headlight;
        LightBeam _beam;
        TrainTurret _turret;
        Transform _workshopDeck;
        readonly List<GameObject> _upgradeVisuals = new List<GameObject>();

        static readonly (string model, string kind, float length, float hp)[] Consist =
        {
            ("ArmoredLocomotive", "ENGINE", 13.6f, 700f),
            ("TankCar", "FUEL TENDER", 12.1f, 380f),
            ("Boxcar", "STORAGE", 12.1f, 420f),
            ("WorkshopCar", "WORKSHOP", 12.1f, 360f),
            ("TurretCar", "TURRET CAR", 12.1f, 450f),
        };

        public static Train Create(Transform parent, TrackPath path, float startDistance)
        {
            var go = new GameObject("Train");
            go.transform.SetParent(parent, false);
            I = go.AddComponent<Train>();
            I.Path = path;
            I.Distance = startDistance;
            I.Build();
            return I;
        }

        void Build()
        {
            float offset = 0;
            for (int i = 0; i < Consist.Length; i++)
            {
                var c = Consist[i];
                var carGo = new GameObject("Car_" + c.kind);
                carGo.transform.SetParent(transform, false);
                // Procedural cars face Blender +Y = Unity -Z, so yaw 180 puts the front down the track.
                var model = Art.Spawn(c.model, carGo.transform, new Vector3(0, 0.45f, 0), 180f, c.length, Art.FitAxis.Length, false, false);
                var lb = Art.LocalBounds(model);
                lb.center += model.transform.localPosition;
                var box = carGo.AddComponent<BoxCollider>();
                box.center = new Vector3(0, lb.center.y + 0.2f, 0);
                box.size = new Vector3(Mathf.Min(lb.size.x, 3.1f), lb.size.y - 0.4f, c.length - 0.6f);
                var car = carGo.AddComponent<TrainCar>();
                car.Init(c.kind, c.hp, c.length);
                Cars.Add(car);
                // offset = centre-to-centre distance from the locomotive's centre
                if (i > 0) offset += Consist[i - 1].length * 0.5f + c.length * 0.5f + 0.25f;
                _offsets.Add(Consist[0].length * 0.5f + offset);

                if (i == 0)
                {
                    _gear = new RunningGear(model.transform);
                    var chim = Art.FindDeep(model.transform, "Chimney");
                    _chimney = Fx.MakeSmoke(chim ? chim : carGo.transform, chim ? Vector3.zero : new Vector3(0, 4.3f, 4.6f), 1.2f,
                                            new Color(0.4f, 0.41f, 0.42f, 0.75f), 8f);
                    var hl = Art.FindDeep(model.transform, "Headlight");
                    var lgo = new GameObject("Headlight");
                    lgo.transform.SetParent(hl ? hl : carGo.transform, false);
                    if (!hl) lgo.transform.localPosition = new Vector3(0, 3.2f, 6.5f);
                    lgo.transform.rotation = Quaternion.LookRotation(Vector3.forward + Vector3.down * 0.25f);
                    _headlight = lgo.AddComponent<Light>();
                    _headlight.type = LightType.Spot;
                    _headlight.spotAngle = 55f;
                    _headlight.range = 30f;
                    _headlight.intensity = 6f;
                    _headlight.color = new Color(1f, 0.88f, 0.65f);
                    _headlight.shadows = LightShadows.None;
                    _beam = LightBeam.Create(lgo.transform, 12f, 5.5f, new Color(1f, 0.82f, 0.55f, 0.3f));
                    // steam leaking at both cylinders
                    for (int side = -1; side <= 1; side += 2)
                        Fx.MakeSmoke(carGo.transform, new Vector3(1.4f * side, 0.75f, 4.75f), 0.45f, new Color(0.75f, 0.76f, 0.76f, 0.3f), 3f);
                }
                if (c.model == "TurretCar")
                {
                    _turret = carGo.AddComponent<TrainTurret>();
                    _turret.Init(model.transform);
                }
                if (c.model == "WorkshopCar") _workshopDeck = carGo.transform;
            }
            Place();
            ApplyUpgradeVisuals();
        }

        void LateUpdate() => Place();

        void Place()
        {
            for (int i = 0; i < Cars.Count; i++)
            {
                Path.Evaluate(Distance - _offsets[i], out var pos, out var tan);
                Cars[i].transform.position = pos;
                Cars[i].transform.rotation = Quaternion.LookRotation(new Vector3(tan.x, 0, tan.z));
            }
        }

        void Update()
        {
            float dt = Time.deltaTime;
            Speed = Mathf.MoveTowards(Speed, TargetSpeed, (TargetSpeed > Speed ? 2.2f : 4.5f) * dt);
            Distance = Mathf.Min(Distance + Speed * dt, Path.Length);
            _gear?.Roll(Speed * dt);
            if (_chimney)
            {
                var em = _chimney.emission;
                em.rateOverTime = EngineRunning ? 14f + Speed * 2f + Pressure * 8f : 7f;
            }
            if (_headlight) _headlight.intensity = EngineRunning ? 9f : 5f;
            if (_beam) _beam.Set(EngineRunning ? 1.2f : 0.8f);
            AudioKit.SetEngine(Mathf.Clamp01(Speed / MaxSpeed + Pressure * 0.3f), EngineRunning);
        }

        public void Depart(float speed)
        {
            EngineRunning = true;
            TargetSpeed = speed;
            AudioKit.Play2D("horn", 0.9f);
        }

        public void Brake()
        {
            TargetSpeed = 0;
            AudioKit.Play2D("brake", 0.6f);
        }

        public TrainCar ClosestCar(Vector3 p, out Vector3 point)
        {
            TrainCar best = null;
            point = p;
            float bd = float.MaxValue;
            foreach (var c in Cars)
            {
                if (!c.Alive) continue;
                Vector3 cp = c.ClosestPoint(p);
                float d = (cp - p).sqrMagnitude;
                if (d < bd) { bd = d; best = c; point = cp; }
            }
            return best;
        }

        public void NotifyDamaged(TrainCar car) => LastDamageTime = Time.time;

        public void OnCarDestroyed(TrainCar car)
        {
            CarDestroyed?.Invoke(car);
            HUD.Toast(car.Kind + " DESTROYED!", new Color(1f, 0.3f, 0.2f));
        }

        public void RepairAll()
        {
            foreach (var c in Cars) c.Repair(c.MaxHp);
        }

        public void SetTurretActive(bool on) { if (_turret) _turret.Active = on; }

        /// <summary>Spot on the camera / apron side of a car (the car's local -x while it heads down the line)
        /// used for doors, refuel and repair points, so they are never hidden behind the train.</summary>
        public Vector3 SidePoint(int carIndex, float along, float side = 2.3f)
        {
            Path.Evaluate(Distance - _offsets[carIndex] + along, out var pos, out var tan);
            Vector3 right = Vector3.Cross(Vector3.up, tan).normalized;
            return pos - right * side;
        }

        // ------------------------------------------------------------------------------ visual upgrades
        /// <summary>Every upgrade changes the train's silhouette: armour plates, extra lamps, cargo, crew.</summary>
        public void ApplyUpgradeVisuals()
        {
            foreach (var g in _upgradeVisuals) if (g) Destroy(g);
            _upgradeVisuals.Clear();
            var d = SaveSystem.Data;
            var plateMat = Art.Pbr("rust", new Color(0.28f, 0.31f, 0.2f), 2f, new Vector2(2f, 1f), 0.25f, 0.4f);
            var rivetMat = Art.Solid(new Color(0.15f, 0.15f, 0.15f), 0.4f, 0.8f);
            for (int ci = 0; ci < Cars.Count; ci++)
            {
                var car = Cars[ci];
                for (int lvl = 0; lvl < d.armor; lvl++)
                {
                    foreach (float side in new[] { -1f, 1f })
                    {
                        float z = -car.Length * 0.32f + lvl * car.Length * 0.32f;
                        var plate = Art.Box("ArmorPlate", car.transform, new Vector3(side * 1.6f, 1.45f + (lvl % 2) * 0.35f, z),
                                            new Vector3(0.08f, 0.85f, car.Length * 0.28f), plateMat, 0, false);
                        _upgradeVisuals.Add(plate);
                        // rivet strip along the plate's top edge
                        _upgradeVisuals.Add(Art.Box("Rivets", car.transform, new Vector3(side * 1.65f, 1.82f + (lvl % 2) * 0.35f, z),
                                                    new Vector3(0.04f, 0.06f, car.Length * 0.27f), rivetMat, 0, false));
                    }
                }
            }
            if (d.armor >= 2 && Cars.Count > 0)
            {
                // spiked ram on the locomotive
                for (int i = 0; i < 5; i++)
                {
                    var spike = Art.Box("RamSpike", Cars[0].transform, new Vector3(-1.0f + i * 0.5f, 1.0f, Cars[0].Length * 0.5f + 0.4f),
                                        new Vector3(0.12f, 0.12f, 0.9f), rivetMat, 0, false);
                    _upgradeVisuals.Add(spike);
                }
            }
            if (d.engine >= 1 && Cars.Count > 0)
            {
                for (int i = 0; i < d.engine; i++)
                {
                    var lamp = Art.Box("ExtraLamp", Cars[0].transform, new Vector3(-0.9f + i * 0.9f, 2.6f, Cars[0].Length * 0.5f - 0.6f),
                                       new Vector3(0.25f, 0.25f, 0.2f), Art.Solid(new Color(1f, 0.9f, 0.6f), 0.8f, 0f, new Color(3f, 2.4f, 1.4f)), 0, false);
                    _upgradeVisuals.Add(lamp);
                }
            }
            if (_workshopDeck != null)
            {
                for (int i = 0; i < d.storage * 2; i++)
                {
                    var crate = Art.Spawn("PH_old_military_crate", _workshopDeck, new Vector3(0.8f, 1.25f + (i / 2) * 0.35f, -3.6f + (i % 2) * 1.0f),
                                          90f, 0.95f, Art.FitAxis.Length, false, false);
                    _upgradeVisuals.Add(crate);
                }
                if (d.survivors.Contains("mechanic"))
                {
                    var npc = Art.Spawn("Survivor", _workshopDeck, new Vector3(-0.6f, 1.25f, 1.2f), 120f, 1.75f, Art.FitAxis.Height, false, false);
                    Art.Tint(npc, new Color(0.9f, 0.65f, 0.35f));
                    var a = new CharacterAnim(npc);
                    a.Loop(1f, 0f, "Interact", "Idle_Neutral", "Idle");
                    _upgradeVisuals.Add(npc);
                }
            }
            if (_turret) _turret.Level = d.turret;
        }
    }

    /// <summary>Automatic defense turret on the turret car: tracks the nearest infected and fires bursts.</summary>
    public class TrainTurret : MonoBehaviour
    {
        public bool Active;
        public int Level = 1;
        Transform _head, _muzzle;
        float _cd;
        Zombie _target;
        float _retarget;

        public void Init(Transform model)
        {
            _head = Art.FindDeep(model, "TurretHead");
            _muzzle = Art.FindDeep(model, "Muzzle");
        }

        void Update()
        {
            if (!Active || Level <= 0 || _head == null || GameBoot.I.State != GameState.Playing) return;
            float dt = Time.deltaTime;
            _retarget -= dt;
            float range = 18f + Level * 3f;
            if (_retarget <= 0 || _target == null || !_target.Alive)
            {
                _retarget = 0.4f;
                _target = null;
                float bd = range * range;
                foreach (var z in Zombie.All)
                {
                    if (!z.Alive) continue;
                    float d = (z.transform.position - _head.position).sqrMagnitude;
                    if (d < bd) { bd = d; _target = z; }
                }
            }
            if (_target == null) return;
            Vector3 muzzle = _muzzle ? _muzzle.position : _head.position + _head.forward;
            Vector3 barrel = muzzle - _head.position;
            barrel.y = 0;
            Vector3 want = _target.AimPoint - _head.position;
            want.y = 0;
            float ang = Vector3.SignedAngle(barrel, want, Vector3.up);
            float step = Mathf.Clamp(ang, -260f * dt, 260f * dt);
            _head.Rotate(Vector3.up, step, Space.World);
            _cd -= dt;
            if (Mathf.Abs(ang) < 8f && _cd <= 0)
            {
                _cd = 1f / (3.5f + Level * 1.5f);
                Vector3 dir = (_target.AimPoint - muzzle).normalized;
                Fx.Muzzle(muzzle, dir, 0.9f);
                Fx.Tracer(muzzle, _target.AimPoint, 0.07f);
                AudioKit.Play("turret", muzzle, 0.5f);
                _target.TakeDamage(new Damage { amount = 9f + Level * 5f, point = _target.AimPoint, dir = dir, knockback = 0.3f });
            }
        }
    }
}
