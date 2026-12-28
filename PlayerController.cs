using UnityEngine;
using UnityEngine.InputSystem;

[RequireComponent(typeof(CharacterController))]
public class PlayerController : MonoBehaviour
{
    public Transform cameraTransform;
    public float walkSpeed = 2f, runSpeed = 5f, sprintSpeed = 8f, rollSpeed = 10f;
    public float jumpHeight = 1.4f, gravity = -22f, turnSpeed = 14f;
    public float maxStamina = 100f, sprintCost = 15f, rollCost = 20f, regen = 25f;
    public float Stamina { get; private set; }

    CharacterController cc;
    InputAction move, jump, sprint, walk, roll;
    float verticalVelocity, rollTimer, coyoteTimer;
    bool exhausted;
    Vector3 rollDirection;

    void Awake()
    {
        cc = GetComponent<CharacterController>();
        Stamina = maxStamina;
        move = new InputAction("Move", InputActionType.Value);
        move.AddCompositeBinding("2DVector")
            .With("Up", "<Keyboard>/w").With("Down", "<Keyboard>/s")
            .With("Left", "<Keyboard>/a").With("Right", "<Keyboard>/d");
        move.AddBinding("<Gamepad>/leftStick");
        jump = Button("<Keyboard>/space", "<Gamepad>/buttonSouth");
        sprint = Button("<Keyboard>/leftShift", "<Gamepad>/leftStickPress");
        walk = Button("<Keyboard>/leftCtrl", "<Gamepad>/leftShoulder");
        roll = Button("<Keyboard>/c", "<Gamepad>/buttonEast");
    }

    static InputAction Button(string key, string pad)
    {
        var action = new InputAction(type: InputActionType.Button);
        action.AddBinding(key);
        action.AddBinding(pad);
        return action;
    }

    void OnEnable() { move.Enable(); jump.Enable(); sprint.Enable(); walk.Enable(); roll.Enable(); }
    void OnDisable() { move.Disable(); jump.Disable(); sprint.Disable(); walk.Disable(); roll.Disable(); }

    void Update()
    {
        Vector2 input = Vector2.ClampMagnitude(move.ReadValue<Vector2>(), 1f);
        float yaw = cameraTransform ? cameraTransform.eulerAngles.y : 0f;
        Vector3 direction = Quaternion.Euler(0, yaw, 0) * new Vector3(input.x, 0, input.y);
        bool grounded = cc.isGrounded;
        coyoteTimer = grounded ? 0.15f : coyoteTimer - Time.deltaTime;
        if (grounded && verticalVelocity < 0) verticalVelocity = -4f;

        if (roll.WasPressedThisFrame() && grounded && rollTimer <= 0 && Stamina >= rollCost)
        {
            Stamina -= rollCost;
            rollTimer = 0.45f;
            rollDirection = direction.sqrMagnitude > 0.01f ? direction.normalized : transform.forward;
        }

        if (Stamina <= 0) exhausted = true;
        else if (Stamina >= 20f) exhausted = false;

        bool sprinting = !exhausted && sprint.IsPressed() && direction.sqrMagnitude > 0.01f && Stamina > 0 && rollTimer <= 0;
        Vector3 velocity;
        if (rollTimer > 0)
        {
            rollTimer -= Time.deltaTime;
            velocity = rollDirection * rollSpeed;
        }
        else
        {
            float speed = sprinting ? sprintSpeed : walk.IsPressed() ? walkSpeed : runSpeed;
            velocity = direction * speed;
        }

        if (sprinting) Stamina = Mathf.Max(0, Stamina - sprintCost * Time.deltaTime);
        else if (rollTimer <= 0) Stamina = Mathf.Min(maxStamina, Stamina + regen * Time.deltaTime);

        if (jump.WasPressedThisFrame() && coyoteTimer > 0 && rollTimer <= 0)
        {
            verticalVelocity = Mathf.Sqrt(-2f * gravity * jumpHeight);
            coyoteTimer = 0;
        }
        verticalVelocity += gravity * Time.deltaTime;

        Vector3 facing = new Vector3(velocity.x, 0, velocity.z);
        if (facing.sqrMagnitude > 0.01f)
            transform.rotation = Quaternion.Slerp(transform.rotation,
                Quaternion.LookRotation(facing), turnSpeed * Time.deltaTime);

        cc.Move((velocity + Vector3.up * verticalVelocity) * Time.deltaTime);
    }

    void OnGUI() => GUI.Box(new Rect(20, 20, 200, 26), $"Stamina {Stamina:0}/{maxStamina:0}");
}
