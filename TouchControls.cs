using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.InputSystem.LowLevel;

// Feeds touches into a virtual gamepad, so the existing bindings work on phones.
public class TouchControls : MonoBehaviour
{
    Gamepad pad;
    ThirdPersonCamera cam;

    [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
    static void Create()
    {
        if (Application.isMobilePlatform) new GameObject("TouchControls").AddComponent<TouchControls>();
    }

    void OnEnable() => pad = InputSystem.AddDevice<Gamepad>("TouchPad");
    void OnDisable() => InputSystem.RemoveDevice(pad);
    void Start() => cam = FindFirstObjectByType<ThirdPersonCamera>();

    static float Unit => Screen.height / 10f;
    // Screen coordinates with the origin at the bottom left.
    static Rect Jump => new Rect(Screen.width - Unit * 2.5f, Unit, Unit * 1.7f, Unit * 1.7f);
    static Rect Roll => new Rect(Screen.width - Unit * 4.5f, Unit, Unit * 1.7f, Unit * 1.7f);
    static Rect Sprint => new Rect(Screen.width - Unit * 2.5f, Unit * 3f, Unit * 1.7f, Unit * 1.7f);

    void Update()
    {
        var screen = Touchscreen.current;
        if (screen == null) return;
        var state = new GamepadState();
        foreach (var touch in screen.touches)
        {
            if (!touch.press.isPressed) continue;
            Vector2 start = touch.startPosition.ReadValue();
            Vector2 now = touch.position.ReadValue();
            if (Jump.Contains(start)) state = state.WithButton(GamepadButton.South);
            else if (Roll.Contains(start)) state = state.WithButton(GamepadButton.East);
            else if (Sprint.Contains(start)) state = state.WithButton(GamepadButton.LeftStick);
            else if (start.x < Screen.width * 0.5f)
                state.leftStick = Vector2.ClampMagnitude((now - start) / (Unit * 1.5f), 1f);
            else if (cam) cam.AddLook(touch.delta.ReadValue() * (100f / Screen.height) * 2f);
        }
        InputSystem.QueueStateEvent(pad, state);
    }

    void OnGUI()
    {
        Draw(Jump, "Jump"); Draw(Roll, "Roll"); Draw(Sprint, "Sprint");
    }

    static void Draw(Rect r, string label)
    {
        var style = new GUIStyle(GUI.skin.box) { fontSize = (int)(Unit * 0.4f), alignment = TextAnchor.MiddleCenter };
        GUI.Box(new Rect(r.x, Screen.height - r.yMax, r.width, r.height), label, style);
    }
}
