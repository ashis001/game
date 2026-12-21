using UnityEngine;

namespace ZombieExpress
{
    /// <summary>
    /// Modular hitscan weapons with per-weapon damage, fire rate, magazine, reload, spread,
    /// recoil (bloom that recovers), pellets, range, switching time and crits.
    /// Upgrades from the save (damage, reload, magazine, recoil) scale the base data.
    /// </summary>
    public class WeaponSystem : MonoBehaviour
    {
        public WeaponDef Current => GameData.Weapons[_index];
        public int Index => _index;
        public int Mag => _mag[_index];
        public int MagSize(int i) => Mathf.RoundToInt(GameData.Weapons[i].magazine * (1f + 0.2f * SaveSystem.Data.wMag));
        public bool Reloading => _reloadT > 0;
        public float ReloadProgress => Reloading ? 1f - _reloadT / ReloadTime(_index) : 0f;
        public bool Switching => _switchT > 0;
        public float Bloom => _bloom;
        public Transform Muzzle => _muzzle;
        public event System.Action Fired;

        PlayerController _owner;
        int _index;
        readonly int[] _mag = new int[3];
        float _cooldown, _reloadT, _switchT, _bloom;
        bool _triggerWasDown;
        Transform _holder, _muzzle;
        readonly GameObject[] _models = new GameObject[3];
        float _kick;
        static readonly RaycastHit[] Hits = new RaycastHit[16];

        public void Init(PlayerController owner, Transform holder)
        {
            _owner = owner;
            _holder = holder;
            for (int i = 0; i < GameData.Weapons.Length; i++)
            {
                _mag[i] = MagSize(i);
                var w = GameData.Weapons[i];
                // Gun models are modelled along Blender +X (barrel); +90 yaw points the barrel down +Z.
                var m = Art.Spawn(w.model, holder, Vector3.zero, 90f, w.modelLength, Art.FitAxis.Length, false, false);
                m.transform.localPosition = new Vector3(0, 0, w.modelLength * 0.25f);
                Art.Tint(m, new Color(0.55f, 0.55f, 0.52f));
                _models[i] = m;
                m.SetActive(i == 0);
            }
            var mz = new GameObject("Muzzle").transform;
            mz.SetParent(holder, false);
            _muzzle = mz;
            PlaceMuzzle();
        }

        void PlaceMuzzle()
        {
            var w = Current;
            _muzzle.localPosition = new Vector3(0, 0.03f, w.modelLength * 0.78f);
        }

        float Damage(WeaponDef w) => w.damage * (1f + 0.12f * SaveSystem.Data.wDamage);
        float ReloadTime(int i) => GameData.Weapons[i].reload * (1f - 0.12f * SaveSystem.Data.wReload);
        float RecoilMul => 1f - 0.2f * SaveSystem.Data.wRecoil;

        public int Reserve(int i)
        {
            var w = GameData.Weapons[i];
            if (w.infiniteReserve) return 999;
            return SaveSystem.Get(Res.Ammo);
        }

        public void RefillAll()
        {
            for (int i = 0; i < _mag.Length; i++) _mag[i] = MagSize(i);
            _reloadT = 0;
        }

        public void Select(int i)
        {
            if (i == _index || i < 0 || i >= GameData.Weapons.Length || _switchT > 0) return;
            _reloadT = 0;
            _models[_index].SetActive(false);
            _index = i;
            _models[_index].SetActive(true);
            _switchT = Current.switchTime;
            PlaceMuzzle();
            AudioKit.Play("reload", transform.position, 0.5f);
            _owner.OnWeaponSwitched();
        }

        public void Next() => Select((_index + 1) % GameData.Weapons.Length);

        public void StartReload()
        {
            if (_reloadT > 0 || _mag[_index] >= MagSize(_index)) return;
            if (!Current.infiniteReserve && SaveSystem.Get(Res.Ammo) <= 0) { AudioKit.Play("empty", transform.position, 0.6f); return; }
            _reloadT = ReloadTime(_index);
            AudioKit.Play("reload", transform.position, 0.8f);
            _owner.OnReloadStarted();
        }

        public void Tick(bool trigger, bool canShoot)
        {
            float dt = Time.deltaTime;
            _cooldown -= dt;
            _bloom = Mathf.MoveTowards(_bloom, 0, dt * 3.5f);
            _kick = Mathf.MoveTowards(_kick, 0, dt * 6f);
            _holder.localPosition = new Vector3(_holder.localPosition.x, _holder.localPosition.y, 0.42f - _kick * 0.15f);
            if (_switchT > 0) { _switchT -= dt; _triggerWasDown = trigger; return; }
            if (_reloadT > 0)
            {
                _reloadT -= dt;
                if (_reloadT <= 0) FinishReload();
                _triggerWasDown = trigger;
                return;
            }
            var w = Current;
            bool pull = w.automatic ? trigger : (trigger && (!_triggerWasDown || _cooldown < -0.15f));
            _triggerWasDown = trigger;
            if (!pull || !canShoot || _cooldown > 0) return;
            if (_mag[_index] <= 0)
            {
                AudioKit.Play("empty", transform.position, 0.6f);
                _cooldown = 0.3f;
                StartReload();
                return;
            }
            Shoot(w);
            _cooldown = 1f / w.fireRate;
            if (_mag[_index] <= 0) StartReload();
        }

        void FinishReload()
        {
            int need = MagSize(_index) - _mag[_index];
            if (Current.infiniteReserve) { _mag[_index] += need; return; }
            int take = Mathf.Min(need, SaveSystem.Get(Res.Ammo));
            SaveSystem.Add(Res.Ammo, -take);
            _mag[_index] += take;
        }

        void Shoot(WeaponDef w)
        {
            _mag[_index]--;
            Vector3 origin = _muzzle.position;
            Vector3 fwd = _owner.AimDirection;
            float spread = (w.spread + _bloom * 6f) * RecoilMul * (_owner.IsMoving ? 1.25f : 1f);
            for (int p = 0; p < w.pellets; p++)
            {
                Vector3 dir = Quaternion.Euler(0, Random.Range(-spread, spread) * (w.pellets > 1 ? 1f : 0.5f), 0) * fwd;
                FireRay(w, origin, dir);
            }
            _bloom = Mathf.Min(1f, _bloom + w.recoil * RecoilMul);
            _kick = 1f;
            Fx.Muzzle(origin, fwd, w.pellets > 1 ? 1.4f : (w.id == "pistol" ? 0.7f : 1f));
            Fx.Shell(_holder.position + _holder.right * 0.1f, _holder.right);
            AudioKit.Play(w.id == "ar" ? "ar" : w.id, origin, w.id == "shotgun" ? 1f : 0.75f, 0.06f);
            Noise.Emit(origin, w.noiseRadius);
            if (CameraRig.I) CameraRig.I.AddTrauma(w.pellets > 1 ? 0.22f : 0.06f);
            Fired?.Invoke();
        }

        void FireRay(WeaponDef w, Vector3 origin, Vector3 dir)
        {
            // Rays fly flat at muzzle height; a slightly larger sphere cast keeps top-down aiming forgiving.
            float radius = SaveSystem.Data.settings.aimAssist ? 0.28f : 0.12f;
            int n = Physics.SphereCastNonAlloc(origin - dir * 0.3f, radius, dir, Hits, w.range, ~0, QueryTriggerInteraction.Ignore);
            float best = float.MaxValue;
            int bi = -1;
            for (int i = 0; i < n; i++)
            {
                var c = Hits[i].collider;
                if (c.transform.IsChildOf(_owner.transform)) continue;
                if (c.GetComponentInParent<TrainCar>() != null && Hits[i].distance < 2.5f) continue;   // shooting from the train deck
                if (Hits[i].distance < best && Hits[i].distance > 0.01f) { best = Hits[i].distance; bi = i; }
            }
            Vector3 end = origin + dir * w.range;
            if (bi >= 0)
            {
                var hit = Hits[bi];
                end = hit.point;
                var dmgTarget = hit.collider.GetComponentInParent<IDamageable>();
                if (dmgTarget != null && dmgTarget.Alive && !(dmgTarget is TrainCar) && !(dmgTarget is PlayerController))
                {
                    float falloff = Mathf.Lerp(1f, 0.55f, Mathf.InverseLerp(w.range * 0.5f, w.range, hit.distance));
                    bool crit = Random.value < w.critChance;
                    float amount = Damage(w) * falloff * (crit ? 2f : 1f) * Random.Range(0.9f, 1.1f);
                    dmgTarget.TakeDamage(new Damage
                    {
                        amount = amount, point = hit.point, dir = dir, crit = crit, source = _owner.transform,
                        knockback = w.pellets > 1 ? 1.2f : 0.35f
                    });
                }
                else
                {
                    Fx.Sparks(hit.point, hit.normal.sqrMagnitude > 0.1f ? hit.normal : -dir, 5);
                }
            }
            Fx.Tracer(origin, end, w.pellets > 1 ? 0.05f : 0.07f);
        }
    }
}
