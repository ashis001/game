using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Rendering;

namespace ZombieExpress
{
    /// <summary>
    /// Draws thousands of grass tufts and weeds with GPU instancing (no GameObjects per plant).
    /// Instances are bucketed into 16 m cells; each frame only cells inside the camera frustum and
    /// draw distance are submitted, and <see cref="Density"/> thins every cell evenly on lower quality.
    /// </summary>
    public class InstancedScatter : MonoBehaviour
    {
        /// <summary>0..1 share of instances drawn (set from the quality setting).</summary>
        public static float Density = 1f;
        public float MaxDistance = 80f;         // grass and weeds
        public float TreeDistance = 130f;
        const float CellSize = 16f;
        const int Batch = 1023;

        class Part { public Mesh Mesh; public int Sub; public Material Mat; public Matrix4x4 Local; }
        class Kind { public string Model; public bool Shadow, Only, Tree; public List<Part> Parts = new List<Part>(); }
        class Cell
        {
            public Bounds Bounds;
            public bool HasBounds;
            // per kind, per part: final matrices split in batches of <= 1023
            public readonly Dictionary<Kind, List<Matrix4x4>> Raw = new Dictionary<Kind, List<Matrix4x4>>();
            public readonly List<(Kind kind, Part part, Matrix4x4[][] batches, int count)> Draws =
                new List<(Kind, Part, Matrix4x4[][], int)>();
        }

        readonly Dictionary<Vector2Int, Cell> _cells = new Dictionary<Vector2Int, Cell>();
        readonly List<Cell> _cellList = new List<Cell>();
        readonly Plane[] _planes = new Plane[6];
        static readonly Dictionary<Material, Material> InstancedMats = new Dictionary<Material, Material>();
        public int InstanceCount { get; private set; }

        public static InstancedScatter Create(Transform parent, StationLayout.ScatterDef[] defs)
        {
            var go = new GameObject("Foliage");
            go.transform.SetParent(parent, false);
            var s = go.AddComponent<InstancedScatter>();
            if (defs != null) foreach (var d in defs) s.Add(d);
            s.Finish();
            return s;
        }

        void Add(StationLayout.ScatterDef def)
        {
            var kind = BuildKind(def.m, def.shadow, def.only);
            if (kind == null || def.d == null) return;
            for (int i = 0; i + 4 < def.d.Length; i += 5)
            {
                var pos = new Vector3(def.d[i], def.d[i + 1], def.d[i + 2]);
                var m = Matrix4x4.TRS(pos, Quaternion.Euler(0, def.d[i + 3], 0), Vector3.one * def.d[i + 4]);
                var key = new Vector2Int(Mathf.FloorToInt(pos.x / CellSize), Mathf.FloorToInt(pos.z / CellSize));
                if (!_cells.TryGetValue(key, out var cell)) { cell = new Cell(); _cells[key] = cell; _cellList.Add(cell); }
                if (!cell.Raw.TryGetValue(kind, out var list)) { list = new List<Matrix4x4>(); cell.Raw[kind] = list; }
                list.Add(m);
                var b = new Bounds(pos + Vector3.up * def.d[i + 4] * 0.5f, Vector3.one * Mathf.Max(1f, def.d[i + 4] * 1.6f));
                if (cell.HasBounds) cell.Bounds.Encapsulate(b); else { cell.Bounds = b; cell.HasBounds = true; }
                InstanceCount++;
            }
        }

        void Finish()
        {
            foreach (var cell in _cellList)
                foreach (var kv in cell.Raw)
                    foreach (var part in kv.Key.Parts)
                    {
                        var src = kv.Value;
                        int nb = (src.Count + Batch - 1) / Batch;
                        var batches = new Matrix4x4[nb][];
                        for (int b = 0; b < nb; b++)
                        {
                            int n = Mathf.Min(Batch, src.Count - b * Batch);
                            batches[b] = new Matrix4x4[n];
                            for (int k = 0; k < n; k++) batches[b][k] = src[b * Batch + k] * part.Local;
                        }
                        cell.Draws.Add((kv.Key, part, batches, src.Count));
                    }
        }

        static readonly Dictionary<string, Kind> Kinds = new Dictionary<string, Kind>();

        /// <summary>Meshes of a model normalised to 1 m tall with the origin at the foot (Tools/convert_polyhaven.py
        /// and Tools/build_foliage.py already export them that way; the bounds pass makes it robust anyway).</summary>
        static Kind BuildKind(string model, bool shadow, bool only)
        {
            string key = model + (shadow ? "#s" : "") + (only ? "#o" : "");
            if (Kinds.TryGetValue(key, out var k)) return k;
            var prefab = Art.ModelPrefab(model);
            if (prefab == null) { Kinds[key] = null; return null; }
            k = new Kind { Model = model, Shadow = shadow, Only = only, Tree = model.StartsWith("TREE_") };
            var toRoot = prefab.transform.worldToLocalMatrix;
            bool any = false;
            var bounds = new Bounds();
            foreach (var mf in prefab.GetComponentsInChildren<MeshFilter>(true))
            {
                var mr = mf.GetComponent<MeshRenderer>();
                if (mr == null || mf.sharedMesh == null) continue;
                var local = toRoot * mf.transform.localToWorldMatrix;
                var mb = mf.sharedMesh.bounds;
                for (int c = 0; c < 8; c++)
                {
                    var corner = mb.center + Vector3.Scale(mb.extents, new Vector3((c & 1) == 0 ? -1 : 1, (c & 2) == 0 ? -1 : 1, (c & 4) == 0 ? -1 : 1));
                    var w = local.MultiplyPoint3x4(corner);
                    if (!any) { bounds = new Bounds(w, Vector3.zero); any = true; } else bounds.Encapsulate(w);
                }
                var mats = mr.sharedMaterials;
                for (int s = 0; s < mf.sharedMesh.subMeshCount; s++)
                {
                    var src = mats.Length > 0 ? mats[Mathf.Min(s, mats.Length - 1)] : null;
                    if (src == null) continue;
                    k.Parts.Add(new Part { Mesh = mf.sharedMesh, Sub = s, Mat = Foliage(src, k), Local = local });
                }
            }
            if (!any) { Kinds[key] = null; return null; }
            float h = Mathf.Max(0.01f, bounds.size.y);
            var norm = Matrix4x4.Scale(Vector3.one / h) * Matrix4x4.Translate(new Vector3(-bounds.center.x, -bounds.min.y, -bounds.center.z));
            foreach (var p in k.Parts) p.Local = norm * p.Local;
            Kinds[key] = k;
            return k;
        }

        static Shader _foliage;

        /// <summary>Same textures and tint as the imported material, on the wind shader (ZE/Foliage).</summary>
        static Material Foliage(Material src, Kind k)
        {
            if (InstancedMats.TryGetValue(src, out var m)) return m;
            if (_foliage == null) _foliage = Shader.Find("ZE/Foliage");
            if (_foliage == null) { m = new Material(src); }
            else
            {
                m = new Material(_foliage) { name = src.name + "_wind" };
                if (src.HasProperty("_BaseMap")) m.SetTexture("_BaseMap", src.GetTexture("_BaseMap"));
                if (src.HasProperty("_BaseColor")) m.SetColor("_BaseColor", src.GetColor("_BaseColor"));
                bool bark = src.name.Contains("Bark"), grass = src.name.Contains("Grass"), leaves = src.name.Contains("Leaves");
                bool bush = k.Model.Contains("Bush") || k.Model.Contains("Shrub"), litter = k.Model.Contains("Litter");
                // bark and leaves of one tree share the same lean, so the crown stays on its branches
                m.SetFloat("_Bend", k.Tree ? 0.03f : litter ? 0f : bush ? 0.09f : 0.38f);
                m.SetFloat("_Flutter", bark || litter ? 0f : leaves ? 0.05f : 0.01f);
                m.SetFloat("_Cutoff", 0.4f   /* opaque textures read alpha 1 and are unaffected */);
                m.SetFloat("_Translucency", bark ? 0f : 0.55f);
                m.SetFloat("_UpNormal", grass ? 0.6f : 0f);
            }
            m.enableInstancing = true;
            InstancedMats[src] = m;
            return m;
        }

        public static void ClearCaches()
        {
            Kinds.Clear();
            foreach (var m in InstancedMats.Values) if (m) Destroy(m);
            InstancedMats.Clear();
        }

        void Update()
        {
            var cam = CameraRig.I != null ? CameraRig.I.Cam : Camera.main;
            if (cam == null) return;
            GeometryUtility.CalculateFrustumPlanes(cam, _planes);
            Vector3 cp = cam.transform.position;
            float maxSq = MaxDistance * MaxDistance;
            float density = Mathf.Clamp01(Density);
            int layer = gameObject.layer;
            foreach (var cell in _cellList)
            {
                float distSq = (cell.Bounds.ClosestPoint(cp) - cp).sqrMagnitude;
                if (distSq > TreeDistance * TreeDistance) continue;
                bool visible = GeometryUtility.TestPlanesAABB(_planes, cell.Bounds);
                // a cell outside the view still matters if its trees throw shade into it (the low sun reaches ~30 m)
                var reach = cell.Bounds;
                reach.Expand(new Vector3(60f, 0, 60f));
                bool shades = visible || GeometryUtility.TestPlanesAABB(_planes, reach);
                if (!shades) continue;
                foreach (var d in cell.Draws)
                {
                    if (!(visible || d.kind.Tree) || (!d.kind.Tree && distSq > maxSq)) continue;
                    var rp = new RenderParams(d.part.Mat)
                    {
                        layer = layer,
                        receiveShadows = true,
                        shadowCastingMode = d.kind.Only ? ShadowCastingMode.ShadowsOnly : d.kind.Shadow ? ShadowCastingMode.On : ShadowCastingMode.Off,
                        worldBounds = cell.Bounds
                    };
                    int budget = d.kind.Tree ? d.count : Mathf.CeilToInt(d.count * density);   // trees are never thinned
                    for (int b = 0; b < d.batches.Length && budget > 0; b++)
                    {
                        int n = Mathf.Min(budget, d.batches[b].Length);
                        Graphics.RenderMeshInstanced(rp, d.part.Mesh, d.part.Sub, d.batches[b], n);
                        budget -= n;
                    }
                }
            }
        }
    }

    /// <summary>
    /// Tree impostors: camera-facing cards rendered from the Poly Haven trees (Tools/convert_polyhaven.py),
    /// which are millions of triangles each. Cards turn only around Y and only when the camera yaw changes.
    /// </summary>
    public class ImpostorCards : MonoBehaviour
    {
        readonly List<Transform> _cards = new List<Transform>();
        float _lastYaw = float.NaN;
        static Mesh _quad;
        static readonly Dictionary<string, Material> CardMats = new Dictionary<string, Material>();

        public static ImpostorCards Create(Transform parent, StationLayout.CardDef[] defs)
        {
            var go = new GameObject("TreeCards");
            go.transform.SetParent(parent, false);
            var ic = go.AddComponent<ImpostorCards>();
            if (defs == null) return ic;
            var mpb = new MaterialPropertyBlock();
            foreach (var d in defs)
            {
                var mat = CardMaterial(d.tex, out var tex);
                if (mat == null) continue;
                float w = d.h * tex.width / Mathf.Max(1f, tex.height);
                var card = new GameObject("tree_" + d.tex);
                card.transform.SetParent(go.transform, false);
                card.transform.position = StationLayout.V3(d.p);
                card.transform.localScale = new Vector3(w, d.h, 1f);
                card.AddComponent<MeshFilter>().sharedMesh = Quad;
                var mr = card.AddComponent<MeshRenderer>();
                mr.sharedMaterial = mat;
                mr.shadowCastingMode = ShadowCastingMode.Off;
                mr.receiveShadows = false;
                mpb.SetColor("_BaseColor", StationLayout.Col(d.tint));
                mr.SetPropertyBlock(mpb);
                ic._cards.Add(card.transform);
            }
            return ic;
        }

        /// <summary>Unit card, pivot at the bottom centre, facing -Z (toward a camera looking down +Z);
        /// normals tilted up so the trees take the sky light like a canopy.</summary>
        static Mesh Quad
        {
            get
            {
                if (_quad) return _quad;
                _quad = new Mesh { name = "impostor_card" };
                _quad.vertices = new[] { new Vector3(-0.5f, 0, 0), new Vector3(0.5f, 0, 0), new Vector3(0.5f, 1, 0), new Vector3(-0.5f, 1, 0) };
                _quad.uv = new[] { new Vector2(0, 0), new Vector2(1, 0), new Vector2(1, 1), new Vector2(0, 1) };
                var n = new Vector3(0, 0.55f, -0.83f).normalized;
                _quad.normals = new[] { n, n, n, n };
                _quad.tangents = new[] { new Vector4(1, 0, 0, 1), new Vector4(1, 0, 0, 1), new Vector4(1, 0, 0, 1), new Vector4(1, 0, 0, 1) };
                _quad.triangles = new[] { 0, 3, 2, 0, 2, 1 };
                _quad.RecalculateBounds();
                return _quad;
            }
        }

        static Material CardMaterial(string texName, out Texture2D tex)
        {
            tex = Resources.Load<Texture2D>("Textures/Impostors/" + texName);
            if (tex == null) { Debug.LogWarning("[Art] Missing impostor: " + texName); return null; }
            if (CardMats.TryGetValue(texName, out var m)) return m;
            m = new Material(Art.Lit) { name = "Impostor_" + texName, enableInstancing = true };
            m.SetTexture("_BaseMap", tex);
            m.SetFloat("_AlphaClip", 1f);
            m.SetFloat("_Cutoff", 0.45f);
            m.EnableKeyword("_ALPHATEST_ON");
            m.SetFloat("_Cull", 0f);
            m.SetFloat("_Smoothness", 0.04f);
            m.SetFloat("_EnvironmentReflections", 0f);
            m.EnableKeyword("_ENVIRONMENTREFLECTIONS_OFF");
            m.renderQueue = (int)RenderQueue.AlphaTest;
            CardMats[texName] = m;
            return m;
        }

        public static void ClearCaches()
        {
            foreach (var m in CardMats.Values) if (m) Destroy(m);
            CardMats.Clear();
        }

        void LateUpdate()
        {
            var cam = CameraRig.I != null ? CameraRig.I.Cam : Camera.main;
            if (cam == null) return;
            float yaw = cam.transform.eulerAngles.y;
            if (!float.IsNaN(_lastYaw) && Mathf.Abs(Mathf.DeltaAngle(yaw, _lastYaw)) < 0.5f) return;
            _lastYaw = yaw;
            var rot = Quaternion.Euler(0, yaw, 0);
            foreach (var t in _cards) t.rotation = rot;
        }
    }
}
