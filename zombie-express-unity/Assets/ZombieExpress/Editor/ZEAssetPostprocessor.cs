using UnityEditor;
using UnityEngine;

namespace ZombieExpress.EditorTools
{
    /// <summary>
    /// Import rules for everything under Assets/ZombieExpress/Resources:
    /// characters get Legacy animation (driven by code), static models get none,
    /// normal maps are flagged, UI textures become sprites, and the Blender
    /// materials (ZE_*) get their tint / roughness / metal values back.
    /// </summary>
    public class ZEAssetPostprocessor : AssetPostprocessor
    {
        const string Root = "Assets/ZombieExpress/Resources/";

        static bool IsCharacter(string path) =>
            path.Contains("/Models/Survivor/") || path.Contains("/Models/Zombie");

        void OnPreprocessModel()
        {
            if (!assetPath.StartsWith(Root)) return;
            var mi = (ModelImporter)assetImporter;
            mi.importCameras = false;
            mi.importLights = false;
            mi.isReadable = false;
            mi.meshCompression = ModelImporterMeshCompression.Low;
            mi.importBlendShapes = false;
            mi.materialImportMode = ModelImporterMaterialImportMode.ImportViaMaterialDescription;
            mi.materialSearch = ModelImporterMaterialSearch.Local;
            if (IsCharacter(assetPath))
            {
                mi.animationType = ModelImporterAnimationType.Legacy;
                mi.importAnimation = true;
                mi.animationWrapMode = WrapMode.Loop;
                mi.animationCompression = ModelImporterAnimationCompression.KeyframeReductionAndCompression;
            }
            else
            {
                mi.animationType = ModelImporterAnimationType.None;
                mi.importAnimation = false;
            }
        }

        void OnPreprocessTexture()
        {
            if (!assetPath.StartsWith(Root)) return;
            var ti = (TextureImporter)assetImporter;
            string lower = assetPath.ToLowerInvariant();
            if (lower.Contains("/ui/"))
            {
                ti.textureType = TextureImporterType.Sprite;
                ti.spriteImportMode = SpriteImportMode.Single;
                ti.mipmapEnabled = false;
                ti.alphaIsTransparency = true;
                ti.maxTextureSize = 256;
                return;
            }
            if (lower.Contains("/resources/data/"))
            {
                // level data (terrain splat weights): read on the CPU, exact values
                ti.textureType = TextureImporterType.Default;
                ti.isReadable = true;
                ti.sRGBTexture = false;
                ti.mipmapEnabled = false;
                ti.textureCompression = TextureImporterCompression.Uncompressed;
                ti.npotScale = TextureImporterNPOTScale.None;
                ti.maxTextureSize = 2048;
                return;
            }
            if (lower.Contains("/textures/impostors/"))
            {
                // tree cards: alpha-clipped, clamped so neighbouring edges never bleed in
                ti.alphaIsTransparency = true;
                ti.alphaSource = TextureImporterAlphaSource.FromInput;
                ti.wrapMode = TextureWrapMode.Clamp;
                ti.mipmapEnabled = true;
                ti.maxTextureSize = 512;
                return;
            }
            if (lower.Contains("/textures/fx/"))
            {
                ti.alphaIsTransparency = true;
                ti.wrapMode = TextureWrapMode.Clamp;
                ti.maxTextureSize = 512;
                return;
            }
            if (lower.Contains("leaf_atlas_albedo"))
            {
                ti.alphaIsTransparency = true;
                ti.mipMapsPreserveCoverage = true;       // distant crowns keep their density
                ti.alphaTestReferenceValue = 0.4f;
            }
            if (lower.Contains("grass_atlas") || lower.Contains("leaf_atlas")) ti.wrapMode = TextureWrapMode.Clamp;
            if (lower.Contains("_colorpalette"))
            {
                // flat palette swatches: no filtering or mips, or neighbouring colours bleed together
                ti.filterMode = FilterMode.Point;
                ti.mipmapEnabled = false;
                ti.textureCompression = TextureImporterCompression.Uncompressed;
            }
            if (lower.Contains("_normal") || lower.Contains("_nor_gl") || lower.Contains("normal."))
                ti.textureType = TextureImporterType.NormalMap;
            if (lower.Contains("_rough") || lower.Contains("_arm_"))
                ti.sRGBTexture = false;
            if (lower.Contains("_mask.")) ti.sRGBTexture = false;
            ti.maxTextureSize = lower.Contains("/models/armoredlocomotive/") ? 2048 : 1024;   // hero model: one atlas for everything
            ti.anisoLevel = 4;
        }

        void OnPostprocessMaterial(Material m)
        {
            if (!assetPath.StartsWith(Root)) return;
            string n = m.name;
            SetFloat(m, "_Smoothness", 0.22f);
            SetFloat(m, "_Metallic", 0f);

            // Materials authored in Tools/build_train_assets.py / build_foliage.py: values from the shared table
            if (n.StartsWith("ZE_") && Table.TryGetValue(n.Substring(3), out var e))
            {
                Tint(m, e.Color, e.smooth, e.metal);
                if (e.emission != null && e.emission.Length >= 3)
                {
                    m.EnableKeyword("_EMISSION");
                    m.SetColor("_EmissionColor", new Color(e.emission[0], e.emission[1], e.emission[2]));
                    m.globalIlluminationFlags = MaterialGlobalIlluminationFlags.RealtimeEmissive;
                }
                if (e.twoSided) TwoSided(m);
                if (!string.IsNullOrEmpty(e.maps)) BakedMaps(m, Root + "Models/" + e.maps);
            }
            // Poly Haven foliage: thin leaves and blades must render from both sides
            if (assetPath.Contains("/Models/FOL_")) TwoSided(m);

            switch (n)
            {
                // Survivor (Quaternius SWAT) recoloured into a railway mechanic outfit
                case "Swat": Tint(m, new Color(0.3f, 0.32f, 0.18f), 0.15f, 0f); break;
                case "Swat_Black": Tint(m, new Color(0.24f, 0.15f, 0.08f), 0.2f, 0f); break;
                case "Visor": Tint(m, new Color(0.05f, 0.05f, 0.05f), 0.85f, 0.4f); break;
                case "Skin": Tint(m, new Color(0.75f, 0.52f, 0.36f), 0.25f, 0f); break;
            }

            // Flat vertex-colour models (Polyfork) converted to per-colour materials: weather them.
            int c = n.IndexOf("_c", System.StringComparison.Ordinal);
            if (c > 0 && m.HasProperty("_BaseColor") && !n.StartsWith("ZE_"))
            {
                Color col = m.GetColor("_BaseColor");
                float g = col.grayscale;
                Color weathered = Color.Lerp(col, new Color(g, g * 0.97f, g * 0.92f), 0.45f) * 0.82f;
                weathered.a = 1f;
                m.SetColor("_BaseColor", weathered);
                SetFloat(m, "_Smoothness", 0.15f);
            }
        }

        /// <summary>Editing ze_materials.json drops the cached table; reimport the models
        /// (Assets > Reimport on Resources/Models) to push new values into their materials.</summary>
        static void OnPostprocessAllAssets(string[] imported, string[] deleted, string[] moved, string[] movedFrom)
        {
            foreach (var a in imported)
                if (a == TablePath) { _table = null; Debug.Log("[ZE] Material table changed: reimport Resources/Models to apply it."); }
        }

        /// <summary>Baked atlas of a hero model: colour, relief, and metallic (R) + smoothness (A).</summary>
        void BakedMaps(Material m, string path)
        {
            Texture2D Load(string suffix)
            {
                string file = path + suffix;
                context.DependsOnArtifact(file);      // textures import first; a re-bake reimports the model
                var t = AssetDatabase.LoadAssetAtPath<Texture2D>(file);
                if (t == null) Debug.LogWarning("[ZE] Missing baked map " + file);
                return t;
            }
            var albedo = Load("_albedo.png"); var normal = Load("_normal.png"); var mask = Load("_mask.png");
            if (albedo != null && m.HasProperty("_BaseMap")) m.SetTexture("_BaseMap", albedo);
            if (normal != null && m.HasProperty("_BumpMap")) { m.SetTexture("_BumpMap", normal); m.EnableKeyword("_NORMALMAP"); }
            if (mask != null && m.HasProperty("_MetallicGlossMap")) { m.SetTexture("_MetallicGlossMap", mask); m.EnableKeyword("_METALLICSPECGLOSSMAP"); }
        }

        static void TwoSided(Material m)
        {
            if (m.HasProperty("_Cull")) m.SetFloat("_Cull", 0f);
            m.doubleSidedGI = true;
        }

        // ---------------------------------------------------------------------- shared material table
        [System.Serializable] class MatEntry
        {
            public string name, tex, maps;
            public float[] tint;
            public float smooth, metal, tile;
            public float[] emission;
            public bool twoSided;
            public Color Color => tint != null && tint.Length >= 3 ? new Color(tint[0], tint[1], tint[2]).gamma : Color.white;   // table is linear
        }
        [System.Serializable] class MatTable { public MatEntry[] materials; }

        const string TablePath = "Assets/ZombieExpress/Editor/ze_materials.json";
        static System.Collections.Generic.Dictionary<string, MatEntry> _table;

        /// <summary>Editor/ze_materials.json, shared with the Blender builder and preview.</summary>
        static System.Collections.Generic.Dictionary<string, MatEntry> Table
        {
            get
            {
                if (_table != null) return _table;
                _table = new System.Collections.Generic.Dictionary<string, MatEntry>();
                if (!System.IO.File.Exists(TablePath)) { Debug.LogWarning("[ZE] Missing " + TablePath); return _table; }
                var t = JsonUtility.FromJson<MatTable>(System.IO.File.ReadAllText(TablePath));
                if (t != null && t.materials != null)
                    foreach (var e in t.materials) if (!string.IsNullOrEmpty(e.name)) _table[e.name] = e;
                return _table;
            }
        }

        static void Tint(Material m, Color c, float smooth, float metal)
        {
            if (m.HasProperty("_BaseColor")) m.SetColor("_BaseColor", c);
            if (m.HasProperty("_Color")) m.SetColor("_Color", c);
            SetFloat(m, "_Smoothness", smooth);
            SetFloat(m, "_Metallic", metal);
        }

        static void SetFloat(Material m, string prop, float v)
        {
            if (m.HasProperty(prop)) m.SetFloat(prop, v);
        }
    }
}
