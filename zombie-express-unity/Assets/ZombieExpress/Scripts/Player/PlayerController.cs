using System.Collections.Generic;
using UnityEngine;

namespace ZombieExpress
{
    /// <summary>
    /// The railway mechanic: twin-stick movement with acceleration, sprint + stamina, dodge roll
    /// with invulnerability, independent aiming (mouse, right stick or touch aim stick with
    /// optional aim assist), melee, contextual interaction, medkits and health.
    /// </summary>
    [RequireComponent(typeof(CharacterController))]
    public class PlayerController : MonoBehaviour, IDamageable
    {
        public float MaxHealth = 100f, Health = 100f, MaxStamina = 100f, Stamina = 100f;
        public float WalkSpeed = 5.6f, SprintSpeed = 8.2f;
        public bool Alive => Health > 0;
        public bool IsMoving => _vel.sqrMagnitude > 0.5f;
        public Vector3 AimDirection { get; private set; } = Vector3.forward;
        public WeaponSystem Weapons { get; private set; }
        public Interactable Focus { get; private set; }
        public float InteractProgress { get; private set; }
        public bool Hidden { get; private set; }
        public bool Dodging => _dodgeT > 0;

        CharacterController _cc;
        CharacterAnim _anim;
        Transform _model;
        Vector3 _vel;
        float _gravityVel;
        float _dodgeT, _meleeT, _meleeHitT = -1, _lastShot = -10, _lastHurt = -10, _hitAnimT, _stepT;
        Vector3 _dodgeDir;
        bool _wasSprinting;
        static readonly Collider[] Near = new Collider[32];

        public static PlayerController Create(Transform parent, Vector3 pos)
        {
            var go = new GameObject("Player");
            go.transform.SetParent(parent, false);
            go.transform.position = pos;
            var cc = go.AddComponent<CharacterController>();
            cc.height = 1.8f;
            cc.radius = 0.38f;
            cc.center = new Vector3(0, 0.92f, 0);
            cc.stepOffset = 0.45f;
            cc.slopeLimit = 50f;
            cc.skinWidth = 0.05f;
            var p = go.AddComponent<PlayerController>();
            p.Build();
            return p;
        }

        void Build()
        {
            _cc = GetComponent<CharacterController>();
            var m = Art.Spawn("Survivor", transform, Vector3.zero, 0f, 1.8f, Art.FitAxis.Height, false, false);
            _model = m.transform;
            Art.SetShadows(m, true);
            _anim = new CharacterAnim(m);
            _anim.Loop(1f, 0f, "Idle_Gun", "Idle");

            var holder = new GameObject("WeaponHolder").transform;
            holder.SetParent(transform, false);
            holder.localPosition = new Vector3(0.2f, 1.22f, 0.42f);
            Weapons = gameObject.AddComponent<WeaponSystem>();
            Weapons.Init(this, holder);

            // Backpack: practical survival gear on the mechanic's back.
            var pack = Art.Box("Backpack", transform, new Vector3(0, 1.25f, -0.28f), new Vector3(0.42f, 0.5f, 0.22f),
                               Art.Pbr("wood", new Color(0.35f, 0.3f, 0.2f), 0, Vector2.one, 0.1f), 0, false);
            pack.transform.SetParent(_model, true);
            var roll = Art.Box("Bedroll", transform, new Vector3(0, 1.55f, -0.3f), new Vector3(0.5f, 0.14f, 0.14f),
                               Art.Solid(new Color(0.3f, 0.32f, 0.2f)), 0, false);
            roll.transform.SetParent(_model, true);
            SetupStats();
        }

        public void SetupStats()
        {
            MaxHealth = 100f + (SaveSystem.Data.level - 1) * 5f;
            Health = MaxHealth;
            Stamina = MaxStamina;
        }

        public void Respawn(Vector3 pos)
        {
            _cc.enabled = false;
            transform.position = pos;
            _cc.enabled = true;
            Health = MaxHealth;
            Stamina = MaxStamina;
            _vel = Vector3.zero;
            _anim.ForceRestartLoop();
            _anim.Loop(1f, 0.1f, "Idle_Gun", "Idle");
            Weapons.RefillAll();
        }

        public void Teleport(Vector3 pos, float yaw)
        {
            _cc.enabled = false;
            transform.position = pos;
            transform.rotation = Quaternion.Euler(0, yaw, 0);
            AimDirection = transform.forward;
            _cc.enabled = true;
        }

        public void SetHidden(bool hidden)
        {
            Hidden = hidden;
            _model.gameObject.SetActive(!hidden);
            Weapons.Muzzle.parent.gameObject.SetActive(!hidden);
            _cc.enabled = !hidden;
        }

        void Update()
        {
            if (GameBoot.I == null || Hidden) return;
            bool playing = GameBoot.I.State == GameState.Playing;
            float dt = Time.deltaTime;
            if (!Alive) return;

            if (!playing)
            {
                _anim.Loop(1f, 0.25f, "Idle_Gun", "Idle");
                Weapons.Tick(false, false);
                return;
            }

            // ---------------------------------------------------------------- weapon / action input
            int slot = GameInput.WeaponSlotPressed;
            if (slot >= 0) Weapons.Select(slot);
            if (GameInput.Switch) Weapons.Next();
            if (GameInput.Reload) Weapons.StartReload();
            if (GameInput.Medkit) UseMedkit();
            if (GameInput.Dodge) TryDodge();
            if (GameInput.Melee) TryMelee();

            // ---------------------------------------------------------------- movement
            Vector2 mv = GameInput.Move;
            Vector3 wish = CameraRig.I.ScreenDirToWorld(mv);
            bool sprint = GameInput.Sprint && wish.sqrMagnitude > 0.1f && Stamina > 5f && !GameInput.Fire;
            float speed = sprint ? SprintSpeed : WalkSpeed;
            if (Focus != null && InteractProgress > 0) speed *= 0.2f;

            if (_dodgeT > 0)
            {
                _dodgeT -= dt;
                _vel = _dodgeDir * Mathf.Lerp(6f, 12f, _dodgeT / 0.5f);
            }
            else
            {
                Vector3 target = wish * speed;
                float accel = target.sqrMagnitude > _vel.sqrMagnitude ? 38f : 30f;
                _vel = Vector3.MoveTowards(_vel, target, accel * dt);
            }
            Stamina = Mathf.Clamp(Stamina + (sprint ? -22f : 16f) * dt, 0, MaxStamina);
            _wasSprinting = sprint;

            _gravityVel = _cc.isGrounded ? -2f : _gravityVel - 25f * dt;
            _cc.Move((_vel + Vector3.up * _gravityVel) * dt);

            // ---------------------------------------------------------------- aiming
            Vector3 aim = AimDirection;
            bool explicitAim = false;
            Vector2 stick = GameInput.TouchAim.sqrMagnitude > 0.04f ? GameInput.TouchAim : GameInput.GamepadAim;
            if (stick.sqrMagnitude > 0.04f)
            {
                aim = CameraRig.I.ScreenDirToWorld(stick).normalized;
                explicitAim = true;
            }
            else if (GameInput.HasMouse && CameraRig.I.ScreenToGround(GameInput.MouseScreen, transform.position.y + 1.2f, out var hit))
            {
                Vector3 d = hit - transform.position;
                d.y = 0;
                if (d.sqrMagnitude > 0.5f) { aim = d.normalized; explicitAim = true; }
            }
            bool firing = GameInput.Fire && _dodgeT <= 0 && _meleeT <= 0;
            if ((!explicitAim || GameInput.TouchMode) && SaveSystem.Data.settings.aimAssist && (firing || GameInput.TouchAim.sqrMagnitude > 0.04f))
            {
                var t = AutoTarget(explicitAim ? aim : (wish.sqrMagnitude > 0.05f ? wish.normalized : transform.forward), explicitAim ? 22f : 70f);
                if (t != null)
                {
                    Vector3 d = t.AimPoint - transform.position;
                    d.y = 0;
                    aim = d.normalized;
                }
            }
            else if (!explicitAim && wish.sqrMagnitude > 0.05f && Time.time - _lastShot > 0.8f)
            {
                aim = wish.normalized;
            }
            if (_dodgeT > 0) aim = _dodgeDir;
            AimDirection = Vector3.Slerp(AimDirection, aim, 1f - Mathf.Exp(-25f * dt)).normalized;
            if (AimDirection.sqrMagnitude < 0.01f) AimDirection = transform.forward;
            transform.rotation = Quaternion.LookRotation(new Vector3(AimDirection.x, 0, AimDirection.z));
            if (CameraRig.I) CameraRig.I.LookAhead = AimDirection * 2.2f + _vel * 0.25f;

            // ---------------------------------------------------------------- shooting & melee
            bool canShoot = _dodgeT <= 0 && _meleeT <= 0 && InteractProgress <= 0;
            Weapons.Tick(firing, canShoot);
            if (firing && canShoot) _lastShot = Time.time;
            if (_meleeT > 0)
            {
                _meleeT -= dt;
                if (_meleeHitT > 0 && _meleeT <= _meleeHitT) { DoMeleeHit(); _meleeHitT = -1; }
            }

            // ---------------------------------------------------------------- interaction
            UpdateInteraction(dt);

            // ---------------------------------------------------------------- regen & footsteps
            if (Time.time - _lastHurt > 6f && Health < MaxHealth) Health = Mathf.Min(MaxHealth, Health + 3f * dt);
            if (_vel.magnitude > 2f && _cc.isGrounded)
            {
                _stepT -= dt * (_vel.magnitude / 5f);
                if (_stepT <= 0) { _stepT = 0.36f; AudioKit.Play("step", transform.position, 0.25f, 0.2f); }
            }
            Animate();
        }

        void Animate()
        {
            if (_hitAnimT > 0) { _hitAnimT -= Time.deltaTime; return; }
            if (_dodgeT > 0 || _meleeT > 0) return;
            if (Focus != null && InteractProgress > 0) { _anim.Loop(1f, 0.15f, "Interact", "Idle_Neutral"); return; }
            float spd = _vel.magnitude;
            bool shooting = Time.time - _lastShot < 0.35f;
            bool aiming = Time.time - _lastShot < 1.2f;
            if (spd > 0.6f)
            {
                Vector3 local = transform.InverseTransformDirection(_vel.normalized);
                float animSpeed = Mathf.Clamp(spd / 5.6f, 0.6f, 1.5f);
                if (shooting || aiming)
                {
                    if (local.z < -0.5f) _anim.Loop(animSpeed, 0.15f, "Run_Back", "Run_Shoot", "Run");
                    else if (local.x > 0.6f) _anim.Loop(animSpeed, 0.15f, "Run_Right", "Run_Shoot", "Run");
                    else if (local.x < -0.6f) _anim.Loop(animSpeed, 0.15f, "Run_Left", "Run_Shoot", "Run");
                    else _anim.Loop(animSpeed, 0.15f, "Run_Shoot", "Run");
                }
                else _anim.Loop(animSpeed, 0.15f, "Run", "Walk");
            }
            else
            {
                if (shooting) _anim.Loop(1.6f, 0.08f, "Idle_Gun_Shoot", "Gun_Shoot", "Idle_Gun");
                else if (aiming) _anim.Loop(1f, 0.2f, "Idle_Gun_Pointing", "Idle_Gun");
                else _anim.Loop(1f, 0.3f, "Idle_Gun", "Idle");
            }
        }

        Zombie AutoTarget(Vector3 dir, float coneDeg)
        {
            Zombie best = null;
            float bestScore = float.MaxValue;
            foreach (var z in Zombie.All)
            {
                if (!z.Alive) continue;
                Vector3 d = z.transform.position - transform.position;
                d.y = 0;
                float dist = d.magnitude;
                if (dist > 20f) continue;
                float ang = Vector3.Angle(dir, d);
                if (ang > coneDeg) continue;
                float score = dist + ang * 0.15f;
                if (score < bestScore) { bestScore = score; best = z; }
            }
            return best;
        }

        void TryDodge()
        {
            if (_dodgeT > 0 || Stamina < 22f) return;
            Vector3 wish = CameraRig.I.ScreenDirToWorld(GameInput.Move);
            _dodgeDir = wish.sqrMagnitude > 0.05f ? wish.normalized : transform.forward;
            _dodgeT = 0.5f;
            Stamina -= 22f;
            InteractProgress = 0;
            _anim.Once(1.5f, 0.05f, false, "Roll");
            AudioKit.Play("melee", transform.position, 0.4f);
            Fx.Dust(transform.position, 0.6f);
        }

        void TryMelee()
        {
            if (_meleeT > 0 || _dodgeT > 0) return;
            _meleeT = 0.5f;
            _meleeHitT = 0.32f;
            _anim.Once(1.6f, 0.05f, false, "Sword_Slash", "Punch_Right", "Kick_Right");
            AudioKit.Play("melee", transform.position, 0.8f);
        }

        void DoMeleeHit()
        {
            int n = Physics.OverlapSphereNonAlloc(transform.position + transform.forward * 1.2f + Vector3.up, 1.4f, Near, ~0,
                                                  QueryTriggerInteraction.Ignore);
            var done = new HashSet<Zombie>();
            bool any = false;
            for (int i = 0; i < n; i++)
            {
                var z = Near[i].GetComponentInParent<Zombie>();
                if (z == null || !z.Alive || done.Contains(z)) continue;
                done.Add(z);
                any = true;
                z.TakeDamage(new Damage
                {
                    amount = 38f * (1f + 0.1f * SaveSystem.Data.wDamage), point = z.transform.position + Vector3.up * 1.2f,
                    dir = transform.forward, melee = true, knockback = 5f, source = transform
                });
            }
            if (any)
            {
                AudioKit.Play("hit", transform.position, 1f);
                CameraRig.I.AddTrauma(0.25f);
                CameraRig.HitStop(0.05f);
            }
        }

        public void UseMedkit()
        {
            if (SaveSystem.Data.medkits <= 0 || Health >= MaxHealth) return;
            SaveSystem.Data.medkits--;
            Health = Mathf.Min(MaxHealth, Health + 55f);
            AudioKit.Play("pickup", transform.position, 0.8f);
            Fx.Glow(transform.position + Vector3.up, new Color(0.4f, 1f, 0.5f, 0.8f), 2f, 0.6f);
            HUD.Toast("+55 HEALTH", new Color(0.5f, 1f, 0.6f));
        }

        void UpdateInteraction(float dt)
        {
            Interactable best = null;
            float bestD = float.MaxValue;
            foreach (var it in Interactable.All)
            {
                if (!it.isActiveAndEnabled || !it.CanInteract(this)) continue;
                float d = Vector3.Distance(transform.position, it.InteractPoint);
                if (d < it.Radius && d < bestD) { bestD = d; best = it; }
            }
            if (best != Focus) InteractProgress = 0;
            Focus = best;
            if (Focus == null) return;
            bool held = GameInput.InteractHeld;
            bool tapped = GameInput.Interact;
            if (Focus.HoldTime <= 0f)
            {
                if (tapped) { Focus.Interact(this); InteractProgress = 0; }
                return;
            }
            if (held || tapped)
            {
                if (InteractProgress <= 0) Focus.OnHoldStart(this);
                InteractProgress += dt / (Focus.HoldTime * Focus.HoldSpeedMultiplier(this));
                if (InteractProgress >= 1f)
                {
                    InteractProgress = 0;
                    Focus.Interact(this);
                }
            }
            else InteractProgress = Mathf.MoveTowards(InteractProgress, 0, dt * 2f);
        }

        public void OnWeaponSwitched() { }
        public void OnReloadStarted() { }

        public void TakeDamage(Damage d)
        {
            if (!Alive || _dodgeT > 0.05f || Hidden) return;
            Health -= d.amount;
            _lastHurt = Time.time;
            InteractProgress = 0;
            CameraRig.I.AddTrauma(Mathf.Clamp(d.amount / 40f, 0.15f, 0.6f));
            CameraRig.I.HurtFlash();
            AudioKit.Play("hurt", transform.position, 0.9f);
            GameInput.Vibrate();
            if (d.knockback > 0) _vel += new Vector3(d.dir.x, 0, d.dir.z).normalized * d.knockback;
            if (Health <= 0)
            {
                Health = 0;
                _anim.Once(1f, 0.1f, true, "Death");
                GameBoot.I.OnPlayerDied();
            }
            else if (d.amount > 15f)
            {
                _hitAnimT = 0.3f;
                _anim.Once(1.6f, 0.05f, false, "HitRecieve", "HitRecieve_2");
            }
        }
    }
}
