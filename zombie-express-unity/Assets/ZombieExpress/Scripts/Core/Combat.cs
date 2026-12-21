using System.Collections.Generic;
using UnityEngine;

namespace ZombieExpress
{
    public struct Damage
    {
        public float amount;
        public Vector3 point, dir;
        public bool crit, explosive, melee;
        public Transform source;
        public float knockback;
    }

    public interface IDamageable
    {
        bool Alive { get; }
        void TakeDamage(Damage d);
    }

    /// <summary>Gunfire and screams are "noise" that pulls zombies in (Investigate state).</summary>
    public static class Noise
    {
        public static event System.Action<Vector3, float> Emitted;
        public static void Emit(Vector3 pos, float radius) => Emitted?.Invoke(pos, radius);
        public static void Clear() => Emitted = null;
    }

    /// <summary>Lightweight character animation on top of Unity's Legacy Animation component.
    /// Clips are found by keyword (Blender exports names like "CharacterArmature|Run").</summary>
    public class CharacterAnim
    {
        readonly Animation _anim;
        readonly Dictionary<string, string> _resolved = new Dictionary<string, string>();
        string _current;
        public bool Valid => _anim != null;

        public CharacterAnim(GameObject root)
        {
            _anim = root.GetComponentInChildren<Animation>();
            if (_anim == null) return;
            _anim.cullingType = AnimationCullingType.BasedOnRenderers;
            _anim.playAutomatically = false;
            foreach (AnimationState st in _anim)
            {
                st.wrapMode = WrapMode.Loop;
                _all.Add(st.name);
            }
        }

        readonly List<string> _all = new List<string>();

        /// <summary>First clip whose short name (after '|') matches one of the candidates (case-insensitive).</summary>
        public string Find(params string[] candidates)
        {
            string key = string.Join(",", candidates);
            if (_resolved.TryGetValue(key, out var r)) return r;
            r = null;
            foreach (var c in candidates)
            {
                foreach (var n in _all)
                {
                    string shortName = n.Contains("|") ? n.Substring(n.LastIndexOf('|') + 1) : n;
                    if (string.Equals(shortName, c, System.StringComparison.OrdinalIgnoreCase)) { r = n; break; }
                }
                if (r != null) break;
            }
            _resolved[key] = r;
            return r;
        }

        public bool Has(params string[] c) => Find(c) != null;

        public void Loop(float speed, float fade, params string[] candidates)
        {
            if (_anim == null) return;
            string n = Find(candidates);
            if (n == null) return;
            var st = _anim[n];
            st.speed = speed;
            if (_current == n) return;
            st.wrapMode = WrapMode.Loop;
            _anim.CrossFade(n, fade);
            _current = n;
        }

        /// <summary>Play once, then hold the last frame (death) or return via the next Loop call.</summary>
        public float Once(float speed, float fade, bool hold, params string[] candidates)
        {
            if (_anim == null) return 0f;
            string n = Find(candidates);
            if (n == null) return 0f;
            var st = _anim[n];
            st.wrapMode = hold ? WrapMode.ClampForever : WrapMode.Once;
            st.speed = speed;
            st.time = 0;
            _anim.CrossFade(n, fade);
            _current = n;
            return st.length / Mathf.Max(0.01f, speed);
        }

        public string Current => _current;
        public void ForceRestartLoop() => _current = null;

        public void SetSpeed(float s)
        {
            if (_anim != null && _current != null) _anim[_current].speed = s;
        }

        public void Stop() { if (_anim != null) _anim.Stop(); }
    }

    public static class CombatUtil
    {
        static readonly Collider[] Hits = new Collider[64];

        public static void Explode(Vector3 pos, float radius, float damage, Transform source, bool hurtsPlayer = true, bool hurtsTrain = true)
        {
            Fx.Explosion(pos, radius * 0.6f, new Color(1f, 0.8f, 0.3f));
            AudioKit.Play("explode", pos, 1f);
            if (CameraRig.I) CameraRig.I.AddTrauma(0.55f);
            CameraRig.HitStop(0.06f);
            Noise.Emit(pos, 30f);
            int n = Physics.OverlapSphereNonAlloc(pos, radius, Hits, ~0, QueryTriggerInteraction.Ignore);
            var done = new HashSet<IDamageable>();
            for (int i = 0; i < n; i++)
            {
                var d = Hits[i].GetComponentInParent<IDamageable>();
                if (d == null || !d.Alive || done.Contains(d)) continue;
                if (!hurtsPlayer && d is PlayerController) continue;
                if (!hurtsTrain && d is TrainCar) continue;
                done.Add(d);
                var c = (Component)d;
                float dist = Vector3.Distance(pos, c.transform.position);
                float k = Mathf.Clamp01(1f - dist / (radius * 1.15f));
                if (k <= 0) continue;
                d.TakeDamage(new Damage
                {
                    amount = damage * (0.35f + 0.65f * k), point = c.transform.position + Vector3.up,
                    dir = (c.transform.position - pos).normalized, explosive = true, source = source, knockback = 6f * k
                });
            }
        }
    }
}
