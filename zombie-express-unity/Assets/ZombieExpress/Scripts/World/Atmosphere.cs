using UnityEngine;
using UnityEngine.Rendering;

namespace ZombieExpress
{
    /// <summary>
    /// The air of the level: gusting wind (shared by every plant through the _ZEWind shader global), ground mist
    /// between the depth layers, light shafts along the sun direction, floating dust and wind-blown leaves.
    /// Placements come from the level data; textures from Resources/Textures/Fx (Tools/make_fx_textures.py).
    /// </summary>
    public class Atmosphere : MonoBehaviour
    {
        static readonly int WindId = Shader.PropertyToID("_ZEWind");
        static readonly int TintId = Shader.PropertyToID("_TintColor");

        StationLayout.MistDef[] _mist;
        ParticleSystem _mistPs, _dust, _leaves;
        ParticleSystem.Particle[] _mistParts;
        StationLayout.ShaftDef[] _shafts;
        Mesh _shaftMesh;
        Material _shaftMat;
        Color _shaftColor;
        Vector3 _sunDir;
        Quaternion _shaftView = new Quaternion(0, 0, 0, 0);
        Vector3 _wind = new Vector3(-0.55f, 0, 0.83f);
        float _strength = 1f, _gust = 0.45f, _travel;

        public static Texture2D Tex(string name)
        {
            var t = Resources.Load<Texture2D>("Textures/Fx/" + name);
            return t != null ? t : Art.Smoke;
        }

        public static Atmosphere Create(Transform parent, StationLayout layout, StationLayout.EnvDef env, bool night)
        {
            var go = new GameObject("Atmosphere");
            go.transform.SetParent(parent, false);
            var a = go.AddComponent<Atmosphere>();
            a.Init(layout, env, night);
            return a;
        }

        void Init(StationLayout layout, StationLayout.EnvDef env, bool night)
        {
            var w = layout.wind;
            if (w != null && w.dir != null && w.dir.Length >= 2)
            {
                _wind = new Vector3(w.dir[0], 0, w.dir[1]).normalized;
                _strength = w.strength;
                _gust = w.gust;
            }
            PushWind();
            if (env == null || env.sun == null || env.sun.Length < 2) return;
            _sunDir = Quaternion.Euler(env.sun[0], env.sun[1], 0) * Vector3.forward;
            var sun = StationLayout.V3(env.sunColor);
            // light the unlit cards the way the scene is lit: sky fill plus a share of the sun (linear values)
            var amb = StationLayout.V3(env.sky) * 0.75f + sun * (env.sunI * 0.17f);
            var mist = StationLayout.V3(env.fog) * 0.6f + amb * 0.4f;

            _mist = layout.mist ?? new StationLayout.MistDef[0];
            if (_mist.Length > 0) BuildMist(Gamma(mist));
            _shafts = layout.shafts ?? new StationLayout.ShaftDef[0];
            if (_shafts.Length > 0) BuildShafts(Gamma(sun * (night ? 0.25f : 1f)));
            _dust = Blow("Dust", Tex("mist"), true, Gamma(sun * (night ? 0.5f : 1.8f)), 220, 0.03f, 0.07f, 0.7f, 9f, 0.15f);
            _leaves = Blow("Leaves", Tex("leaf"), false, Gamma(amb * 1.1f), 40, 0.16f, 0.28f, 2.6f, 9f, 3f);
        }

        static Color Gamma(Vector3 c, float a = 1f) => new Color(c.x, c.y, c.z, a).gamma;

        void PushWind()
        {
            float s = _strength * (1f + _gust * (Mathf.PerlinNoise(Time.time * 0.13f, 3.7f) * 2f - 1f));
            _travel += Time.deltaTime * 5f * _strength;
            Shader.SetGlobalVector(WindId, new Vector4(_wind.x, _wind.z, s, _travel));
        }

        // ---------------------------------------------------------------------------------- mist: one draw call
        void BuildMist(Color c)
        {
            _mistPs = NewSystem("Mist", Art.Particle(false, Tex("mist"), Color.white));
            var main = _mistPs.main;
            main.maxParticles = _mist.Length;
            main.startSize3D = true;                       // wide, low cards
            main.startSpeed = 0;
            main.simulationSpace = ParticleSystemSimulationSpace.World;
            var em = _mistPs.emission;
            em.enabled = false;
            _mistPs.GetComponent<ParticleSystemRenderer>().maxParticleSize = 4f;   // cards may cover more than half the screen
            _mistParts = new ParticleSystem.Particle[_mist.Length];
            for (int i = 0; i < _mist.Length; i++)
            {
                c.a = _mist[i].a;
                _mistParts[i] = new ParticleSystem.Particle
                {
                    position = StationLayout.V3(_mist[i].p),
                    startSize3D = new Vector3(_mist[i].s * 1.7f, _mist[i].s * 0.55f, 1f),
                    startColor = c,
                    startLifetime = 1e6f,
                    remainingLifetime = 1e6f
                };
            }
            _mistPs.SetParticles(_mistParts, _mistParts.Length);
            _mistPs.Pause();
        }

        // ---------------------------------------------------------------------------------- shafts: one mesh
        void BuildShafts(Color c)
        {
            var go = new GameObject("LightShafts");
            go.transform.SetParent(transform, false);
            _shaftMesh = new Mesh { name = "light_shafts" };
            _shaftMesh.MarkDynamic();
            go.AddComponent<MeshFilter>().sharedMesh = _shaftMesh;
            var mr = go.AddComponent<MeshRenderer>();
            _shaftColor = c;
            _shaftMat = new Material(Art.Additive) { renderQueue = 3001 };
            _shaftMat.SetTexture("_MainTex", Tex("shaft"));
            _shaftMat.SetColor(TintId, c);
            mr.sharedMaterial = _shaftMat;
            mr.shadowCastingMode = ShadowCastingMode.Off;
            mr.receiveShadows = false;
        }

        /// <summary>Each shaft is a quad along the sun direction, rolled around that axis to face the camera.</summary>
        void FaceShafts(Vector3 viewDir)
        {
            int n = _shafts.Length;
            var v = new Vector3[n * 4];
            var uv = new Vector2[n * 4];
            var col = new Color[n * 4];
            var tri = new int[n * 6];
            Vector3 side = Vector3.Cross(_sunDir, viewDir).normalized;
            for (int i = 0; i < n; i++)
            {
                var s = _shafts[i];
                Vector3 top = StationLayout.V3(s.p), bottom = top + _sunDir * s.len, half = side * (s.w * 0.5f);
                int k = i * 4, t = i * 6;
                v[k] = bottom - half; v[k + 1] = bottom + half; v[k + 2] = top + half; v[k + 3] = top - half;
                uv[k] = new Vector2(0, 0); uv[k + 1] = new Vector2(1, 0); uv[k + 2] = new Vector2(1, 1); uv[k + 3] = new Vector2(0, 1);
                for (int j = 0; j < 4; j++) col[k + j] = new Color(1, 1, 1, s.a);
                tri[t] = k; tri[t + 1] = k + 1; tri[t + 2] = k + 2; tri[t + 3] = k; tri[t + 4] = k + 2; tri[t + 5] = k + 3;
            }
            _shaftMesh.Clear();
            _shaftMesh.vertices = v;
            _shaftMesh.uv = uv;
            _shaftMesh.colors = col;
            _shaftMesh.triangles = tri;
            _shaftMesh.RecalculateBounds();
        }

        // ---------------------------------------------------------------------------------- dust and leaves
        ParticleSystem Blow(string name, Texture2D tex, bool additive, Color c, int count, float min, float max, float speed, float life, float spin)
        {
            var ps = NewSystem(name, Art.Particle(additive, tex, Color.white));
            var main = ps.main;
            main.loop = true;
            main.prewarm = true;
            main.duration = life;
            main.startLifetime = life;
            main.startSpeed = 0;
            main.startSize = new ParticleSystem.MinMaxCurve(min, max);
            main.startRotation = new ParticleSystem.MinMaxCurve(0, Mathf.PI * 2);
            main.startColor = c;
            main.simulationSpace = ParticleSystemSimulationSpace.World;
            main.maxParticles = count;
            var em = ps.emission;
            em.rateOverTime = count / life;
            var sh = ps.shape;
            sh.shapeType = ParticleSystemShapeType.Box;
            sh.scale = new Vector3(34, 4.5f, 34);
            var vel = ps.velocityOverLifetime;
            vel.enabled = true;
            vel.space = ParticleSystemSimulationSpace.World;
            Vector3 d = _wind * speed;
            vel.x = new ParticleSystem.MinMaxCurve(Mathf.Min(d.x * 0.6f, d.x * 1.3f), Mathf.Max(d.x * 0.6f, d.x * 1.3f));
            vel.y = new ParticleSystem.MinMaxCurve(-0.15f * speed, 0.1f * speed);
            vel.z = new ParticleSystem.MinMaxCurve(Mathf.Min(d.z * 0.6f, d.z * 1.3f), Mathf.Max(d.z * 0.6f, d.z * 1.3f));
            var noise = ps.noise;
            noise.enabled = true;
            noise.strength = 0.35f * Mathf.Min(speed, 1.5f);
            noise.frequency = 0.35f;
            var rot = ps.rotationOverLifetime;
            rot.enabled = true;
            rot.z = new ParticleSystem.MinMaxCurve(-spin, spin);
            var col = ps.colorOverLifetime;
            col.enabled = true;
            var g = new Gradient();
            g.SetKeys(new[] { new GradientColorKey(Color.white, 0), new GradientColorKey(Color.white, 1) },
                      new[] { new GradientAlphaKey(0, 0), new GradientAlphaKey(0.85f, 0.15f), new GradientAlphaKey(0.85f, 0.8f), new GradientAlphaKey(0, 1) });
            col.color = g;
            ps.Play();
            return ps;
        }

        ParticleSystem NewSystem(string name, Material mat)
        {
            var go = new GameObject(name);
            go.transform.SetParent(transform, false);
            var ps = go.AddComponent<ParticleSystem>();
            ps.Stop(true, ParticleSystemStopBehavior.StopEmittingAndClear);
            var r = go.GetComponent<ParticleSystemRenderer>();
            r.sharedMaterial = mat;
            r.shadowCastingMode = ShadowCastingMode.Off;
            r.receiveShadows = false;
            return ps;
        }

        void LateUpdate()
        {
            PushWind();
            if (_mistPs != null)
            {
                for (int i = 0; i < _mist.Length; i++)
                    _mistParts[i].position = StationLayout.V3(_mist[i].p) + _wind * (Mathf.Sin(Time.time * 0.12f + i * 1.7f) * 2.5f);
                _mistPs.SetParticles(_mistParts, _mistParts.Length);
            }
            if (_shaftMat != null)
                _shaftMat.SetColor(TintId, _shaftColor * (0.8f + 0.2f * Mathf.Sin(Time.time * 0.7f)));
            var rig = CameraRig.I;
            if (rig == null || rig.Cam == null) return;
            var cam = rig.Cam.transform;
            if (_shaftMesh != null && Quaternion.Angle(cam.rotation, _shaftView) > 1f)
            {
                _shaftView = cam.rotation;
                FaceShafts(cam.forward);
            }
            // keep the dust and leaves around the point the camera looks at, entering from upwind
            float down = Mathf.Max(0.1f, -cam.forward.y);
            Vector3 focus = cam.position + cam.forward * (cam.position.y / down);
            if (_dust != null) _dust.transform.position = new Vector3(focus.x, 2.6f, focus.z) - _wind * 3f;
            if (_leaves != null) _leaves.transform.position = new Vector3(focus.x, 2.2f, focus.z) - _wind * 11f;
        }

        void OnDestroy()
        {
            if (_shaftMesh) Destroy(_shaftMesh);
            if (_shaftMat) Destroy(_shaftMat);
        }
    }

    /// <summary>Additive headlight beam: a quad along the light's forward axis that rolls to face the camera.</summary>
    public class LightBeam : MonoBehaviour
    {
        float _length, _width;
        Transform _quad;
        Material _mat;
        Color _color;
        static readonly int TintId = Shader.PropertyToID("_TintColor");

        public static LightBeam Create(Transform light, float length, float width, Color color)
        {
            var b = light.gameObject.AddComponent<LightBeam>();
            b._length = length; b._width = width; b._color = color;
            b._mat = new Material(Art.Additive) { renderQueue = 3002 };
            b._mat.SetTexture("_MainTex", Atmosphere.Tex("shaft"));
            var q = GameObject.CreatePrimitive(PrimitiveType.Quad);
            Destroy(q.GetComponent<Collider>());
            q.name = "Beam";
            var mr = q.GetComponent<MeshRenderer>();
            mr.sharedMaterial = b._mat;
            mr.shadowCastingMode = ShadowCastingMode.Off;
            mr.receiveShadows = false;
            b._quad = q.transform;
            b._quad.SetParent(light, false);
            b.Set(1f);
            return b;
        }

        public void Set(float k) { if (_mat) _mat.SetColor(TintId, _color * k); }

        void LateUpdate()
        {
            var rig = CameraRig.I;
            if (rig == null || rig.Cam == null || _quad == null) return;
            Vector3 dir = transform.forward, mid = transform.position + dir * (_length * 0.5f);
            Vector3 view = rig.Cam.transform.position - mid;
            Vector3 face = view - dir * Vector3.Dot(view, dir);
            if (face.sqrMagnitude < 1e-4f) return;
            _quad.SetPositionAndRotation(mid, Quaternion.LookRotation(-face, -dir));   // texture top (v = 1) sits at the lamp
            var s = transform.lossyScale;
            _quad.localScale = new Vector3(_width / Mathf.Max(0.001f, s.x), _length / Mathf.Max(0.001f, s.y), 1f);
        }

        void OnDestroy() { if (_mat) Destroy(_mat); }
    }
}
