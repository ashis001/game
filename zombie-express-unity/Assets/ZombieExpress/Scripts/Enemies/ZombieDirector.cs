using System.Collections.Generic;
using UnityEngine;
using UnityEngine.AI;

namespace ZombieExpress
{
    /// <summary>
    /// Enemy population manager. Places patrol groups when the level loads, trickles in
    /// ambient infected while exploring (never above the mobile cap) and runs the train
    /// defense waves with directional attack patterns (ends of the train, sides, from behind).
    /// </summary>
    public class ZombieDirector : MonoBehaviour
    {
        public static ZombieDirector I;
        public int MaxAlive = 22;
        public float Difficulty = 1f;
        public bool AmbientSpawning = true;
        public int Wave { get; private set; }
        public int WaveCount { get; private set; } = 3;
        public bool WaveActive { get; private set; }
        public int WaveRemaining => _queue.Count + CountHorde();
        public event System.Action<int> WaveCleared;

        readonly List<Vector3> _edgeSpawns = new List<Vector3>();
        readonly Queue<ZType> _queue = new Queue<ZType>();
        float _ambientT = 12f, _spawnT;
        Transform _root;

        public static ZombieDirector Create(Transform parent)
        {
            var go = new GameObject("ZombieDirector");
            go.transform.SetParent(parent, false);
            I = go.AddComponent<ZombieDirector>();
            I._root = new GameObject("Zombies").transform;
            I._root.SetParent(parent, false);
            return I;
        }

        public void AddEdgeSpawn(Vector3 p) => _edgeSpawns.Add(p);

        public Zombie Spawn(ZType type, Vector3 pos, bool horde)
        {
            if (!NavMesh.SamplePosition(pos, out var hit, 6f, NavMesh.AllAreas)) return null;
            var z = Zombie.Create(GameData.Zombie(type), hit.position, _root, Difficulty, horde);
            if (horde) z.Alert();
            return z;
        }

        /// <summary>Patrol group around a point: a few walkers that wander and react to noise.</summary>
        public void SpawnGroup(Vector3 center, int count, params ZType[] extra)
        {
            for (int i = 0; i < count; i++)
                Spawn(Random.value < 0.15f * Difficulty ? ZType.Runner : ZType.Walker, center + RandomFlat(4f), false);
            foreach (var t in extra) Spawn(t, center + RandomFlat(3f), false);
        }

        static Vector3 RandomFlat(float r)
        {
            var v = Random.insideUnitCircle * r;
            return new Vector3(v.x, 0, v.y);
        }

        int CountHorde()
        {
            int n = 0;
            foreach (var z in Zombie.All) if (z.HordeMember && z.Alive) n++;
            return n;
        }

        // ------------------------------------------------------------------------------- waves
        public void StartWave(int wave, int waveCount)
        {
            Wave = wave;
            WaveCount = waveCount;
            WaveActive = true;
            _queue.Clear();
            float d = Difficulty;
            int walkers = Mathf.RoundToInt((7 + wave * 4) * d);
            int runners = Mathf.RoundToInt((1 + wave * 2) * d);
            var list = new List<ZType>();
            for (int i = 0; i < walkers; i++) list.Add(ZType.Walker);
            for (int i = 0; i < runners; i++) list.Add(ZType.Runner);
            if (wave >= 2) { list.Add(ZType.Spitter); list.Add(ZType.Exploder); }
            if (wave >= 2 && d > 1.3f) list.Add(ZType.Spitter);
            if (wave >= 3) { list.Add(ZType.Brute); list.Add(ZType.Exploder); list.Add(ZType.Screamer); }
            if (wave >= 3 && d > 1.6f) list.Add(ZType.Brute);
            // shuffle but keep the big threats in the second half of the wave
            for (int i = 0; i < list.Count; i++)
            {
                int j = Random.Range(i, list.Count);
                (list[i], list[j]) = (list[j], list[i]);
            }
            var keyed = new List<KeyValuePair<float, ZType>>();
            foreach (var t in list) keyed.Add(new KeyValuePair<float, ZType>(Weight(t) + Random.value, t));
            keyed.Sort((a, b) => a.Key.CompareTo(b.Key));
            foreach (var kv in keyed) _queue.Enqueue(kv.Value);
            _spawnT = 1.5f;
            AudioKit.SetIntensity(1f);
        }

        static float Weight(ZType t) => t == ZType.Brute ? 2.2f : (t == ZType.Exploder || t == ZType.Spitter || t == ZType.Screamer) ? 1.1f : 0f;

        public void StopAll()
        {
            WaveActive = false;
            _queue.Clear();
            AmbientSpawning = false;
        }

        public void ScreamerReinforcements(Vector3 near)
        {
            int n = Mathf.RoundToInt(3 * Difficulty);
            for (int i = 0; i < n && Zombie.All.Count < MaxAlive + 4; i++)
            {
                var p = FarSpawn(near, 14f);
                var z = Spawn(Random.value < 0.4f ? ZType.Runner : ZType.Walker, p, false);
                if (z) z.Alert();
            }
        }

        Vector3 FarSpawn(Vector3 around, float minFromPlayer)
        {
            var player = GameBoot.I.Player;
            Vector3 best = _edgeSpawns.Count > 0 ? _edgeSpawns[0] : around;
            float bestScore = float.MinValue;
            for (int i = 0; i < 6 && _edgeSpawns.Count > 0; i++)
            {
                var p = _edgeSpawns[Random.Range(0, _edgeSpawns.Count)];
                float dp = player ? Vector3.Distance(p, player.transform.position) : 50f;
                float score = (dp > minFromPlayer ? 100 : 0) - Vector3.Distance(p, around) * 0.5f + Random.value * 10f;
                if (score > bestScore) { bestScore = score; best = p; }
            }
            return best + RandomFlat(2.5f);
        }

        public void OnZombieKilled(Zombie z) { }

        void Update()
        {
            if (GameBoot.I == null || GameBoot.I.State != GameState.Playing) return;
            float dt = Time.deltaTime;
            int alive = Zombie.All.Count;

            if (WaveActive)
            {
                _spawnT -= dt;
                if (_queue.Count > 0 && _spawnT <= 0 && alive < MaxAlive)
                {
                    _spawnT = Mathf.Lerp(1.1f, 0.45f, (Wave - 1) / 2f) / Mathf.Sqrt(Difficulty);
                    var type = _queue.Dequeue();
                    Vector3 p = WaveSpawnPoint();
                    var z = Spawn(type, p, true);
                    if (z == null) _queue.Enqueue(type);
                }
                if (_queue.Count == 0 && CountHorde() == 0)
                {
                    WaveActive = false;
                    AudioKit.SetIntensity(0.3f);
                    WaveCleared?.Invoke(Wave);
                }
                return;
            }

            if (AmbientSpawning)
            {
                _ambientT -= dt;
                if (_ambientT <= 0)
                {
                    _ambientT = Random.Range(9f, 16f) / Difficulty;
                    if (alive < Mathf.RoundToInt(12 * Difficulty))
                    {
                        var player = GameBoot.I.Player;
                        Spawn(Random.value < 0.25f ? ZType.Runner : ZType.Walker,
                              FarSpawn(player ? player.transform.position : Vector3.zero, 22f), false);
                    }
                }
                // combat music intensity follows how many zombies are chasing
                int chasing = 0;
                foreach (var z in Zombie.All) if (z.State == ZState.Chase || z.State == ZState.Attack) chasing++;
                AudioKit.SetIntensity(Mathf.Clamp01(chasing / 5f));
            }
        }

        /// <summary>Wave attack patterns: wave 1 from the front, wave 2 from both ends, wave 3 adds the flanks and the rear.</summary>
        Vector3 WaveSpawnPoint()
        {
            var train = Train.I;
            if (train == null || _edgeSpawns.Count == 0) return FarSpawn(Vector3.zero, 18f);
            Vector3 front = train.FrontPosition, back = train.BackPosition;
            int pattern = Wave == 1 ? 0 : Wave == 2 ? Random.Range(0, 2) : Random.Range(0, 4);
            Vector3 aim = pattern == 0 ? front + Vector3.forward * 20f
                        : pattern == 1 ? back - Vector3.forward * 20f
                        : pattern == 2 ? (front + back) * 0.5f + Vector3.left * 30f
                        : (front + back) * 0.5f + Vector3.right * 34f;
            Vector3 best = _edgeSpawns[0];
            float bd = float.MaxValue;
            foreach (var p in _edgeSpawns)
            {
                float d = Vector3.Distance(p, aim) + Random.value * 8f;
                var player = GameBoot.I.Player;
                if (player && Vector3.Distance(p, player.transform.position) < 12f) d += 100f;
                if (d < bd) { bd = d; best = p; }
            }
            return best + RandomFlat(2f);
        }
    }

    /// <summary>Spitter projectile: arcing acid blob that leaves a damaging puddle.</summary>
    public class AcidBlob : MonoBehaviour
    {
        Vector3 _from, _to;
        float _t, _dur, _dmg;
        static Material _mat;

        public static void Launch(Vector3 from, Vector3 to, float dmg, Transform parent)
        {
            var go = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            Destroy(go.GetComponent<Collider>());
            go.name = "acid";
            go.transform.SetParent(parent, false);
            go.transform.position = from;
            go.transform.localScale = Vector3.one * 0.35f;
            if (_mat == null) _mat = Art.Solid(new Color(0.4f, 0.8f, 0.1f), 0.8f, 0f, new Color(0.5f, 1.4f, 0.1f));
            go.GetComponent<Renderer>().sharedMaterial = _mat;
            var a = go.AddComponent<AcidBlob>();
            a._from = from;
            a._to = new Vector3(to.x, 0.05f, to.z);
            a._dur = Mathf.Clamp(Vector3.Distance(from, to) / 11f, 0.45f, 1.1f);
            a._dmg = dmg;
            Fx.Telegraph(a._to, 1.6f, a._dur, new Color(0.5f, 1f, 0.2f, 0.7f));
        }

        void Update()
        {
            _t += Time.deltaTime;
            float k = Mathf.Clamp01(_t / _dur);
            Vector3 p = Vector3.Lerp(_from, _to, k);
            p.y += Mathf.Sin(k * Mathf.PI) * 3f;
            transform.position = p;
            Fx.Glow(p, new Color(0.5f, 1f, 0.2f, 0.5f), 0.5f, 0.25f);
            if (k >= 1f)
            {
                Fx.Gunk(_to + Vector3.up * 0.2f, Vector3.up, 10);
                Fx.Decal(_to, 2.6f, new Color(0.35f, 0.7f, 0.08f, 0.8f));
                AudioKit.Play("splash", _to, 0.8f);
                var puddle = new GameObject("acidPuddle").AddComponent<AcidPuddle>();
                puddle.transform.SetParent(transform.parent, false);
                puddle.transform.position = _to;
                puddle.Dps = _dmg * 0.6f;
                var p0 = GameBoot.I.Player;
                if (p0 && Vector3.Distance(p0.transform.position, _to) < 1.6f)
                    p0.TakeDamage(new Damage { amount = _dmg, dir = (p0.transform.position - _to).normalized, point = _to });
                if (Train.I)
                {
                    var car = Train.I.ClosestCar(_to, out var cp);
                    if (car && Vector3.Distance(new Vector3(cp.x, 0, cp.z), new Vector3(_to.x, 0, _to.z)) < 1.6f)
                        car.TakeDamage(new Damage { amount = _dmg, point = _to });
                }
                Destroy(gameObject);
            }
        }
    }

    public class AcidPuddle : MonoBehaviour
    {
        public float Dps = 8f;
        float _life = 3.5f, _tick;
        void Update()
        {
            _life -= Time.deltaTime;
            _tick -= Time.deltaTime;
            if (_tick <= 0)
            {
                _tick = 0.5f;
                Fx.Glow(transform.position + Vector3.up * 0.1f, new Color(0.5f, 1f, 0.2f, 0.4f), 1.2f, 0.5f);
                var p = GameBoot.I ? GameBoot.I.Player : null;
                if (p && Vector3.Distance(p.transform.position, transform.position) < 1.4f)
                    p.TakeDamage(new Damage { amount = Dps * 0.5f, point = transform.position });
            }
            if (_life <= 0) Destroy(gameObject);
        }
    }
}
