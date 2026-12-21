using UnityEngine;
using UnityEngine.Events;
using UnityEngine.EventSystems;
using UnityEngine.UI;

namespace ZombieExpress
{
    /// <summary>Small uGUI construction kit: dark military-industrial style with orange / yellow / green accents.</summary>
    public static class UIKit
    {
        public static readonly Color Panel = new Color(0.07f, 0.09f, 0.1f, 0.86f);
        public static readonly Color PanelLight = new Color(0.14f, 0.17f, 0.18f, 0.92f);
        public static readonly Color Line = new Color(0.45f, 0.5f, 0.5f, 0.6f);
        public static readonly Color Orange = new Color(1f, 0.58f, 0.16f);
        public static readonly Color Yellow = new Color(1f, 0.82f, 0.3f);
        public static readonly Color Green = new Color(0.45f, 0.85f, 0.35f);
        public static readonly Color Red = new Color(1f, 0.3f, 0.22f);
        public static readonly Color Text = new Color(0.93f, 0.93f, 0.9f);
        public static readonly Color Dim = new Color(0.62f, 0.66f, 0.66f);

        static Font _head, _body;
        public static Font Head => _head ? _head : (_head = Resources.Load<Font>("Fonts/BebasNeue-Regular") ?? Builtin());
        public static Font Body => _body ? _body : (_body = Resources.Load<Font>("Fonts/Oswald") ?? Builtin());
        static Font Builtin() => Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");

        public static RectTransform Rect(string name, Transform parent, Vector2 anchorMin, Vector2 anchorMax, Vector2 pivot,
                                         Vector2 pos, Vector2 size)
        {
            var go = new GameObject(name, typeof(RectTransform));
            var rt = (RectTransform)go.transform;
            rt.SetParent(parent, false);
            rt.anchorMin = anchorMin;
            rt.anchorMax = anchorMax;
            rt.pivot = pivot;
            rt.anchoredPosition = pos;
            rt.sizeDelta = size;
            return rt;
        }

        public static RectTransform Anchored(string name, Transform parent, Vector2 anchor, Vector2 pos, Vector2 size) =>
            Rect(name, parent, anchor, anchor, anchor, pos, size);

        public static RectTransform Stretch(string name, Transform parent, float inset = 0)
        {
            var rt = Rect(name, parent, Vector2.zero, Vector2.one, new Vector2(0.5f, 0.5f), Vector2.zero, Vector2.zero);
            rt.offsetMin = new Vector2(inset, inset);
            rt.offsetMax = new Vector2(-inset, -inset);
            return rt;
        }

        public static Image Img(RectTransform rt, Color c, Sprite s = null, bool sliced = true, bool raycast = false)
        {
            var img = rt.gameObject.AddComponent<Image>();
            img.color = c;
            img.sprite = s;
            if (s != null && sliced && s.border.sqrMagnitude > 0) img.type = Image.Type.Sliced;
            img.raycastTarget = raycast;
            return img;
        }

        public static Image Box(string name, Transform parent, Vector2 anchor, Vector2 pos, Vector2 size, Color c, Sprite s = null)
        {
            var rt = Anchored(name, parent, anchor, pos, size);
            return Img(rt, c, s ?? Art.RoundedRect(10));
        }

        public static Text Label(Transform parent, string text, int size, Color c, TextAnchor align, bool heading = false,
                                 Vector2? anchor = null, Vector2? pos = null, Vector2? box = null)
        {
            RectTransform rt;
            if (anchor.HasValue) rt = Anchored("txt", parent, anchor.Value, pos ?? Vector2.zero, box ?? new Vector2(400, size * 1.5f));
            else rt = Stretch("txt", parent);
            var t = rt.gameObject.AddComponent<Text>();
            t.font = heading ? Head : Body;
            t.text = text;
            t.fontSize = size;
            t.color = c;
            t.alignment = align;
            t.raycastTarget = false;
            t.horizontalOverflow = HorizontalWrapMode.Wrap;
            t.verticalOverflow = VerticalWrapMode.Overflow;
            var sh = rt.gameObject.AddComponent<Shadow>();
            sh.effectColor = new Color(0, 0, 0, 0.6f);
            sh.effectDistance = new Vector2(1.5f, -1.5f);
            return t;
        }

        public static Image Icon(Transform parent, string icon, Vector2 anchor, Vector2 pos, float size, Color c)
        {
            var rt = Anchored("icon_" + icon, parent, anchor, pos, new Vector2(size, size));
            var img = Img(rt, c, Art.Icon(icon), false);
            img.preserveAspect = true;
            return img;
        }

        /// <summary>Horizontal fill bar; returns the fill image (set fillAmount).</summary>
        public static Image Bar(Transform parent, Vector2 anchor, Vector2 pos, Vector2 size, Color fill, Color back)
        {
            var bg = Box("bar", parent, anchor, pos, size, back, Art.RoundedRect(4));
            var frt = Stretch("fill", bg.transform, 2);
            var f = Img(frt, fill, Art.RoundedRect(3));
            f.type = Image.Type.Filled;
            f.fillMethod = Image.FillMethod.Horizontal;
            f.fillOrigin = 0;
            f.fillAmount = 1f;
            return f;
        }

        public static Button Button(Transform parent, string label, Vector2 anchor, Vector2 pos, Vector2 size, Color accent,
                                    UnityAction onClick, int fontSize = 34, string icon = null)
        {
            var img = Box("btn_" + label, parent, anchor, pos, size, new Color(0.12f, 0.14f, 0.15f, 0.95f), Art.PlatePanel());
            img.raycastTarget = true;
            var stripe = Anchored("stripe", img.transform, new Vector2(0, 0.5f), new Vector2(6, 0), new Vector2(6, size.y - 16));
            Img(stripe, accent, Art.RoundedRect(2));
            var b = img.gameObject.AddComponent<Button>();
            var cb = b.colors;
            cb.normalColor = Color.white;
            cb.highlightedColor = new Color(1.25f, 1.15f, 1f);
            cb.pressedColor = new Color(0.75f, 0.7f, 0.6f);
            cb.disabledColor = new Color(0.5f, 0.5f, 0.5f, 0.6f);
            b.colors = cb;
            b.targetGraphic = img;
            b.onClick.AddListener(() => AudioKit.Play2D("click", 0.6f));
            if (onClick != null) b.onClick.AddListener(onClick);
            float textLeft = 0;
            if (icon != null)
            {
                Icon(img.transform, icon, new Vector2(0, 0.5f), new Vector2(26 + size.y * 0.3f, 0), size.y * 0.55f, accent);
                textLeft = size.y * 0.5f;
            }
            var t = Label(img.transform, label, fontSize, Text, icon != null ? TextAnchor.MiddleLeft : TextAnchor.MiddleCenter, true);
            ((RectTransform)t.transform).offsetMin = new Vector2(24 + textLeft, 0);
            return b;
        }

        public static void SetButtonLabel(Button b, string text)
        {
            var t = b.GetComponentInChildren<Text>();
            if (t) t.text = text;
        }

        public static Canvas MakeCanvas(string name, Transform parent, int order)
        {
            var go = new GameObject(name, typeof(RectTransform));
            go.transform.SetParent(parent, false);
            var c = go.AddComponent<Canvas>();
            c.renderMode = RenderMode.ScreenSpaceOverlay;
            c.sortingOrder = order;
            var s = go.AddComponent<CanvasScaler>();
            s.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            s.referenceResolution = new Vector2(1920, 1080);
            s.screenMatchMode = CanvasScaler.ScreenMatchMode.MatchWidthOrHeight;
            s.matchWidthOrHeight = 0.6f;
            go.AddComponent<GraphicRaycaster>();
            return c;
        }

        public static void EnsureEventSystem()
        {
            if (Object.FindFirstObjectByType<EventSystem>() != null) return;
            var go = new GameObject("EventSystem");
            Object.DontDestroyOnLoad(go);
            go.AddComponent<EventSystem>();
#if ENABLE_INPUT_SYSTEM
            go.AddComponent<UnityEngine.InputSystem.UI.InputSystemUIInputModule>();
#else
            go.AddComponent<StandaloneInputModule>();
#endif
        }
    }
}
