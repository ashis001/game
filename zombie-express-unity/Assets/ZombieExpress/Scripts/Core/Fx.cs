using System.Collections;
using System.Collections.Generic;
using UnityEngine;

namespace ZombieExpress
{
    /// <summary>
    /// Combat and environment effects. Each effect type is a single world-space particle system
    /// that we Emit() into at arbitrary positions (cheap on mobile), plus pooled tracers,
    /// flash lights, ground decals and attack telegraph rings.
    /// </summary>
    public class Fx : MonoBehaviour
    {
        public static Fx I;
        ParticleSystem _flash, _sparks, _gunk, _smokePuff, _fire, _shell, _dust, _glow;
        readonly List<LineRenderer> _tracers = new List<LineRenderer>();
        readonly List<float> _tracerT = new List<float>();
        readonly List<Light> _lights = new List<Light>();
        readonly List<float> _lightT = new List<float>();
        readonly List<float> _lightMax = new List<float>();
        readonly Queue<GameObject> _decals = new Queue<GameObject>();
        int _tracerNext, _lightNext;

        public static void Init(Transform parent)
        {
            var go = new GameObject("Fx");
            go.transform.SetParent(parent, false);
            I = go.AddComponent<Fx>();
            I.Build();
        }

        void Build()
        {
            _flash = MakeSystem("flash", Art.Spark, true, 200, 0f, ParticleSystemRenderMode.Billboard, sizeFade: false);
            _sparks = MakeSystem("sparks", Art.Spark, true, 400, 1.2f, ParticleSystemRenderMode.Stretch, sizeFade: true);
            _gunk = MakeSystem("gunk", Art.SoftDot, false, 400, 1.6f, ParticleSystemRenderMode.Billboard, sizeFade: true);
            _smokePuff = MakeSystem("smoke", Art.Smoke, false, 300, -0.05f, ParticleSystemRenderMode.Billboard, sizeFade: false, grow: true);
            _fire = MakeSystem("fire", Art.Smoke, true, 300, -0.2f, ParticleSystemRenderMode.Billboard, sizeFade: true);
            _shell = MakeSystem("shells", Art.SoftDot, false, 200, 2.5f, ParticleSystemRenderMode.Billboard, sizeFade: false);
            _dust = MakeSystem("dust", Art.Smoke, false, 200, 0.05f, ParticleSystemRenderMode.Billboard, sizeFade: false, grow: true);
            _glow = MakeSystem("glow", Art.SoftDot, true, 100, 0f, ParticleSystemRenderMode.Billboard, sizeFade: true);

            var tracerMat = Art.Particle(true, Art.SoftDot, new Color(1f, 0.85f, 0.5f, 1f));
            for (int i = 0; i < 24; i++)
            {
                var g = new GameObject("tracer");
                g.transform.SetParent(transform, false);
                var lr = g.AddComponent<LineRenderer>();
                lr.sharedMaterial = tracerMat;
                lr.positionCount = 2;
                lr.useWorldSpace = true;
                lr.numCapVertices = 2;
                lr.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;
                lr.enabled = false;
                _tracers.Add(lr);
                _tracerT.Add(0);
            }
            for (int i = 0; i < 4; i++)
            {
                var g = new GameObject("flashLight");
                g.transform.SetParent(transform, false);
                var l = g.AddComponent<Light>();
                l.type = LightType.Point;
                l.range = 7f;
                l.color = new Color(1f, 0.75f, 0.4f);
                l.shadows = LightShadows.None;
                l.intensity = 0;
                l.enabled = false;
                _lights.Add(l);
                _lightT.Add(0);
                _lightMax.Add(1);
            }
        }

        ParticleSystem MakeSystem(string name, Texture2D tex, bool additive, int max, float gravity,
                                  ParticleSystemRenderMode mode, bool sizeFade, bool grow = false)
        {
            var go = new GameObject("ps_" + name);
            go.transform.SetParent(transform, false);
            var ps = go.AddComponent<ParticleSystem>();
            ps.Stop(true, ParticleSystemStopBehavior.StopEmittingAndClear);
            var main = ps.main;
            main.loop = false;
            main.playOnAwake = false;
            main.simulationSpace = ParticleSystemSimulationSpace.World;
            main.maxParticles = max;
            main.gravityModifier = gravity;
            main.startSpeed = 0;
            main.duration = 1f;
            var em = ps.emission;
            em.enabled = false;
            var shape = ps.shape;
            shape.enabled = false;
            var col = ps.colorOverLifetime;
            col.enabled = true;
            var g = new Gradient();
            g.SetKeys(new[] { new GradientColorKey(Color.white, 0), new GradientColorKey(Color.white, 1) },
                      new[] { new GradientAlphaKey(1, 0), new GradientAlphaKey(additive ? 0.6f : 0.8f, 0.4f), new GradientAlphaKey(0, 1) });
            col.color = g;
            if (sizeFade || grow)
            {
                var sol = ps.sizeOverLifetime;
                sol.enabled = true;
                sol.size = grow ? new ParticleSystem.MinMaxCurve(1f, AnimationCurve.Linear(0, 0.5f, 1, 1.6f))
                                : new ParticleSystem.MinMaxCurve(1f, AnimationCurve.Linear(0, 1f, 1, 0.2f));
            }
            var r = go.GetComponent<ParticleSystemRenderer>();
            r.renderMode = mode;
            if (mode == ParticleSystemRenderMode.Stretch) { r.velocityScale = 0.04f; r.lengthScale = 1.5f; }
            r.sharedMaterial = Art.Particle(additive, tex, Color.white);
            r.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;
            r.receiveShadows = false;
            ps.Play();
            return ps;
        }

        static void Emit(ParticleSystem ps, Vector3 pos, Vector3 vel, float size, float life, Color c)
        {
            var ep = new ParticleSystem.EmitParams
            {
                position = pos, velocity = vel, startSize = size, startLifetime = life, startColor = c,
                rotation = Random.Range(0, 360f)
            };
            ps.Emit(ep, 1);
        }

        // =============================================================================== public API
        public static void Muzzle(Vector3 pos, Vector3 dir, float scale = 1f)
        {
            if (!I) return;
            Emit(I._flash, pos, Vector3.zero, 0.9f * scale, 0.05f, new Color(1f, 0.8f, 0.45f));
            Emit(I._flash, pos + dir * 0.25f * scale, dir * 2f, 0.55f * scale, 0.05f, new Color(1f, 0.95f, 0.7f));
            for (int i = 0; i < 3; i++)
                Emit(I._sparks, pos, (dir + Random.insideUnitSphere * 0.4f) * Random.Range(6f, 12f), 0.05f, 0.12f, new Color(1f, 0.8f, 0.4f));
            Emit(I._smokePuff, pos + dir * 0.3f, dir * 0.8f + Vector3.up * 0.4f, 0.35f * scale, 0.5f, new Color(0.8f, 0.8f, 0.8f, 0.25f));
            Flash(pos, 2.5f * scale, 0.05f);
        }

        public static void Shell(Vector3 pos, Vector3 right)
        {
            if (!I) return;
            Emit(I._shell, pos, (right * Random.Range(1.5f, 2.5f) + Vector3.up * Random.Range(2f, 3f)), 0.05f, 0.5f, new Color(0.95f, 0.75f, 0.3f));
        }

        public static void Sparks(Vector3 pos, Vector3 normal, int count = 6)
        {
            if (!I) return;
            for (int i = 0; i < count; i++)
                Emit(I._sparks, pos, (normal + Random.insideUnitSphere * 0.8f).normalized * Random.Range(3f, 8f), 0.04f,
                     Random.Range(0.15f, 0.35f), new Color(1f, 0.75f, 0.35f));
            Emit(I._dust, pos, normal * 0.5f, 0.4f, 0.6f, new Color(0.6f, 0.58f, 0.55f, 0.35f));
        }

        /// <summary>Stylised, non-graphic infected hit: dark green gunk puffs.</summary>
        public static void Gunk(Vector3 pos, Vector3 dir, int count = 6, bool crit = false)
        {
            if (!I) return;
            Color c = new Color(0.22f, 0.32f, 0.12f, 0.9f);
            for (int i = 0; i < count; i++)
                Emit(I._gunk, pos, (dir + Random.insideUnitSphere * 0.7f + Vector3.up * 0.4f) * Random.Range(2f, 5f),
                     Random.Range(0.08f, 0.18f), Random.Range(0.3f, 0.6f), c);
            if (crit) Emit(I._flash, pos, Vector3.zero, 0.7f, 0.08f, new Color(1f, 0.5f, 0.3f));
        }

        public static void Dust(Vector3 pos, float size = 1f)
        {
            if (!I) return;
            for (int i = 0; i < 4; i++)
                Emit(I._dust, pos + Random.insideUnitSphere * 0.3f * size, Random.insideUnitSphere * 0.6f + Vector3.up * 0.3f,
                     Random.Range(0.6f, 1.1f) * size, Random.Range(0.8f, 1.4f), new Color(0.55f, 0.52f, 0.48f, 0.4f));
        }

        public static void Explosion(Vector3 pos, float radius, Color tint)
        {
            if (!I) return;
            for (int i = 0; i < 26; i++)
                Emit(I._fire, pos + Random.insideUnitSphere * radius * 0.3f, Random.insideUnitSphere * radius * 1.6f + Vector3.up * 2,
                     Random.Range(0.8f, 1.6f) * radius * 0.5f, Random.Range(0.3f, 0.7f), Color.Lerp(new Color(1f, 0.55f, 0.15f), tint, 0.4f));
            for (int i = 0; i < 14; i++)
                Emit(I._smokePuff, pos + Random.insideUnitSphere * radius * 0.4f, Random.insideUnitSphere * 2f + Vector3.up * 2.5f,
                     Random.Range(1f, 2f) * radius * 0.5f, Random.Range(1.2f, 2.2f), new Color(0.2f, 0.2f, 0.18f, 0.6f));
            for (int i = 0; i < 30; i++)
                Emit(I._sparks, pos, Random.onUnitSphere * Random.Range(8f, 16f) + Vector3.up * 3, 0.06f, Random.Range(0.3f, 0.8f), new Color(1f, 0.7f, 0.3f));
            Flash(pos + Vector3.up, 9f, 0.25f, 14f);
            Decal(pos, radius * 1.1f, new Color(0.05f, 0.05f, 0.04f, 0.8f));
        }

        public static void Glow(Vector3 pos, Color c, float size, float life)
        {
            if (!I) return;
            Emit(I._glow, pos, Vector3.up * 0.2f, size, life, c);
        }

        public static void Tracer(Vector3 from, Vector3 to, float width = 0.06f)
        {
            if (!I) return;
            int i = I._tracerNext;
            I._tracerNext = (i + 1) % I._tracers.Count;
            var lr = I._tracers[i];
            lr.SetPosition(0, from);
            lr.SetPosition(1, to);
            lr.startWidth = width * 0.4f;
            lr.endWidth = width;
            lr.enabled = true;
            I._tracerT[i] = 0.07f;
        }

        public static void Flash(Vector3 pos, float intensity, float time, float range = 7f)
        {
            if (!I) return;
            int i = I._lightNext;
            I._lightNext = (i + 1) % I._lights.Count;
            var l = I._lights[i];
            l.transform.position = pos;
            l.range = range;
            l.intensity = intensity;
            l.enabled = true;
            I._lightT[i] = time;
            I._lightMax[i] = time;
        }

        public static void Decal(Vector3 pos, float size, Color c)
        {
            if (!I) return;
            GameObject d;
            if (I._decals.Count >= 40) d = I._decals.Dequeue();
            else
            {
                d = GameObject.CreatePrimitive(PrimitiveType.Quad);
                Destroy(d.GetComponent<Collider>());
                d.transform.SetParent(I.transform, false);
                d.GetComponent<Renderer>().shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;
            }
            d.transform.position = new Vector3(pos.x, 0.03f + Random.value * 0.01f, pos.z);
            d.transform.rotation = Quaternion.Euler(90, Random.Range(0, 360f), 0);
            d.transform.localScale = Vector3.one * size;
            d.GetComponent<Renderer>().sharedMaterial = Art.Particle(false, Art.Splat, c);
            d.SetActive(true);
            I._decals.Enqueue(d);
        }

        /// <summary>Expanding ground ring that warns of an incoming area attack.</summary>
        public static void Telegraph(Vector3 pos, float radius, float duration, Color c)
        {
            if (!I) return;
            I.StartCoroutine(I.TelegraphRoutine(pos, radius, duration, c));
        }

        IEnumerator TelegraphRoutine(Vector3 pos, float radius, float duration, Color c)
        {
            var q = GameObject.CreatePrimitive(PrimitiveType.Quad);
            Destroy(q.GetComponent<Collider>());
            q.transform.SetParent(transform, false);
            q.transform.position = new Vector3(pos.x, 0.06f, pos.z);
            q.transform.rotation = Quaternion.Euler(90, 0, 0);
            var r = q.GetComponent<Renderer>();
            r.material = new Material(Art.AlphaBlend);
            r.material.SetTexture("_MainTex", Art.Ring);
            r.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;
            float t = 0;
            while (t < duration)
            {
                t += Time.deltaTime;
                float k = t / duration;
                q.transform.localScale = Vector3.one * radius * 2f * Mathf.Lerp(0.3f, 1f, Mathf.Sqrt(k));
                r.material.SetColor("_TintColor", new Color(c.r, c.g, c.b, c.a * (0.5f + 0.5f * Mathf.Sin(t * 30f))));
                yield return null;
            }
            Destroy(r.material);
            Destroy(q);
        }

        void Update()
        {
            float dt = Time.deltaTime;
            for (int i = 0; i < _tracers.Count; i++)
            {
                if (!_tracers[i].enabled) continue;
                _tracerT[i] -= dt;
                if (_tracerT[i] <= 0) _tracers[i].enabled = false;
            }
            for (int i = 0; i < _lights.Count; i++)
            {
                if (!_lights[i].enabled) continue;
                _lightT[i] -= dt;
                if (_lightT[i] <= 0) { _lights[i].enabled = false; continue; }
                _lights[i].intensity *= 0.85f;
            }
        }

        // =============================================================================== looping emitters
        /// <summary>Continuous smoke column (train chimney, burning wrecks).</summary>
        public static ParticleSystem MakeSmoke(Transform parent, Vector3 localPos, float size, Color c, float rate)
        {
            var go = new GameObject("smoke");
            go.transform.SetParent(parent, false);
            go.transform.localPosition = localPos;
            var ps = go.AddComponent<ParticleSystem>();
            ps.Stop(true, ParticleSystemStopBehavior.StopEmittingAndClear);
            var main = ps.main;
            main.loop = true;
            main.duration = 5f;
            main.startLifetime = new ParticleSystem.MinMaxCurve(3.5f, 5.5f);
            main.startSpeed = new ParticleSystem.MinMaxCurve(1.5f, 3f);
            main.startSize = new ParticleSystem.MinMaxCurve(size * 0.6f, size);
            main.startRotation = new ParticleSystem.MinMaxCurve(0, Mathf.PI * 2);
            main.startColor = c;
            main.simulationSpace = ParticleSystemSimulationSpace.World;
            main.maxParticles = 220;
            main.gravityModifier = -0.04f;
            var em = ps.emission;
            em.rateOverTime = rate;
            var sh = ps.shape;
            sh.shapeType = ParticleSystemShapeType.Cone;
            sh.angle = 12;
            sh.radius = size * 0.15f;
            sh.rotation = new Vector3(-90, 0, 0);
            var vel = ps.velocityOverLifetime;
            vel.enabled = true;
            vel.space = ParticleSystemSimulationSpace.World;
            vel.x = new ParticleSystem.MinMaxCurve(-1.2f, -0.5f);   // downwind, like the grass
            vel.y = new ParticleSystem.MinMaxCurve(0f, 0f);
            vel.z = new ParticleSystem.MinMaxCurve(0.8f, 1.8f);
            var col = ps.colorOverLifetime;
            col.enabled = true;
            var g = new Gradient();
            g.SetKeys(new[] { new GradientColorKey(Color.white, 0), new GradientColorKey(new Color(0.8f, 0.8f, 0.8f), 1) },
                      new[] { new GradientAlphaKey(0, 0), new GradientAlphaKey(1, 0.1f), new GradientAlphaKey(0.5f, 0.6f), new GradientAlphaKey(0, 1) });
            col.color = g;
            var sol = ps.sizeOverLifetime;
            sol.enabled = true;
            sol.size = new ParticleSystem.MinMaxCurve(1f, AnimationCurve.Linear(0, 0.6f, 1, 3.4f));
            var rot = ps.rotationOverLifetime;
            rot.enabled = true;
            rot.z = new ParticleSystem.MinMaxCurve(-0.4f, 0.4f);
            var r = go.GetComponent<ParticleSystemRenderer>();
            r.sharedMaterial = Art.Particle(false, Atmosphere.Tex("smoke_soft"), Color.white);
            r.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;
            ps.Play();
            return ps;
        }

        /// <summary>Burning barrel / wreck: flames, embers and a flickering light.</summary>
        public static void MakeFire(Transform parent, Vector3 localPos, float size, bool light = true)
        {
            var go = new GameObject("fire");
            go.transform.SetParent(parent, false);
            go.transform.localPosition = localPos;
            var ps = go.AddComponent<ParticleSystem>();
            ps.Stop(true, ParticleSystemStopBehavior.StopEmittingAndClear);
            var main = ps.main;
            main.loop = true;
            main.startLifetime = new ParticleSystem.MinMaxCurve(0.4f, 0.8f);
            main.startSpeed = new ParticleSystem.MinMaxCurve(0.1f, 0.5f);
            main.startSize = new ParticleSystem.MinMaxCurve(0.9f * size, 1.7f * size);
            main.startRotation = 0f;                              // the flame sheet has an up direction
            main.startColor = Color.white;
            main.simulationSpace = ParticleSystemSimulationSpace.World;
            main.maxParticles = 12;
            var em = ps.emission;
            em.rateOverTime = 9;
            var sh = ps.shape;
            sh.shapeType = ParticleSystemShapeType.Circle;
            sh.radius = 0.25f * size;
            sh.rotation = new Vector3(-90, 0, 0);
            var col = ps.colorOverLifetime;
            col.enabled = true;
            var g = new Gradient();
            g.SetKeys(new[] { new GradientColorKey(Color.white, 0), new GradientColorKey(new Color(1f, 0.6f, 0.35f), 1) },
                      new[] { new GradientAlphaKey(0, 0), new GradientAlphaKey(1, 0.15f), new GradientAlphaKey(0, 1) });
            col.color = g;
            var sol = ps.sizeOverLifetime;
            sol.enabled = true;
            sol.size = new ParticleSystem.MinMaxCurve(1f, AnimationCurve.Linear(0, 0.8f, 1, 1.1f));
            var sheet = ps.textureSheetAnimation;
            sheet.enabled = true;
            sheet.numTilesX = 4;
            sheet.numTilesY = 4;
            sheet.startFrame = new ParticleSystem.MinMaxCurve(0f, 1f);
            var r = go.GetComponent<ParticleSystemRenderer>();
            r.pivot = new Vector3(0, 0.5f, 0);                        // grow from the rim of the barrel
            r.sharedMaterial = Art.Particle(false, Atmosphere.Tex("flame_sheet"), new Color(2.2f, 1.9f, 0.95f));
            r.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;
            ps.Play();
            MakeSmoke(parent, localPos + Vector3.up * 0.8f, 0.9f * size, new Color(0.15f, 0.14f, 0.13f, 0.5f), 5f);
            if (light)
            {
                var lg = new GameObject("fireLight");
                lg.transform.SetParent(parent, false);
                lg.transform.localPosition = localPos + Vector3.up * 0.6f;
                var l = lg.AddComponent<Light>();
                l.type = LightType.Point;
                l.color = new Color(1f, 0.55f, 0.2f);
                l.range = 9f * size;
                l.intensity = 3f;
                l.shadows = LightShadows.None;
                lg.AddComponent<Flicker>();
            }
        }
    }

    public class Flicker : MonoBehaviour
    {
        Light _l;
        float _base, _seed;
        void Awake() { _l = GetComponent<Light>(); _base = _l.intensity; _seed = Random.value * 100f; }
        void Update()
        {
            float n = Mathf.PerlinNoise(_seed, Time.time * 7f);
            _l.intensity = _base * Mathf.Lerp(0.65f, 1.2f, n);
        }
    }
}
