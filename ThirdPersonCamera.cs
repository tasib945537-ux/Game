using UnityEngine;
using UnityEngine.InputSystem;

public class ThirdPersonCamera : MonoBehaviour
{
    public Transform target;
    public float distance = 6f, minDistance = 2f, maxDistance = 12f;
    public float mouseSensitivity = 0.12f, stickSpeed = 150f;
    float yaw, pitch = 20f;

    void Start() => Lock(true);

    public void AddLook(Vector2 delta) { yaw += delta.x; pitch -= delta.y; }

    static void Lock(bool locked)
    {
        Cursor.lockState = locked ? CursorLockMode.Locked : CursorLockMode.None;
        Cursor.visible = !locked;
    }

    void LateUpdate()
    {
        if (!target) return;
        var mouse = Mouse.current;
        var pad = Gamepad.current;
        if (Keyboard.current != null && Keyboard.current.escapeKey.wasPressedThisFrame) Lock(false);
        if (mouse != null && !Application.isMobilePlatform)
        {
            if (mouse.leftButton.wasPressedThisFrame) Lock(true);
            if (Cursor.lockState == CursorLockMode.Locked)
            {
                Vector2 delta = mouse.delta.ReadValue() * mouseSensitivity;
                yaw += delta.x;
                pitch -= delta.y;
            }
            float scroll = mouse.scroll.ReadValue().y;
            if (scroll != 0) distance -= Mathf.Sign(scroll) * 0.6f;
        }
        if (pad != null)
        {
            Vector2 stick = pad.rightStick.ReadValue() * stickSpeed * Time.deltaTime;
            yaw += stick.x;
            pitch -= stick.y;
        }
        pitch = Mathf.Clamp(pitch, -20f, 65f);
        distance = Mathf.Clamp(distance, minDistance, maxDistance);

        Vector3 pivot = target.position + Vector3.up * 0.8f;
        Quaternion rotation = Quaternion.Euler(pitch, yaw, 0);
        Vector3 back = rotation * Vector3.back;
        float length = distance;
        if (Physics.SphereCast(pivot, 0.25f, back, out RaycastHit hit, distance,
                Physics.DefaultRaycastLayers, QueryTriggerInteraction.Ignore)) length = hit.distance;
        transform.SetPositionAndRotation(pivot + back * length, rotation);
    }
}
