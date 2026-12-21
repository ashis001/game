using System.Collections.Generic;
using UnityEngine;

namespace ZombieExpress
{
    /// <summary>
    /// Procedurally synthesised sound effects and layered music (no external audio files).
    /// Pooled 3D sources with distance attenuation, plus two music layers (explore / combat)
    /// that crossfade with combat intensity, and ambient wind / train loops.
    /// </summary>
    public class AudioKit : MonoBehaviour
    {
        public static AudioKit I;
        const int Rate = 44100;
        readonly Dictionary<string, AudioClip> _clips = new Dictionary<string, AudioClip>();
        readonly List<AudioSource> _pool = new List<AudioSource>();
        int _next;
        AudioSource _musicCalm, _musicTense, _wind, _engine;
        float _intensity, _intensityTarget;

        public static void Init(Transform parent)
        {
            if (I != null) return;
            var go = new GameObject("AudioKit");
            DontDestroyOnLoad(go);
            I = go.AddComponent<AudioKit>();
            I.Build();
        }

        void Build()
        {
            // pooled sources live on child objects so they can be positioned in 3D
            for (int i = 0; i < 28; i++)
            {
                var c = new GameObject("sfx" + i);
                c.transform.SetParent(transform);
                var s = c.AddComponent<AudioSource>();
                s.playOnAwake = false;
                s.rolloffMode = AudioRolloffMode.Linear;
                s.minDistance = 6f;
                s.maxDistance = 60f;
                s.dopplerLevel = 0;
                _pool.Add(s);
            }

            Gen("ar", Gunshot(0.16f, 900f, 0.9f));
            Gen("pistol", Gunshot(0.13f, 1300f, 0.7f));
            Gen("shotgun", Gunshot(0.34f, 520f, 1.0f));
            Gen("turret", Gunshot(0.11f, 1600f, 0.55f));
            Gen("reload", Reload());
            Gen("empty", Click(0.04f, 2400f));
            Gen("click", Click(0.03f, 1800f));
            Gen("hit", Thud(0.09f, 140f, 0.8f));
            Gen("crit", Thud(0.12f, 220f, 1f));
            Gen("melee", Swoosh());
            Gen("growl1", Growl(0.9f, 70f));
            Gen("growl2", Growl(1.1f, 55f));
            Gen("growl3", Growl(0.7f, 90f));
            Gen("zdeath", Growl(0.6f, 45f, true));
            Gen("scream", Scream());
            Gen("explode", Explosion());
            Gen("spit", Spit());
            Gen("splash", Noise(0.25f, 0.5f, 3000f));
            Gen("pickup", Chime(new[] { 880f, 1320f }, 0.18f));
            Gen("fuel", Chime(new[] { 523f, 659f, 784f }, 0.35f));
            Gen("levelup", Chime(new[] { 523f, 659f, 784f, 1046f }, 0.7f));
            Gen("objective", Chime(new[] { 392f, 523f, 659f }, 0.6f));
            Gen("hurt", Thud(0.18f, 90f, 1f));
            Gen("horn", Horn());
            Gen("brake", Noise(1.4f, 0.35f, 7000f, true));
            Gen("search", Noise(0.5f, 0.25f, 1600f));
            Gen("repair", Click(0.06f, 900f));
            Gen("slam", Explosion(0.6f));
            Gen("step", Thud(0.05f, 180f, 0.25f));

            _musicCalm = Loop("musicCalm", MusicCalm(), 0f);
            _musicTense = Loop("musicTense", MusicTense(), 0f);
            _wind = Loop("wind", Wind(), 0.18f);
            _engine = Loop("engine", EngineLoop(), 0f);
            ApplyVolume();
        }

        void Gen(string id, float[] data)
        {
            var c = AudioClip.Create(id, data.Length, 1, Rate, false);
            c.SetData(data, 0);
            _clips[id] = c;
        }

        AudioSource Loop(string id, float[] data, float vol)
        {
            Gen(id, data);
            var s = gameObject.AddComponent<AudioSource>();
            s.clip = _clips[id];
            s.loop = true;
            s.volume = vol;
            s.spatialBlend = 0;
            s.Play();
            return s;
        }

        public static void ApplyVolume()
        {
            AudioListener.volume = SaveSystem.Data.settings.masterVolume;
        }

        public static void Play(string id, Vector3 pos, float vol = 1f, float pitchVar = 0.08f, bool spatial = true)
        {
            if (I == null || !I._clips.TryGetValue(id, out var clip)) return;
            var s = I._pool[I._next];
            I._next = (I._next + 1) % I._pool.Count;
            s.transform.position = pos;
            s.clip = clip;
            s.volume = vol;
            s.pitch = 1f + Random.Range(-pitchVar, pitchVar);
            s.spatialBlend = spatial ? 0.85f : 0f;
            s.Play();
        }

        public static void Play2D(string id, float vol = 1f) => Play(id, Vector3.zero, vol, 0.02f, false);

        public static void SetIntensity(float v) { if (I) I._intensityTarget = Mathf.Clamp01(v); }

        public static void SetEngine(float throttle01, bool running)
        {
            if (!I) return;
            I._engine.volume = running ? Mathf.Lerp(0.12f, 0.45f, throttle01) : 0f;
            I._engine.pitch = Mathf.Lerp(0.7f, 1.6f, throttle01);
        }

        void Update()
        {
            _intensity = Mathf.MoveTowards(_intensity, _intensityTarget, Time.unscaledDeltaTime * 0.35f);
            float music = SaveSystem.Data.settings.musicVolume;
            _musicCalm.volume = (1 - _intensity) * 0.45f * music;
            _musicTense.volume = _intensity * 0.55f * music;
        }

        // =============================================================================== synthesis
        static float[] Buf(float sec) => new float[Mathf.CeilToInt(sec * Rate)];
        static float Rnd() => Random.value * 2f - 1f;

        static float[] Gunshot(float len, float tone, float body)
        {
            var b = Buf(len + 0.25f);
            float lp = 0, lp2 = 0;
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate;
                float env = Mathf.Exp(-t * (18f / Mathf.Max(0.05f, len)));
                float crack = Rnd() * Mathf.Exp(-t * 90f);
                lp += (Rnd() - lp) * 0.25f;
                lp2 += (lp - lp2) * 0.08f;
                float boom = Mathf.Sin(2 * Mathf.PI * (tone * 0.08f) * t * (1 - t * 2)) * Mathf.Exp(-t * 14f) * body;
                float tail = lp2 * Mathf.Exp(-t * 6f) * 1.4f;
                b[i] = Mathf.Clamp((crack * 0.8f + lp * env * 0.9f + boom * 0.9f + tail) * 0.75f, -1, 1);
            }
            return b;
        }

        static float[] Click(float len, float freq)
        {
            var b = Buf(len);
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate;
                b[i] = (Mathf.Sin(2 * Mathf.PI * freq * t) * 0.5f + Rnd() * 0.5f) * Mathf.Exp(-t * 120f) * 0.6f;
            }
            return b;
        }

        static float[] Reload()
        {
            var b = Buf(0.6f);
            float[] ticks = { 0.02f, 0.28f, 0.45f };
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate, v = 0;
                foreach (var k in ticks)
                {
                    float d = t - k;
                    if (d > 0) v += (Rnd() * 0.6f + Mathf.Sin(2 * Mathf.PI * 1800 * d) * 0.4f) * Mathf.Exp(-d * 70f);
                }
                b[i] = v * 0.5f;
            }
            return b;
        }

        static float[] Thud(float len, float freq, float amp)
        {
            var b = Buf(len + 0.05f);
            float lp = 0;
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate;
                lp += (Rnd() - lp) * 0.15f;
                b[i] = (Mathf.Sin(2 * Mathf.PI * freq * t * (1 - t * 3)) * 0.8f + lp * 0.6f) * Mathf.Exp(-t / len * 4f) * amp;
            }
            return b;
        }

        static float[] Swoosh()
        {
            var b = Buf(0.25f);
            float lp = 0;
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate;
                float k = Mathf.Lerp(0.05f, 0.4f, Mathf.Sin(t / 0.25f * Mathf.PI));
                lp += (Rnd() - lp) * k;
                b[i] = lp * Mathf.Sin(t / 0.25f * Mathf.PI) * 0.6f;
            }
            return b;
        }

        static float[] Growl(float len, float f0, bool dying = false)
        {
            var b = Buf(len);
            float ph = 0, lp = 0;
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate;
                float f = f0 * (1 + 0.25f * Mathf.Sin(t * 7f) + (dying ? -t * 0.6f : 0)) + Mathf.PerlinNoise(t * 30f, 0) * 30f;
                ph += f / Rate;
                float saw = (ph % 1f) * 2 - 1;
                lp += (saw + Rnd() * 0.5f - lp) * 0.12f;
                float env = Mathf.Sin(Mathf.Clamp01(t / len) * Mathf.PI) * (0.7f + 0.3f * Mathf.Sin(t * 23f));
                b[i] = lp * env * 0.7f;
            }
            return b;
        }

        static float[] Scream()
        {
            var b = Buf(1.3f);
            float ph = 0;
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate;
                float f = 520 + 260 * Mathf.Sin(t * 3) + 40 * Mathf.Sin(t * 47);
                ph += f / Rate;
                float v = Mathf.Sin(2 * Mathf.PI * ph) + 0.4f * Mathf.Sin(4 * Mathf.PI * ph) + Rnd() * 0.35f;
                b[i] = v * Mathf.Sin(Mathf.Clamp01(t / 1.3f) * Mathf.PI) * 0.35f;
            }
            return b;
        }

        static float[] Explosion(float scale = 1f)
        {
            var b = Buf(1.6f * scale);
            float lp = 0, lp2 = 0;
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate;
                lp += (Rnd() - lp) * 0.08f;
                lp2 += (lp - lp2) * 0.04f;
                float boom = Mathf.Sin(2 * Mathf.PI * 45 * t * (1 - t * 0.4f)) * Mathf.Exp(-t * 3.5f);
                b[i] = Mathf.Clamp((lp * 2.2f * Mathf.Exp(-t * 2.5f / scale) + lp2 * 3f * Mathf.Exp(-t * 1.5f) + boom) * 0.6f, -1, 1);
            }
            return b;
        }

        static float[] Spit()
        {
            var b = Buf(0.35f);
            float lp = 0;
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate;
                lp += (Rnd() - lp) * 0.3f;
                b[i] = (lp * 0.7f + Mathf.Sin(2 * Mathf.PI * (300 - t * 500) * t) * 0.4f) * Mathf.Exp(-t * 9f) * 0.7f;
            }
            return b;
        }

        static float[] Noise(float len, float amp, float cutoff, bool squeal = false)
        {
            var b = Buf(len);
            float lp = 0, k = Mathf.Clamp01(cutoff / Rate * 6.28f);
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate;
                lp += (Rnd() - lp) * k;
                float s = squeal ? Mathf.Sin(2 * Mathf.PI * (2400 + 300 * Mathf.Sin(t * 9)) * t) * 0.25f : 0;
                b[i] = (lp + s) * amp * Mathf.Sin(Mathf.Clamp01(t / len) * Mathf.PI);
            }
            return b;
        }

        static float[] Chime(float[] notes, float len)
        {
            var b = Buf(len + 0.3f);
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate, v = 0;
                for (int n = 0; n < notes.Length; n++)
                {
                    float st = n * len / notes.Length * 0.6f;
                    float d = t - st;
                    if (d > 0) v += (Mathf.Sin(2 * Mathf.PI * notes[n] * d) + 0.3f * Mathf.Sin(4 * Mathf.PI * notes[n] * d)) * Mathf.Exp(-d * 6f);
                }
                b[i] = v * 0.22f;
            }
            return b;
        }

        static float[] Horn()
        {
            var b = Buf(1.6f);
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate, v = 0;
                foreach (var f in new[] { 311f, 370f, 466f })
                {
                    float ph = (f * t) % 1f;
                    v += (ph < 0.5f ? 1 : -1) * 0.3f + Mathf.Sin(2 * Mathf.PI * f * t) * 0.3f;
                }
                float env = Mathf.Clamp01(t * 12) * Mathf.Clamp01((1.6f - t) * 4);
                b[i] = v * env * 0.18f;
            }
            return b;
        }

        static float[] Wind()
        {
            float len = 6f;
            var b = Buf(len);
            float lp = 0;
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate;
                float gust = 0.5f + 0.5f * Mathf.Sin(t / len * Mathf.PI * 2) * Mathf.Sin(t * 0.9f + 1);
                lp += (Rnd() - lp) * (0.01f + 0.02f * gust);
                b[i] = lp * (0.6f + gust) * 1.6f;
            }
            return Seamless(b);
        }

        static float[] EngineLoop()
        {
            float len = 2f;
            var b = Buf(len);
            float lp = 0;
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate;
                float chuff = Mathf.Pow(Mathf.Abs(Mathf.Sin(t * Mathf.PI * 4f)), 8f);   // 4 chuffs / 2 s at pitch 1
                lp += (Rnd() - lp) * 0.2f;
                float rumble = Mathf.Sin(2 * Mathf.PI * 38 * t) * 0.4f + Mathf.Sin(2 * Mathf.PI * 57 * t) * 0.2f;
                b[i] = lp * chuff * 0.9f + rumble * 0.35f;
            }
            return Seamless(b);
        }

        // Dark ambient pad: minor chord drones with slow movement.
        static float[] MusicCalm()
        {
            float len = 16f;
            var b = Buf(len);
            float[] chordA = { 110f, 130.81f, 164.81f }, chordB = { 98f, 116.54f, 146.83f };
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate;
                float m = 0.5f + 0.5f * Mathf.Sin(t / len * Mathf.PI * 2 - Mathf.PI / 2);
                float v = 0;
                for (int n = 0; n < 3; n++)
                {
                    float f = Mathf.Lerp(chordA[n], chordB[n], m);
                    v += Mathf.Sin(2 * Mathf.PI * f * t + Mathf.Sin(t * 0.3f + n)) * 0.25f;
                    v += Mathf.Sin(2 * Mathf.PI * f * 2.003f * t) * 0.06f;
                }
                float bell = 0;
                float bt = t % 4f;
                bell = Mathf.Sin(2 * Mathf.PI * 659.25f * bt) * Mathf.Exp(-bt * 1.8f) * 0.12f;
                b[i] = (v * 0.5f + bell) * 0.6f;
            }
            return Seamless(b);
        }

        // Tension layer: pulsing low ostinato + percussion.
        static float[] MusicTense()
        {
            float len = 8f, bpm = 120f;
            var b = Buf(len);
            float beat = 60f / bpm;
            float[] bass = { 55f, 55f, 65.41f, 49f };
            for (int i = 0; i < b.Length; i++)
            {
                float t = i / (float)Rate;
                int bar = (int)(t / (beat * 4)) % 4;
                float tb = t % (beat / 2);
                float f = bass[bar];
                float saw = ((f * t) % 1f) * 2 - 1;
                float pulse = saw * Mathf.Exp(-tb * 7f) * 0.35f;
                float kb = t % beat;
                float kick = Mathf.Sin(2 * Mathf.PI * (60 - kb * 80) * kb) * Mathf.Exp(-kb * 14f) * 0.8f;
                float hat = (Random.value * 2 - 1) * Mathf.Exp(-((t + beat / 2) % beat) * 60f) * 0.12f;
                float str = Mathf.Sin(2 * Mathf.PI * f * 4 * t) * 0.05f * (0.5f + 0.5f * Mathf.Sin(t * 0.8f));
                b[i] = (pulse + kick + hat + str) * 0.6f;
            }
            return Seamless(b);
        }

        static float[] Seamless(float[] b)
        {
            int fade = Rate / 10;
            for (int i = 0; i < fade; i++)
            {
                float k = i / (float)fade;
                b[i] = b[i] * k + b[b.Length - fade + i] * (1 - k);
            }
            System.Array.Resize(ref b, b.Length - fade);
            return b;
        }
    }
}
