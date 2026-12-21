using System.Collections.Generic;
using UnityEngine;

namespace ZombieExpress
{
    /// <summary>
    /// Asset access for the runtime-built game: model instancing and fitting, PBR materials,
    /// procedural textures (soft particles, rings, rounded UI panels) and collider helpers.
    /// </summary>
    public static class Art
    {
        static readonly Dictionary<string, GameObject> Models = new Dictionary<string, GameObject>();
        static readonly Dictionary<string, Material> Mats = new Dictionary<string, Material>();
        static readonly Dictionary<string, Sprite> Sprites = new Dictionary<string, Sprite>();
        static Shader _lit, _add, _alpha;

        public static Shader Lit => _lit ? _lit : (_lit = Shader.Find("Universal Render Pipeline/Lit"));
        public static Shader Additive => _add ? _add : (_add = Shader.Find("ZE/ParticleAdditive"));
        public static Shader AlphaBlend => _alpha ? _alpha : (_alpha = Shader.Find("ZE/ParticleAlpha"));

        // ---------------------------------------------------------------------------------- models
        public static GameObject ModelPrefab(string name)
        {
            if (Models.TryGetValue(name, out var go)) return go;
            go = Resources.Load<GameObject>("Models/" + name + "/" + name);
            if (go == null) Debug.LogWarning("[Art] Missing model: " + name);
            Models[name] = go;
            return go;
        }

        /// <summary>Instantiate a model inside a wrapper so the wrapper's origin sits at the model's
        /// bottom-centre. The model is scaled uniformly so its largest horizontal extent (or height) equals size.</summary>
        public static GameObject Spawn(string name, Transform parent, Vector3 pos, float yaw, float size,
                                       FitAxis axis = FitAxis.Length, bool collider = true, bool isStatic = true)
        {
            var prefab = ModelPrefab(name);
            var wrap = new GameObject(name);
            wrap.transform.SetParent(parent, false);
            if (prefab == null) return wrap;
            var inst = Object.Instantiate(prefab, wrap.transform);
            inst.name = "model";
            inst.transform.localPosition = Vector3.zero;
            inst.transform.localRotation = Quaternion.identity;
            // measured in the wrapper's own space so a rotated / moving parent (train cars) doesn't skew the fit
            Bounds b = LocalBounds(wrap);
            float current = axis == FitAxis.Height ? b.size.y : Mathf.Max(b.size.x, b.size.z);
            if (size > 0 && current > 0.0001f)
            {
                float s = size / current;
                inst.transform.localScale = Vector3.one * s;
                b = LocalBounds(wrap);
            }
            inst.transform.localPosition = new Vector3(-b.center.x, -b.min.y, -b.center.z);
            wrap.transform.localPosition = pos;
            wrap.transform.localRotation = Quaternion.Euler(0, yaw, 0);
            if (collider)
            {
                var lb = LocalBounds(wrap);
                var bc = wrap.AddComponent<BoxCollider>();
                bc.center = lb.center;
                bc.size = lb.size;
            }
            if (isStatic) SetShadows(wrap, true);
            return wrap;
        }

        public enum FitAxis { Length, Height }

        public static Bounds RendererBounds(GameObject go)
        {
            var rs = go.GetComponentsInChildren<Renderer>();
            if (rs.Length == 0) return new Bounds(go.transform.position, Vector3.zero);
            Bounds b = rs[0].bounds;
            for (int i = 1; i < rs.Length; i++)
                if (!(rs[i] is ParticleSystemRenderer)) b.Encapsulate(rs[i].bounds);
            return b;
        }

        /// <summary>Bounds of all renderers expressed in the object's local space.</summary>
        public static Bounds LocalBounds(GameObject go)
        {
            var t = go.transform;
            Quaternion rot = t.rotation;
            t.rotation = Quaternion.identity;
            Bounds wb = RendererBounds(go);
            t.rotation = rot;
            // Measured with identity rotation, so the local offset is (centre - position) / scale.
            Vector3 local = new Vector3((wb.center.x - t.position.x) / t.lossyScale.x,
                                        (wb.center.y - t.position.y) / t.lossyScale.y,
                                        (wb.center.z - t.position.z) / t.lossyScale.z);
            Vector3 size = new Vector3(wb.size.x / t.lossyScale.x, wb.size.y / t.lossyScale.y, wb.size.z / t.lossyScale.z);
            return new Bounds(local, size);
        }

        public static void SetShadows(GameObject go, bool cast)
        {
            foreach (var r in go.GetComponentsInChildren<Renderer>())
            {
                r.shadowCastingMode = cast ? UnityEngine.Rendering.ShadowCastingMode.On : UnityEngine.Rendering.ShadowCastingMode.Off;
                r.receiveShadows = true;
            }
        }

        /// <summary>Multiply every material colour on the object (instances materials).</summary>
        public static void Tint(GameObject go, Color tint, Color emission = default)
        {
            foreach (var r in go.GetComponentsInChildren<Renderer>())
            {
                if (r is ParticleSystemRenderer || r is LineRenderer) continue;
                var mats = r.materials;
                foreach (var m in mats)
                {
                    if (m.HasProperty("_BaseColor"))
                    {
                        Color c = m.GetColor("_BaseColor");
                        m.SetColor("_BaseColor", new Color(c.r * tint.r, c.g * tint.g, c.b * tint.b, c.a));
                    }
                    if (emission.maxColorComponent > 0.001f && m.HasProperty("_EmissionColor"))
                    {
                        m.EnableKeyword("_EMISSION");
                        m.SetColor("_EmissionColor", emission);
                    }
                }
                r.materials = mats;
            }
        }

        // ---------------------------------------------------------------------------------- materials
        public static Material Pbr(string texName, Color tint, float tileMeters, Vector2 size, float smooth = 0.15f, float metal = 0f)
        {
            string key = texName + tint + tileMeters + size + smooth;
            if (Mats.TryGetValue(key, out var m)) return m;
            m = new Material(Lit);
            if (!string.IsNullOrEmpty(texName))
            {
                var alb = Resources.Load<Texture2D>("Textures/" + texName + "_albedo");
                var nrm = Resources.Load<Texture2D>("Textures/" + texName + "_normal");
                if (alb) m.SetTexture("_BaseMap", alb);
                if (nrm)
                {
                    m.SetTexture("_BumpMap", nrm);
                    m.EnableKeyword("_NORMALMAP");
                    m.SetFloat("_BumpScale", 1f);
                }
                if (tileMeters > 0) m.SetTextureScale("_BaseMap", new Vector2(size.x / tileMeters, size.y / tileMeters));
            }
            m.SetColor("_BaseColor", tint);
            m.SetFloat("_Smoothness", smooth);
            m.SetFloat("_Metallic", metal);
            Mats[key] = m;
            return m;
        }

        public static Material Solid(Color c, float smooth = 0.2f, float metal = 0f, Color emission = default)
        {
            string key = "solid" + c + smooth + metal + emission;
            if (Mats.TryGetValue(key, out var m)) return m;
            m = new Material(Lit);
            m.SetColor("_BaseColor", c);
            m.SetFloat("_Smoothness", smooth);
            m.SetFloat("_Metallic", metal);
            if (emission.maxColorComponent > 0)
            {
                m.EnableKeyword("_EMISSION");
                m.SetColor("_EmissionColor", emission);
            }
            Mats[key] = m;
            return m;
        }

        public static Material Particle(bool additive, Texture2D tex, Color tint)
        {
            string key = "p" + additive + tex.name + tint;
            if (Mats.TryGetValue(key, out var m)) return m;
            m = new Material(additive ? Additive : AlphaBlend);
            m.SetTexture("_MainTex", tex);
            m.SetColor("_TintColor", tint);
            m.renderQueue = 3000;
            Mats[key] = m;
            return m;
        }

        // ---------------------------------------------------------------------------------- geometry
        public static GameObject Box(string name, Transform parent, Vector3 pos, Vector3 size, Material mat, float yaw = 0, bool collider = true)
        {
            var go = GameObject.CreatePrimitive(PrimitiveType.Cube);
            go.name = name;
            go.transform.SetParent(parent, false);
            go.transform.localPosition = pos;
            go.transform.localRotation = Quaternion.Euler(0, yaw, 0);
            go.transform.localScale = size;
            go.GetComponent<Renderer>().sharedMaterial = mat;
            if (!collider) Object.Destroy(go.GetComponent<Collider>());
            return go;
        }

        public static GameObject Quad(string name, Transform parent, Vector3 pos, Vector2 size, Material mat, float yaw = 0)
        {
            var go = GameObject.CreatePrimitive(PrimitiveType.Quad);
            go.name = name;
            Object.Destroy(go.GetComponent<Collider>());
            go.transform.SetParent(parent, false);
            go.transform.localPosition = pos;
            go.transform.localRotation = Quaternion.Euler(90, yaw, 0);
            go.transform.localScale = new Vector3(size.x, size.y, 1);
            var r = go.GetComponent<Renderer>();
            r.sharedMaterial = mat;
            r.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;
            return go;
        }

        public static Transform FindDeep(Transform root, params string[] names)
        {
            foreach (var n in names)
            {
                var t = FindDeepOne(root, n);
                if (t) return t;
            }
            return null;
        }

        static Transform FindDeepOne(Transform t, string name)
        {
            if (t.name == name || t.name.EndsWith(":" + name)) return t;
            for (int i = 0; i < t.childCount; i++)
            {
                var r = FindDeepOne(t.GetChild(i), name);
                if (r) return r;
            }
            return null;
        }

        // ---------------------------------------------------------------------------------- textures
        static Texture2D _soft, _ring, _spark, _smoke, _splat, _white;

        public static Texture2D SoftDot => _soft ? _soft : (_soft = Radial("soft", 64, (d) => Mathf.Pow(Mathf.Clamp01(1 - d), 2.2f)));
        public static Texture2D Spark => _spark ? _spark : (_spark = Radial("spark", 64, (d) => Mathf.Pow(Mathf.Clamp01(1 - d), 6f)));
        public static Texture2D Ring => _ring ? _ring : (_ring = Radial("ring", 128, (d) =>
            Mathf.Clamp01(1 - Mathf.Abs(d - 0.9f) * 18f) + Mathf.Clamp01(0.9f - d) * 0.25f));
        public static Texture2D White
        {
            get
            {
                if (_white) return _white;
                _white = new Texture2D(4, 4) { name = "white" };
                var px = new Color[16];
                for (int i = 0; i < 16; i++) px[i] = Color.white;
                _white.SetPixels(px); _white.Apply();
                return _white;
            }
        }

        public static Texture2D Smoke
        {
            get
            {
                if (_smoke) return _smoke;
                int n = 128;
                _smoke = new Texture2D(n, n, TextureFormat.RGBA32, false) { name = "smoke", wrapMode = TextureWrapMode.Clamp };
                var px = new Color[n * n];
                for (int y = 0; y < n; y++)
                for (int x = 0; x < n; x++)
                {
                    float u = x / (float)n - 0.5f, v = y / (float)n - 0.5f;
                    float d = Mathf.Sqrt(u * u + v * v) * 2f;
                    float noise = Mathf.PerlinNoise(x * 0.06f, y * 0.06f) * 0.6f + Mathf.PerlinNoise(x * 0.15f + 9, y * 0.15f) * 0.4f;
                    float a = Mathf.Clamp01(1 - d) * Mathf.Lerp(0.4f, 1.2f, noise);
                    px[y * n + x] = new Color(1, 1, 1, Mathf.Clamp01(a * a * 1.4f));
                }
                _smoke.SetPixels(px); _smoke.Apply();
                return _smoke;
            }
        }

        public static Texture2D Splat
        {
            get
            {
                if (_splat) return _splat;
                int n = 128;
                _splat = new Texture2D(n, n, TextureFormat.RGBA32, false) { name = "splat", wrapMode = TextureWrapMode.Clamp };
                var px = new Color[n * n];
                for (int y = 0; y < n; y++)
                for (int x = 0; x < n; x++)
                {
                    float u = x / (float)n - 0.5f, v = y / (float)n - 0.5f;
                    float ang = Mathf.Atan2(v, u);
                    float r = 0.32f + 0.1f * Mathf.Sin(ang * 5) + 0.06f * Mathf.Sin(ang * 11 + 1) + Mathf.PerlinNoise(x * .1f, y * .1f) * 0.08f;
                    float d = Mathf.Sqrt(u * u + v * v);
                    float a = Mathf.Clamp01((r - d) * 25f);
                    px[y * n + x] = new Color(1, 1, 1, a * 0.85f);
                }
                _splat.SetPixels(px); _splat.Apply();
                return _splat;
            }
        }

        static Texture2D Radial(string name, int n, System.Func<float, float> f)
        {
            var t = new Texture2D(n, n, TextureFormat.RGBA32, false) { name = name, wrapMode = TextureWrapMode.Clamp };
            var px = new Color[n * n];
            for (int y = 0; y < n; y++)
            for (int x = 0; x < n; x++)
            {
                float u = (x + 0.5f) / n * 2 - 1, v = (y + 0.5f) / n * 2 - 1;
                px[y * n + x] = new Color(1, 1, 1, Mathf.Clamp01(f(Mathf.Sqrt(u * u + v * v))));
            }
            t.SetPixels(px); t.Apply();
            return t;
        }

        // ---------------------------------------------------------------------------------- UI sprites
        public static Sprite Icon(string name)
        {
            if (Sprites.TryGetValue("icon_" + name, out var s)) return s;
            s = Resources.Load<Sprite>("UI/Icons/" + name);
            Sprites["icon_" + name] = s;
            return s;
        }

        public static Sprite UISprite(string path)
        {
            if (Sprites.TryGetValue(path, out var s)) return s;
            s = Resources.Load<Sprite>(path);
            Sprites[path] = s;
            return s;
        }

        /// <summary>9-sliced rounded rectangle with an optional bevel highlight.</summary>
        public static Sprite RoundedRect(int radius = 12, bool bevel = false)
        {
            string key = "rr" + radius + bevel;
            if (Sprites.TryGetValue(key, out var s)) return s;
            int n = radius * 2 + 4;
            var t = new Texture2D(n, n, TextureFormat.RGBA32, false) { name = key, wrapMode = TextureWrapMode.Clamp, filterMode = FilterMode.Bilinear };
            var px = new Color[n * n];
            for (int y = 0; y < n; y++)
            for (int x = 0; x < n; x++)
            {
                float cx = Mathf.Clamp(x + 0.5f, radius, n - radius), cy = Mathf.Clamp(y + 0.5f, radius, n - radius);
                float d = Vector2.Distance(new Vector2(x + 0.5f, y + 0.5f), new Vector2(cx, cy));
                float a = Mathf.Clamp01(radius - d + 0.5f);
                float shade = 1f;
                if (bevel) shade = Mathf.Lerp(0.82f, 1.08f, y / (float)n);
                px[y * n + x] = new Color(shade, shade, shade, a);
            }
            t.SetPixels(px); t.Apply();
            s = Sprite.Create(t, new Rect(0, 0, n, n), new Vector2(0.5f, 0.5f), 100, 0, SpriteMeshType.FullRect,
                              new Vector4(radius + 1, radius + 1, radius + 1, radius + 1));
            Sprites[key] = s;
            return s;
        }

        public static Sprite Circle(int size = 128, float ringWidth = 0f)
        {
            string key = "circle" + size + ringWidth;
            if (Sprites.TryGetValue(key, out var s)) return s;
            var t = new Texture2D(size, size, TextureFormat.RGBA32, false) { name = key, wrapMode = TextureWrapMode.Clamp };
            var px = new Color[size * size];
            float r = size * 0.5f - 1;
            for (int y = 0; y < size; y++)
            for (int x = 0; x < size; x++)
            {
                float d = Vector2.Distance(new Vector2(x + 0.5f, y + 0.5f), new Vector2(size * 0.5f, size * 0.5f));
                float a = Mathf.Clamp01(r - d + 0.5f);
                if (ringWidth > 0) a *= Mathf.Clamp01(d - (r - ringWidth) + 0.5f);
                px[y * size + x] = new Color(1, 1, 1, a);
            }
            t.SetPixels(px); t.Apply();
            s = Sprite.Create(t, new Rect(0, 0, size, size), new Vector2(0.5f, 0.5f), 100);
            Sprites[key] = s;
            return s;
        }

        /// <summary>Angled "military plate" panel: rectangle with clipped corners (top-left and bottom-right).</summary>
        public static Sprite PlatePanel()
        {
            const string key = "plate";
            if (Sprites.TryGetValue(key, out var s)) return s;
            int n = 48, cut = 14;
            var t = new Texture2D(n, n, TextureFormat.RGBA32, false) { name = key, wrapMode = TextureWrapMode.Clamp };
            var px = new Color[n * n];
            for (int y = 0; y < n; y++)
            for (int x = 0; x < n; x++)
            {
                bool clipTL = x + (n - 1 - y) < cut;
                bool clipBR = (n - 1 - x) + y < cut;
                float a = clipTL || clipBR ? 0f : 1f;
                bool border = x < 2 || y < 2 || x > n - 3 || y > n - 3 ||
                              Mathf.Abs(x + (n - 1 - y) - cut) < 1.5f || Mathf.Abs((n - 1 - x) + y - cut) < 1.5f;
                float shade = border ? 1.6f : 1f;
                px[y * n + x] = new Color(shade, shade, shade, a);
            }
            t.SetPixels(px); t.Apply();
            s = Sprite.Create(t, new Rect(0, 0, n, n), new Vector2(0.5f, 0.5f), 100, 0, SpriteMeshType.FullRect,
                              new Vector4(cut + 2, cut + 2, cut + 2, cut + 2));
            Sprites[key] = s;
            return s;
        }

        public static void ClearCaches()
        {
            // Models and materials survive world rebuilds; nothing to do but keep the hook explicit.
        }
    }
}
