using UnityEngine;
using UnityEngine.EventSystems;
#if ENABLE_INPUT_SYSTEM
using UnityEngine.InputSystem;
#endif

namespace ZombieExpress
{
    /// <summary>
    /// One place to read player intent. Merges keyboard/mouse (Input System or legacy Input
    /// Manager, whichever the project enables) with the on-screen touch controls.
    /// </summary>
    public static class GameInput
    {
        // Written by the touch controls (UI)
        public static Vector2 TouchMove, TouchAim;
        public static bool TouchFire, TouchSprint;
        static bool _reloadQ, _meleeQ, _dodgeQ, _switchQ, _interactQ, _medkitQ, _pauseQ;
        public static bool InteractHeldTouch;

        public static void QueueReload() => _reloadQ = true;
        public static void QueueMelee() => _meleeQ = true;
        public static void QueueDodge() => _dodgeQ = true;
        public static void QueueSwitch() => _switchQ = true;
        public static void QueueInteract() => _interactQ = true;
        public static void QueueMedkit() => _medkitQ = true;
        public static void QueuePause() => _pauseQ = true;

        public static bool TouchMode =>
            Application.isMobilePlatform || (SaveSystem.Data != null && SaveSystem.Data.settings.forceTouchControls);

        public static Vector2 Move
        {
            get
            {
                Vector2 k = Vector2.zero;
#if ENABLE_INPUT_SYSTEM
                var kb = Keyboard.current;
                if (kb != null)
                {
                    if (kb.wKey.isPressed || kb.upArrowKey.isPressed) k.y += 1;
                    if (kb.sKey.isPressed || kb.downArrowKey.isPressed) k.y -= 1;
                    if (kb.dKey.isPressed || kb.rightArrowKey.isPressed) k.x += 1;
                    if (kb.aKey.isPressed || kb.leftArrowKey.isPressed) k.x -= 1;
                }
                var gp = Gamepad.current;
                if (gp != null && gp.leftStick.ReadValue().sqrMagnitude > 0.04f) k = gp.leftStick.ReadValue();
#elif ENABLE_LEGACY_INPUT_MANAGER
                k = new Vector2(Input.GetAxisRaw("Horizontal"), Input.GetAxisRaw("Vertical"));
#endif
                if (TouchMove.sqrMagnitude > k.sqrMagnitude) k = TouchMove;
                return Vector2.ClampMagnitude(k, 1f);
            }
        }

        public static bool Sprint
        {
            get
            {
#if ENABLE_INPUT_SYSTEM
                if (Keyboard.current != null && Keyboard.current.leftShiftKey.isPressed) return true;
                if (Gamepad.current != null && Gamepad.current.leftStickButton.isPressed) return true;
#elif ENABLE_LEGACY_INPUT_MANAGER
                if (Input.GetKey(KeyCode.LeftShift)) return true;
#endif
                return TouchSprint;
            }
        }

        public static bool PointerOverUI()
        {
            if (EventSystem.current == null) return false;
            return EventSystem.current.IsPointerOverGameObject();
        }

        public static bool MouseFire
        {
            get
            {
                if (TouchMode) return false;
#if ENABLE_INPUT_SYSTEM
                if (Gamepad.current != null && Gamepad.current.rightTrigger.isPressed) return true;
                return Mouse.current != null && Mouse.current.leftButton.isPressed && !PointerOverUI();
#elif ENABLE_LEGACY_INPUT_MANAGER
                return Input.GetMouseButton(0) && !PointerOverUI();
#else
                return false;
#endif
            }
        }

        public static bool Fire => TouchFire || MouseFire || TouchAim.sqrMagnitude > 0.5f;

        public static Vector2 MouseScreen
        {
            get
            {
#if ENABLE_INPUT_SYSTEM
                return Mouse.current != null ? Mouse.current.position.ReadValue() : Vector2.zero;
#elif ENABLE_LEGACY_INPUT_MANAGER
                return Input.mousePosition;
#else
                return Vector2.zero;
#endif
            }
        }

        public static bool HasMouse
        {
            get
            {
                if (TouchMode) return false;
#if ENABLE_INPUT_SYSTEM
                return Mouse.current != null;
#else
                return Input.mousePresent;
#endif
            }
        }

        public static Vector2 GamepadAim
        {
            get
            {
#if ENABLE_INPUT_SYSTEM
                if (Gamepad.current != null) return Gamepad.current.rightStick.ReadValue();
#endif
                return Vector2.zero;
            }
        }

        public static float ZoomDelta
        {
            get
            {
#if ENABLE_INPUT_SYSTEM
                if (Mouse.current != null && !PointerOverUI()) return Mouse.current.scroll.ReadValue().y / 120f;
#elif ENABLE_LEGACY_INPUT_MANAGER
                if (!PointerOverUI()) return Input.mouseScrollDelta.y;
#endif
                return 0f;
            }
        }

#if ENABLE_INPUT_SYSTEM
        static bool KeyDown(UnityEngine.InputSystem.Key k)
#else
        static bool KeyDown(KeyCode k)
#endif
        {
#if ENABLE_INPUT_SYSTEM
            return Keyboard.current != null && Keyboard.current[k].wasPressedThisFrame;
#elif ENABLE_LEGACY_INPUT_MANAGER
            return Input.GetKeyDown(k);
#else
            return false;
#endif
        }

        static bool Consume(ref bool flag)
        {
            bool v = flag;
            flag = false;
            return v;
        }

#if ENABLE_INPUT_SYSTEM
        static bool Pad(System.Func<Gamepad, bool> f) => Gamepad.current != null && f(Gamepad.current);
        public static bool Reload => Consume(ref _reloadQ) | KeyDown(UnityEngine.InputSystem.Key.R) | Pad(g => g.buttonWest.wasPressedThisFrame);
        public static bool Melee => Consume(ref _meleeQ) | KeyDown(UnityEngine.InputSystem.Key.F) | Pad(g => g.rightShoulder.wasPressedThisFrame);
        public static bool Dodge => Consume(ref _dodgeQ) | KeyDown(UnityEngine.InputSystem.Key.Space) | Pad(g => g.buttonSouth.wasPressedThisFrame);
        public static bool Switch => Consume(ref _switchQ) | KeyDown(UnityEngine.InputSystem.Key.Q) | KeyDown(UnityEngine.InputSystem.Key.Tab) | Pad(g => g.buttonNorth.wasPressedThisFrame);
        public static bool Interact => Consume(ref _interactQ) | KeyDown(UnityEngine.InputSystem.Key.E) | Pad(g => g.buttonEast.wasPressedThisFrame);
        public static bool InteractHeld => InteractHeldTouch || (Keyboard.current != null && Keyboard.current.eKey.isPressed) ||
                                           Pad(g => g.buttonEast.isPressed);
        public static bool Medkit => Consume(ref _medkitQ) | KeyDown(UnityEngine.InputSystem.Key.H);
        public static bool Pause => Consume(ref _pauseQ) | KeyDown(UnityEngine.InputSystem.Key.Escape) | Pad(g => g.startButton.wasPressedThisFrame);
        public static int WeaponSlotPressed =>
            KeyDown(UnityEngine.InputSystem.Key.Digit1) ? 0 : KeyDown(UnityEngine.InputSystem.Key.Digit2) ? 1 : KeyDown(UnityEngine.InputSystem.Key.Digit3) ? 2 : -1;
#else
        public static bool Reload => Consume(ref _reloadQ) | KeyDown(KeyCode.R);
        public static bool Melee => Consume(ref _meleeQ) | KeyDown(KeyCode.F);
        public static bool Dodge => Consume(ref _dodgeQ) | KeyDown(KeyCode.Space);
        public static bool Switch => Consume(ref _switchQ) | KeyDown(KeyCode.Q) | KeyDown(KeyCode.Tab);
        public static bool Interact => Consume(ref _interactQ) | KeyDown(KeyCode.E);
        public static bool InteractHeld => InteractHeldTouch || Input.GetKey(KeyCode.E);
        public static bool Medkit => Consume(ref _medkitQ) | KeyDown(KeyCode.H);
        public static bool Pause => Consume(ref _pauseQ) | KeyDown(KeyCode.Escape);
        public static int WeaponSlotPressed => KeyDown(KeyCode.Alpha1) ? 0 : KeyDown(KeyCode.Alpha2) ? 1 : KeyDown(KeyCode.Alpha3) ? 2 : -1;
#endif

        public static void ResetAll()
        {
            TouchMove = TouchAim = Vector2.zero;
            TouchFire = TouchSprint = InteractHeldTouch = false;
            _reloadQ = _meleeQ = _dodgeQ = _switchQ = _interactQ = _medkitQ = _pauseQ = false;
        }

        public static void Vibrate()
        {
#if UNITY_ANDROID || UNITY_IOS
            if (SaveSystem.Data.settings.vibration) Handheld.Vibrate();
#endif
        }
    }
}
