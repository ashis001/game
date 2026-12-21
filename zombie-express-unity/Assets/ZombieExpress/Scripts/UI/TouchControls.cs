using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;

namespace ZombieExpress
{
    /// <summary>Floating analog stick. Move stick writes GameInput.TouchMove; aim stick writes TouchAim and fires while held.</summary>
    public class VirtualStick : MonoBehaviour, IPointerDownHandler, IDragHandler, IPointerUpHandler
    {
        public bool IsAim;
        public RectTransform Base, Knob;
        public float Radius = 110f;
        Vector2 _origin;
        Vector2 _home;
        bool _down;
        Canvas _canvas;

        void Start()
        {
            _canvas = GetComponentInParent<Canvas>();
            _home = Base.anchoredPosition;
        }

        Vector2 ToLocal(PointerEventData e)
        {
            RectTransformUtility.ScreenPointToLocalPointInRectangle((RectTransform)Base.parent, e.position, e.pressEventCamera, out var lp);
            return lp;
        }

        public void OnPointerDown(PointerEventData e)
        {
            _down = true;
            if (!IsAim)
            {
                // floating stick: re-centre under the thumb
                _origin = ToLocal(e);
                Base.anchoredPosition = _origin;
            }
            else _origin = Base.anchoredPosition;
            OnDrag(e);
            if (IsAim) GameInput.TouchFire = true;
        }

        public void OnDrag(PointerEventData e)
        {
            if (!_down) return;
            Vector2 d = ToLocal(e) - _origin;
            float sens = SaveSystem.Data.settings.sensitivity;
            Vector2 v = Vector2.ClampMagnitude(d / Radius * (IsAim ? 1f : sens), 1f);
            Knob.anchoredPosition = v * Radius;
            if (IsAim) GameInput.TouchAim = v.magnitude > 0.2f ? v : Vector2.zero;
            else GameInput.TouchMove = v.magnitude > 0.12f ? v : Vector2.zero;
        }

        public void OnPointerUp(PointerEventData e)
        {
            _down = false;
            Knob.anchoredPosition = Vector2.zero;
            if (IsAim) { GameInput.TouchAim = Vector2.zero; GameInput.TouchFire = false; }
            else { GameInput.TouchMove = Vector2.zero; Base.anchoredPosition = _home; }
        }

        void OnDisable()
        {
            if (_down) { _down = false; if (IsAim) { GameInput.TouchAim = Vector2.zero; GameInput.TouchFire = false; } else GameInput.TouchMove = Vector2.zero; }
            if (Knob) Knob.anchoredPosition = Vector2.zero;
        }
    }

    /// <summary>Round action button: tap action, or hold behaviour (interact, sprint).</summary>
    public class HoldButton : MonoBehaviour, IPointerDownHandler, IPointerUpHandler, IPointerExitHandler
    {
        public System.Action OnPress;
        public System.Action<bool> OnHold;
        Image _img;
        Color _base;

        void Awake()
        {
            _img = GetComponent<Image>();
            if (_img) _base = _img.color;
        }

        public void OnPointerDown(PointerEventData e)
        {
            OnPress?.Invoke();
            OnHold?.Invoke(true);
            if (_img) _img.color = _base * 1.4f;
            transform.localScale = Vector3.one * 0.92f;
        }

        public void OnPointerUp(PointerEventData e) => Release();
        public void OnPointerExit(PointerEventData e) { if (e.pointerPress == gameObject) Release(); }

        void Release()
        {
            OnHold?.Invoke(false);
            if (_img) _img.color = _base;
            transform.localScale = Vector3.one;
        }

        void OnDisable() => Release();
    }
}
