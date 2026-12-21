using System.Collections;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

namespace ZombieExpress
{
    /// <summary>
    /// Angled top-down camera: fixed pitch/yaw, critically damped follow with aim look-ahead,
    /// zoom, level bounds, trauma shake (game-feel skill) and hit-stop. Also owns the
    /// post-processing volume (tonemapping, bloom, colour grading, vignette).
    /// </summary>
    public class CameraRig : MonoBehaviour
    {
        public static CameraRig I;
        public Camera Cam { get; private set; }
        public Transform Target;
        public Vector3 LookAhead;
        public float Pitch = 41f, Yaw = -72f, Distance = 33f;   // overwritten from the level data (ApplyFraming)
        public float MinDist = 18f, MaxDist = 42f;
        public Rect Bounds = new Rect(-30, -50, 64, 100);
        public bool Cinematic;
        /// <summary>Framing offset from the player toward the tracks, so the train and treeline stay in view.</summary>
        public Vector3 Bias;
        Vector3 _focus, _vel;
        float _trauma;
        Vector3 _shakeOffset;
        Volume _volume;
        ColorAdjustments _color;
        Vignette _vignette;
        Bloom _bloom;
        ShadowsMidtonesHighlights _smh;
        float _baseVignette = 0.26f;
        float _hurtFlash;
        float _emphasis;   // boss / brute emphasis zoom

        public static CameraRig Create(Transform parent)
        {
            var go = new GameObject("CameraRig");
            go.transform.SetParent(parent, false);
            I = go.AddComponent<CameraRig>();
            var camGo = new GameObject("MainCamera");
            camGo.tag = "MainCamera";
            camGo.transform.SetParent(go.transform, false);
            I.Cam = camGo.AddComponent<Camera>();
            I.Cam.fieldOfView = 38f;
            I.Cam.nearClipPlane = 0.5f;
            I.Cam.farClipPlane = 220f;
            I.Cam.clearFlags = CameraClearFlags.SolidColor;
            camGo.AddComponent<AudioListener>();
            var data = I.Cam.GetUniversalAdditionalCameraData();
            data.renderPostProcessing = true;
            data.antialiasing = AntialiasingMode.FastApproximateAntialiasing;
            data.renderShadows = true;
            I.BuildVolume();
            return I;
        }

        void BuildVolume()
        {
            var vgo = new GameObject("PostFX");
            vgo.transform.SetParent(transform, false);
            _volume = vgo.AddComponent<Volume>();
            _volume.isGlobal = true;
            _volume.priority = 10;
            var p = ScriptableObject.CreateInstance<VolumeProfile>();
            var tm = p.Add<Tonemapping>(true);
            // Neutral keeps the soft overcast roll-off the level was graded with (Tools/preview_station.py uses AgX)
            tm.mode.Override(TonemappingMode.Neutral);
            var bloom = _bloom = p.Add<Bloom>(true);
            bloom.threshold.Override(1.05f);
            bloom.intensity.Override(0.65f);
            bloom.scatter.Override(0.65f);
            _color = p.Add<ColorAdjustments>(true);
            _color.postExposure.Override(0.35f);
            _color.contrast.Override(14f);
            _color.saturation.Override(-4f);
            _color.colorFilter.Override(new Color(1f, 0.98f, 0.95f));
            var smh = _smh = p.Add<ShadowsMidtonesHighlights>(true);
            smh.shadows.Override(new Vector4(0.92f, 0.98f, 1.06f, 0f));     // cool teal shadows
            smh.highlights.Override(new Vector4(1.06f, 1.0f, 0.92f, 0f));   // warm highlights
            _vignette = p.Add<Vignette>(true);
            _vignette.intensity.Override(0.26f);
            _vignette.smoothness.Override(0.45f);
            _vignette.color.Override(Color.black);
            _volume.profile = p;
        }

        public void SetGrade(float exposure, Color filter, float saturation)
        {
            if (_color == null) return;
            _color.postExposure.Override(exposure);
            _color.colorFilter.Override(filter);
            _color.saturation.Override(saturation);
        }

        /// <summary>Lighting-matched grade from the level data (exposure, contrast, split toning, bloom, vignette).</summary>
        public void ApplyEnv(StationLayout.EnvDef e)
        {
            if (e == null || _color == null) return;
            _color.postExposure.Override(e.exposure);
            _color.contrast.Override(e.contrast);
            _color.saturation.Override(e.saturation);
            if (e.filter != null && e.filter.Length >= 3) _color.colorFilter.Override(StationLayout.Col(e.filter));
            if (_smh != null && e.shadowsTone != null && e.shadowsTone.Length >= 3)
                _smh.shadows.Override(new Vector4(e.shadowsTone[0], e.shadowsTone[1], e.shadowsTone[2], 0f));
            if (_smh != null && e.highlightsTone != null && e.highlightsTone.Length >= 3)
                _smh.highlights.Override(new Vector4(e.highlightsTone[0], e.highlightsTone[1], e.highlightsTone[2], 0f));
            if (_bloom != null) _bloom.intensity.Override(e.bloom);
            _baseVignette = e.vignette;
            if (_vignette != null) _vignette.intensity.Override(_baseVignette);
        }

        /// <summary>Framing from the level data (pitch, yaw, distance, field of view).</summary>
        public void ApplyFraming(StationLayout.CamDef c)
        {
            if (c == null || c.dist <= 0) return;
            Pitch = c.pitch;
            Yaw = c.yaw;
            Distance = c.dist;
            Bias = StationLayout.V3(c.bias);
            MaxDist = Mathf.Max(MaxDist, c.dist + 8f);
            MinDist = Mathf.Min(MinDist, c.dist - 12f);
            if (c.fov > 1f) Cam.fieldOfView = c.fov;
        }

        public void SetPostEnabled(bool on)
        {
            var data = Cam.GetUniversalAdditionalCameraData();
            data.renderPostProcessing = on;
        }

        public void Snap()
        {
            if (Target) _focus = Target.position + (Cinematic ? Vector3.zero : Bias);
            _vel = Vector3.zero;
            Apply();
        }

        public void AddTrauma(float t)
        {
            if (!SaveSystem.Data.settings.screenShake) t *= 0.25f;
            _trauma = Mathf.Min(1f, _trauma + t);
        }

        public void HurtFlash() => _hurtFlash = 1f;
        public void Emphasis(float amount) => _emphasis = Mathf.Max(_emphasis, amount);

        public static void HitStop(float seconds)
        {
            if (I == null || seconds <= 0) return;
            I.StartCoroutine(I.HitStopRoutine(seconds));
        }

        IEnumerator HitStopRoutine(float s)
        {
            if (Time.timeScale < 0.5f) yield break;
            Time.timeScale = 0.06f;
            yield return new WaitForSecondsRealtime(s);
            if (GameBoot.I != null && GameBoot.I.State == GameState.Playing) Time.timeScale = 1f;
            else if (Time.timeScale < 0.5f && (GameBoot.I == null || GameBoot.I.State != GameState.Paused)) Time.timeScale = 1f;
        }

        void LateUpdate()
        {
            float dt = Time.unscaledDeltaTime;
            Distance = Mathf.Clamp(Distance - GameInput.ZoomDelta * 1.5f, MinDist, MaxDist);
            _emphasis = Mathf.MoveTowards(_emphasis, 0, dt * 0.25f);
            if (Target)
            {
                Vector3 goal = Target.position + (Cinematic ? Vector3.zero : LookAhead + Bias);
                if (!Cinematic)
                {
                    goal.x = Mathf.Clamp(goal.x, Bounds.xMin + 8, Bounds.xMax - 8);
                    goal.z = Mathf.Clamp(goal.z, Bounds.yMin + 6, Bounds.yMax - 6);
                }
                _focus = Vector3.SmoothDamp(_focus, goal, ref _vel, Cinematic ? 0.6f : 0.18f, Mathf.Infinity, Time.deltaTime);
            }
            // trauma shake: offset ~ trauma^2, decays on real time so hit-stop does not freeze it
            _trauma = Mathf.Max(0, _trauma - dt * 1.4f);
            float s = _trauma * _trauma;
            float tt = Time.unscaledTime * 22f;
            _shakeOffset = new Vector3(Mathf.PerlinNoise(tt, 0) - 0.5f, Mathf.PerlinNoise(0, tt) - 0.5f, Mathf.PerlinNoise(tt, tt) - 0.5f) * 1.2f * s;
            Apply();

            _hurtFlash = Mathf.MoveTowards(_hurtFlash, 0, dt * 2.2f);
            if (_vignette != null)
            {
                _vignette.intensity.Override(_baseVignette + _hurtFlash * 0.25f);
                _vignette.color.Override(Color.Lerp(Color.black, new Color(0.55f, 0.02f, 0.02f), _hurtFlash));
            }
        }

        void Apply()
        {
            Quaternion rot = Quaternion.Euler(Pitch, Yaw, 0);
            float d = Distance * (1f + _emphasis * 0.18f);
            Cam.transform.position = _focus + rot * new Vector3(0, 0, -d) + _shakeOffset;
            Cam.transform.rotation = rot;
        }

        /// <summary>Ground point under a screen position (y = height plane).</summary>
        public bool ScreenToGround(Vector2 screen, float height, out Vector3 hit)
        {
            Ray r = Cam.ScreenPointToRay(screen);
            var plane = new Plane(Vector3.up, new Vector3(0, height, 0));
            if (plane.Raycast(r, out float enter)) { hit = r.GetPoint(enter); return true; }
            hit = Vector3.zero;
            return false;
        }

        /// <summary>Converts a stick/joystick vector (screen space) into a world direction on the ground.</summary>
        public Vector3 ScreenDirToWorld(Vector2 v)
        {
            Vector3 fwd = Quaternion.Euler(0, Yaw, 0) * Vector3.forward;
            Vector3 right = Quaternion.Euler(0, Yaw, 0) * Vector3.right;
            return right * v.x + fwd * v.y;
        }
    }
}
