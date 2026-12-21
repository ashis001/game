using System.Collections.Generic;
using UnityEngine;
using UnityEngine.AI;

namespace ZombieExpress
{
    public enum ZState { Idle, Wander, Investigate, Chase, Attack, Stagger, Scream, Dead }

    /// <summary>
    /// Zombie AI: state machine (idle, wander, investigate noise, chase, attack, stagger, death)
    /// on a NavMeshAgent. Type-specific behaviour: runner charge, brute telegraphed ground slam,
    /// spitter ranged acid, exploder fuse + area blast, screamer alarm that pulls the horde.
    /// Targets the player, or the nearest train car during defense waves.
    /// </summary>
    [RequireComponent(typeof(NavMeshAgent))]
    public class Zombie : MonoBehaviour, IDamageable
    {
        public static readonly List<Zombie> All = new List<Zombie>();
        public ZombieDef Def;
        public float Hp, MaxHp;
        public ZState State;
        public bool HordeMember;   // spawned by a wave: goes for the train
        public bool Alive => State != ZState.Dead;
        public Vector3 AimPoint => transform.position + Vector3.up * Def.height * 0.6f;

        NavMeshAgent _agent;
        CharacterAnim _anim;
        Transform _model;
        Renderer[] _renderers;
        MaterialPropertyBlock _mpb;
        float _difficulty = 1f;
        float _think, _stateT, _attackCd, _flashT, _growlT, _deathT;
        bool _alerted, _hasScreamed, _attackLanded;
        Vector3 _home, _investigate, _knock;
        Component _target;            // PlayerController or TrainCar
        Vector3 _targetPoint;
        Light _glowLight;
        static readonly Collider[] Buf = new Collider[16];

        public static Zombie Create(ZombieDef def, Vector3 pos, Transform parent, float difficulty, bool horde)
        {
            var go = new GameObject("Zombie_" + def.label);
            go.transform.SetParent(parent, false);
            go.transform.position = pos;
            go.transform.rotation = Quaternion.Euler(0, Random.Range(0, 360f), 0);
            var agent = go.AddComponent<NavMeshAgent>();
            agent.radius = 0.38f * def.girth;
            agent.height = def.height;
            agent.speed = def.speed;
            agent.acceleration = 14f;
            agent.angularSpeed = 420f;
            agent.stoppingDistance = Mathf.Min(def.attackRange * 0.8f, 1.2f);
            agent.obstacleAvoidanceType = ObstacleAvoidanceType.LowQualityObstacleAvoidance;
            agent.avoidancePriority = Random.Range(30, 70);
            agent.autoBraking = false;
            var col = go.AddComponent<CapsuleCollider>();
            col.radius = 0.42f * def.girth;
            col.height = def.height;
            col.center = new Vector3(0, def.height * 0.5f, 0);
            var rb = go.AddComponent<Rigidbody>();
            rb.isKinematic = true;
            rb.useGravity = false;
            var z = go.AddComponent<Zombie>();
            z.Def = def;
            z._difficulty = difficulty;
            z.HordeMember = horde;
            z.Build();
            return z;
        }

        void Build()
        {
            _agent = GetComponent<NavMeshAgent>();
            MaxHp = Hp = Def.hp * (0.8f + 0.2f * _difficulty) * (HordeMember ? 1f : 1f);
            string body = Def.model;
            if (Def.variants != null && Def.variants.Length > 0)
            {
                int pick = Random.Range(0, Def.variants.Length + 1);
                if (pick > 0) body = Def.variants[pick - 1];
            }
            // nobody in the crowd is quite the same size
            var m = Art.Spawn(body, transform, Vector3.zero, 0, Def.height * Random.Range(0.94f, 1.04f), Art.FitAxis.Height, false, false);
            _model = m.transform;
            if (Def.bulk != 1f)
                _model.localScale = new Vector3(Def.bulk, 1f, Def.bulk);
            if (Def.tint != Color.white) Art.Tint(m, Def.tint);
            _renderers = m.GetComponentsInChildren<Renderer>();
            foreach (var r in _renderers)
            {
                r.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.On;
                foreach (var mat in r.materials) mat.EnableKeyword("_EMISSION");
            }
            _mpb = new MaterialPropertyBlock();
            _anim = new CharacterAnim(m);
            _anim.Loop(Random.Range(0.85f, 1.1f), 0f, "Idle", "ZombieIdle");
            Decorate();
            _home = transform.position;
            State = ZState.Idle;
            _stateT = Random.Range(1f, 4f);
            _growlT = Random.Range(2f, 8f);
        }

        /// <summary>Light cast by the boils of spitters and exploders (the boils are part of their models), and the brute's club.</summary>
        void Decorate()
        {
            if (Def.type == ZType.Spitter || Def.type == ZType.Exploder)
            {
                Color c = Def.type == ZType.Spitter ? new Color(0.6f, 1f, 0.2f) : new Color(1f, 0.75f, 0.15f);
                var lg = new GameObject("glow");
                lg.transform.SetParent(transform, false);
                lg.transform.localPosition = new Vector3(0, Def.height * 0.65f, 0.2f);
                _glowLight = lg.AddComponent<Light>();
                _glowLight.type = LightType.Point;
                _glowLight.color = c;
                _glowLight.range = Def.type == ZType.Exploder ? 4.5f : 3f;
                _glowLight.intensity = 1.6f;
                _glowLight.shadows = LightShadows.None;
            }
            if (Def.type == ZType.Brute)
            {
                // rusted rebar club carried by the brute
                var club = Art.Box("club", _model, new Vector3(0.55f, Def.height * 0.42f, 0.25f), new Vector3(0.09f, 1.3f, 0.09f),
                                   Art.Solid(new Color(0.3f, 0.18f, 0.1f), 0.3f, 0.6f), 0, false);
                club.transform.localRotation = Quaternion.Euler(25, 0, -15);
                // the model is still in its rest pose here: lay the club across the palm, then let the hand carry it
                Transform hand = null, finger = null;
                foreach (var t in _model.GetComponentsInChildren<Transform>())
                {
                    if (t.name.EndsWith("RightHand")) hand = t;
                    else if (t.name.EndsWith("RightHandMiddle1")) finger = t;
                }
                if (hand != null)
                {
                    Vector3 palm = finger != null ? Vector3.Lerp(hand.position, finger.position, 0.8f) : hand.position;
                    club.transform.rotation = _model.rotation * Quaternion.Euler(80, 0, 0);
                    club.transform.position = palm + _model.forward * 0.45f;
                    club.transform.SetParent(hand, true);
                }
            }
        }

        void OnEnable()
        {
            All.Add(this);
            Noise.Emitted += OnNoise;
        }

        void OnDisable()
        {
            All.Remove(this);
            Noise.Emitted -= OnNoise;
        }

        void OnNoise(Vector3 pos, float radius)
        {
            if (!Alive || State == ZState.Chase || State == ZState.Attack || State == ZState.Scream) return;
            if ((pos - transform.position).sqrMagnitude > radius * radius) return;
            _investigate = pos + Random.insideUnitSphere * 3f;
            _investigate.y = 0;
            SetState(ZState.Investigate, 10f);
        }

        /// <summary>Screamer alarm or wave spawn: everyone in range goes straight for the player / train.</summary>
        public void Alert()
        {
            if (!Alive) return;
            _alerted = true;
            if (State != ZState.Attack && State != ZState.Stagger) SetState(ZState.Chase, 0);
        }

        void SetState(ZState s, float t)
        {
            State = s;
            _stateT = t;
            _attackLanded = false;
        }

        PlayerController Player => GameBoot.I != null ? GameBoot.I.Player : null;

        void Update()
        {
            if (GameBoot.I == null || GameBoot.I.State == GameState.Paused) return;
            float dt = Time.deltaTime;
            if (_flashT > 0)
            {
                _flashT -= dt;
                _mpb.SetColor("_EmissionColor", Color.white * Mathf.Clamp01(_flashT / 0.08f) * 0.8f);
                foreach (var r in _renderers) if (r) r.SetPropertyBlock(_mpb);
                if (_flashT <= 0) foreach (var r in _renderers) if (r) r.SetPropertyBlock(null);
            }
            if (State == ZState.Dead) { UpdateDead(dt); return; }
            if (!_agent.isOnNavMesh) return;

            _knock = Vector3.MoveTowards(_knock, Vector3.zero, dt * 18f);
            if (_knock.sqrMagnitude > 0.01f) _agent.Move(_knock * dt);

            _think -= dt;
            if (_think <= 0)
            {
                _think = Random.Range(0.2f, 0.32f);
                Think();
            }
            _stateT -= dt;
            _attackCd -= dt;

            switch (State)
            {
                case ZState.Idle:
                    _agent.isStopped = true;
                    _anim.Loop(1f, 0.3f, "Idle", "ZombieIdle");
                    if (_stateT <= 0) PickWander();
                    break;
                case ZState.Wander:
                case ZState.Investigate:
                    _agent.isStopped = false;
                    _agent.speed = Def.wanderSpeed * (State == ZState.Investigate ? 1.6f : 1f);
                    WalkAnim();
                    if (_stateT <= 0 || (!_agent.pathPending && _agent.remainingDistance < 1f))
                        SetState(ZState.Idle, Random.Range(1.5f, 4f));
                    break;
                case ZState.Chase:
                    _agent.isStopped = false;
                    _agent.speed = Def.speed * (0.9f + 0.1f * _difficulty);
                    WalkAnim();
                    TryAttack();
                    break;
                case ZState.Attack:
                    _agent.isStopped = true;
                    FaceTarget(dt);
                    UpdateAttack();
                    break;
                case ZState.Stagger:
                    _agent.isStopped = true;
                    if (_stateT <= 0) SetState(ZState.Chase, 0);
                    break;
                case ZState.Scream:
                    _agent.isStopped = true;
                    if (_stateT <= 0) SetState(ZState.Chase, 0);
                    break;
            }

            _growlT -= dt;
            if (_growlT <= 0)
            {
                _growlT = Random.Range(4f, 10f);
                string g = Def.type == ZType.Brute ? "growl2" : (Random.value < 0.5f ? "growl1" : "growl3");
                AudioKit.Play(g, transform.position, Def.type == ZType.Brute ? 0.9f : 0.45f, 0.15f);
            }
            if (_glowLight) _glowLight.intensity = 1.4f + Mathf.Sin(Time.time * (Def.type == ZType.Exploder ? 9f : 3f)) * 0.5f;
        }

        void WalkAnim()
        {
            float v = _agent.velocity.magnitude;
            if (v < 0.15f) { _anim.Loop(1f, 0.25f, "Idle", "ZombieIdle"); return; }
            bool fast = v > 2.6f;
            if (fast) _anim.Loop(Mathf.Clamp(v / 4.5f, 0.7f, 1.6f), 0.2f, "Run", "ZombieRun", "Running_Crawl", "Walk");
            // natural pace of the clips at this height: Walk 0.35 m/s, Walk2 0.56 m/s
            else if (v > 1.25f) _anim.Loop(Mathf.Clamp(v / 0.65f, 1.4f, 2.6f), 0.25f, "Walk2", "Walk");
            else _anim.Loop(Mathf.Clamp(v / 0.4f, 0.8f, 2f), 0.25f, "Walk", "Walk2");
        }

        void PickWander()
        {
            Vector3 p = _home + new Vector3(Random.Range(-7f, 7f), 0, Random.Range(-7f, 7f));
            if (NavMesh.SamplePosition(p, out var hit, 3f, NavMesh.AllAreas))
            {
                _agent.SetDestination(hit.position);
                SetState(ZState.Wander, 8f);
            }
            else SetState(ZState.Idle, 2f);
        }

        void Think()
        {
            var p = Player;
            bool playerOk = p != null && p.Alive && !p.Hidden;
            float pd = playerOk ? Vector3.Distance(p.transform.position, transform.position) : 999f;

            // choose target
            _target = null;
            if (HordeMember && Train.I != null)
            {
                var car = Train.I.ClosestCar(transform.position, out var cp);
                float cd = car != null ? Vector3.Distance(cp, transform.position) : 999f;
                if (playerOk && (pd < 7f || pd < cd * 0.6f)) { _target = p; _targetPoint = p.transform.position; }
                else if (car != null) { _target = car; _targetPoint = cp; }
            }
            else if (playerOk && (_alerted || State == ZState.Chase || State == ZState.Attack || CanSee(p, pd)))
            {
                _target = p;
                _targetPoint = p.transform.position;
            }

            if (_target != null && (State == ZState.Idle || State == ZState.Wander || State == ZState.Investigate))
            {
                if (Def.type == ZType.Screamer && !_hasScreamed && _target is PlayerController) { DoScream(); return; }
                SetState(ZState.Chase, 0);
                AudioKit.Play("growl1", transform.position, 0.6f, 0.2f);
            }
            if (State == ZState.Chase)
            {
                if (_target == null) { SetState(ZState.Investigate, 6f); _investigate = transform.position; return; }
                Vector3 dest = _targetPoint;
                if (Def.type == ZType.Spitter)
                {
                    // keep a firing distance
                    Vector3 away = transform.position - _targetPoint;
                    away.y = 0;
                    float d = away.magnitude;
                    if (d < 6f) dest = _targetPoint + away.normalized * 8.5f;
                    else if (d < Def.attackRange * 0.9f) dest = transform.position;
                }
                else if (_target is TrainCar)
                {
                    // spread out along the car instead of stacking on one point
                    dest = _targetPoint + (transform.position - _targetPoint).normalized * 0.8f;
                }
                if (NavMesh.SamplePosition(dest, out var hit, 3f, NavMesh.AllAreas)) _agent.SetDestination(hit.position);
            }
            else if (State == ZState.Investigate && _agent.isOnNavMesh)
            {
                if (NavMesh.SamplePosition(_investigate, out var hit, 4f, NavMesh.AllAreas)) _agent.SetDestination(hit.position);
            }
        }

        bool CanSee(PlayerController p, float dist)
        {
            float range = 13f * (GameBoot.I.Night ? 0.75f : 1f);
            if (dist > range) return false;
            if (dist < 4f) return true;
            Vector3 from = transform.position + Vector3.up * 1.5f;
            Vector3 to = p.transform.position + Vector3.up * 1.2f;
            if (Physics.Linecast(from, to, out var hit, ~0, QueryTriggerInteraction.Ignore))
                return hit.collider.GetComponentInParent<PlayerController>() != null || hit.collider.GetComponentInParent<Zombie>() != null;
            return true;
        }

        float TargetDistance()
        {
            if (_target == null) return 999f;
            if (_target is TrainCar car)
            {
                Vector3 cp = car.ClosestPoint(transform.position);
                cp.y = transform.position.y;
                return Vector3.Distance(cp, transform.position);
            }
            return Vector3.Distance(_target.transform.position, transform.position);
        }

        void TryAttack()
        {
            if (_target == null || _attackCd > 0) return;
            float d = TargetDistance();
            if (Def.type == ZType.Spitter)
            {
                if (d < Def.attackRange && d > 3f && _target is PlayerController pc && CanSee(pc, d * 0.5f)) BeginAttack(1.0f);
                else if (d < Def.attackRange && _target is TrainCar) BeginAttack(1.0f);
                return;
            }
            if (d <= Def.attackRange) BeginAttack(Def.type == ZType.Brute ? 1.0f : (Def.type == ZType.Exploder ? 0.75f : 0.55f));
        }

        void BeginAttack(float windup)
        {
            SetState(ZState.Attack, windup + 0.45f);
            _attackCd = Def.attackCooldown / Mathf.Lerp(1f, 1.25f, _difficulty - 1f);
            switch (Def.type)
            {
                case ZType.Brute:
                    _anim.Once(0.8f, 0.1f, false, "Attack", "Headbutt", "ZombieBite");
                    Fx.Telegraph(transform.position + transform.forward * 1.6f, 3f, windup, new Color(1f, 0.15f, 0.1f, 0.8f));
                    AudioKit.Play("growl2", transform.position, 1f);
                    if (CameraRig.I) CameraRig.I.Emphasis(0.6f);
                    break;
                case ZType.Exploder:
                    _anim.Once(1f, 0.1f, false, "Scream", "Attack");
                    Fx.Telegraph(transform.position, 3.8f, windup, new Color(1f, 0.6f, 0.1f, 0.8f));
                    break;
                case ZType.Spitter:
                    _anim.Once(1f, 0.1f, false, "ZombieBite", "Attack", "Scream");
                    break;
                default:
                    _anim.Once(1.3f, 0.08f, false, "Attack", "ZombieBite", "Headbutt");
                    break;
            }
            _deathT = windup;   // reuse as windup timer
        }

        void UpdateAttack()
        {
            _deathT -= Time.deltaTime;
            if (!_attackLanded && _deathT <= 0)
            {
                _attackLanded = true;
                LandAttack();
            }
            if (_stateT <= 0)
            {
                _anim.ForceRestartLoop();
                SetState(ZState.Chase, 0);
            }
        }

        void LandAttack()
        {
            float dmg = Def.damage * (0.85f + 0.15f * _difficulty);
            switch (Def.type)
            {
                case ZType.Brute:
                {
                    Vector3 c = transform.position + transform.forward * 1.6f;
                    Fx.Dust(c, 2f);
                    Fx.Decal(c, 3f, new Color(0.1f, 0.09f, 0.08f, 0.6f));
                    AudioKit.Play("slam", c, 1f);
                    CameraRig.I.AddTrauma(0.5f);
                    int n = Physics.OverlapSphereNonAlloc(c, 3f, Buf, ~0, QueryTriggerInteraction.Ignore);
                    var hitSet = new HashSet<IDamageable>();
                    for (int i = 0; i < n; i++)
                    {
                        var d = Buf[i].GetComponentInParent<IDamageable>();
                        if (d == null || d is Zombie || hitSet.Contains(d)) continue;
                        hitSet.Add(d);
                        d.TakeDamage(new Damage { amount = dmg, dir = transform.forward, knockback = 9f, source = transform,
                                                  point = c });
                    }
                    break;
                }
                case ZType.Exploder:
                    Die(new Damage { dir = transform.forward }, false);
                    break;
                case ZType.Spitter:
                {
                    Vector3 target = _target != null ? (_target is TrainCar car ? car.ClosestPoint(transform.position) : _target.transform.position) : transform.position + transform.forward * 8f;
                    if (_target is PlayerController pc) target += new Vector3(pc.GetComponent<CharacterController>().velocity.x, 0, pc.GetComponent<CharacterController>().velocity.z) * 0.6f;
                    AcidBlob.Launch(transform.position + Vector3.up * Def.height * 0.8f + transform.forward * 0.4f, target, dmg, transform.parent);
                    AudioKit.Play("spit", transform.position, 0.9f);
                    break;
                }
                default:
                    if (_target != null && TargetDistance() <= Def.attackRange + 0.6f)
                    {
                        float mul = _target is TrainCar ? 1.6f : 1f;
                        ((IDamageable)_target).TakeDamage(new Damage { amount = dmg * mul, dir = transform.forward, knockback = 2f,
                                                                       source = transform, point = _targetPoint });
                        AudioKit.Play("hit", transform.position, 0.6f);
                    }
                    break;
            }
        }

        void DoScream()
        {
            _hasScreamed = true;
            SetState(ZState.Scream, 1.4f);
            _anim.Once(1f, 0.1f, false, "Scream", "Idle");
            AudioKit.Play("scream", transform.position, 1f, 0.05f);
            HUD.Toast("A SCREAMER ALERTED THE HORDE!", new Color(1f, 0.4f, 0.3f));
            foreach (var z in All) if (z != this && (z.transform.position - transform.position).sqrMagnitude < 36f * 36f) z.Alert();
            ZombieDirector.I?.ScreamerReinforcements(transform.position);
            Fx.Telegraph(transform.position, 6f, 0.8f, new Color(0.6f, 0.7f, 1f, 0.6f));
        }

        void FaceTarget(float dt)
        {
            if (_target == null) return;
            Vector3 to = (_target is TrainCar car ? car.ClosestPoint(transform.position) : _target.transform.position) - transform.position;
            to.y = 0;
            if (to.sqrMagnitude < 0.01f) return;
            transform.rotation = Quaternion.RotateTowards(transform.rotation, Quaternion.LookRotation(to), 540f * dt);
        }

        public void TakeDamage(Damage d)
        {
            if (!Alive) return;
            Hp -= d.amount;
            _flashT = 0.08f;
            Fx.Gunk(d.point, d.dir, d.crit ? 10 : 5, d.crit);
            HUD.DamageNumber(d.point + Vector3.up * 0.3f, d.amount, d.crit);
            AudioKit.Play(d.crit ? "crit" : "hit", d.point, 0.55f, 0.15f);
            if (d.crit) CameraRig.HitStop(0.03f);
            _alerted = true;
            if (d.source != null && d.source.GetComponent<PlayerController>() != null && !(_target is PlayerController) &&
                Vector3.Distance(d.source.position, transform.position) < 12f)
                _target = d.source.GetComponent<PlayerController>();
            if (Hp <= 0) { Die(d, true); return; }
            float resist = Def.type == ZType.Brute ? 0.25f : 1f;
            _knock += new Vector3(d.dir.x, 0, d.dir.z).normalized * d.knockback * resist;
            bool stagger = d.melee || d.explosive || d.amount > MaxHp * 0.3f;
            if (stagger && Def.type != ZType.Brute && State != ZState.Attack)
            {
                SetState(ZState.Stagger, 0.35f);
                _anim.Once(1.4f, 0.05f, false, "Hit_reaction", "HitReact", "ZombieIdle");
            }
            else if (State == ZState.Idle || State == ZState.Wander || State == ZState.Investigate) SetState(ZState.Chase, 0);
        }

        void Die(Damage d, bool killedByPlayer)
        {
            if (State == ZState.Dead) return;
            State = ZState.Dead;
            _deathT = 0;
            if (_agent.isOnNavMesh) _agent.isStopped = true;
            _agent.enabled = false;
            GetComponent<Collider>().enabled = false;
            if (_glowLight) _glowLight.enabled = false;
            float len = _anim.Once(1f, 0.1f, true, "Die", "Die2", "Death");
            _proceduralFall = len <= 0f;
            _fallDir = new Vector3(d.dir.x, 0, d.dir.z).normalized;
            if (_fallDir.sqrMagnitude < 0.1f) _fallDir = -transform.forward;
            AudioKit.Play("zdeath", transform.position, 0.6f, 0.15f);
            Fx.Gunk(transform.position + Vector3.up * Def.height * 0.6f, d.dir, 12);
            Fx.Decal(transform.position, 1.2f, new Color(0.12f, 0.16f, 0.06f, 0.75f));
            if (Def.type == ZType.Exploder)
            {
                CombatUtil.Explode(transform.position + Vector3.up, 3.8f, Def.damage, transform, true, true);
                foreach (var r in _renderers) if (r) r.enabled = false;
                _deathT = 3f;
            }
            if (killedByPlayer || d.explosive)
            {
                ZombieDirector.I?.OnZombieKilled(this);
                int scrap = Random.Range(Def.scrapDrop / 2, Def.scrapDrop + 1);
                if (scrap > 0) Pickup.Drop(Res.Scrap, scrap, transform.position, transform.parent);
                if (Random.value < 0.35f) Pickup.Drop(Res.Ammo, Random.Range(8, 16), transform.position, transform.parent);
                if (Def.type == ZType.Brute) Pickup.Drop(Res.Parts, 1, transform.position, transform.parent);
                if (Random.value < 0.08f) Pickup.Drop(Res.Medicine, 1, transform.position, transform.parent);
                if (SaveSystem.AddXp(Def.xp)) HUD.LevelUp();
                SaveSystem.Data.totalKills++;
                MissionDirector.Kills++;
            }
            All.Remove(this);
        }

        bool _proceduralFall;
        Vector3 _fallDir;

        void UpdateDead(float dt)
        {
            _deathT += dt;
            if (_proceduralFall && _deathT < 0.5f)
            {
                float k = Mathf.SmoothStep(0, 1, _deathT / 0.45f);
                Vector3 axis = Vector3.Cross(Vector3.up, _fallDir);
                _model.localRotation = Quaternion.AngleAxis(85f * k, transform.InverseTransformDirection(axis));
            }
            if (_deathT > 4f) transform.position += Vector3.down * dt * 0.4f;
            if (_deathT > 6.5f) Destroy(gameObject);
        }
    }
}
