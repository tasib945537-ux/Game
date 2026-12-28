extends CharacterBody3D

@export var walk_speed := 5.0
@export var run_speed := 8.0
@export var jump_velocity := 5.5
var gravity := 18.0
var camera: Camera3D
var body_mesh: MeshInstance3D
var skin_material: StandardMaterial3D
var game: Node

func _ready() -> void:
    game = get_parent()
    _setup_input()
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.48
    capsule.height = 1.9
    collision.shape = capsule
    add_child(collision)
    body_mesh = MeshInstance3D.new()
    var capsule_mesh := CapsuleMesh.new()
    capsule_mesh.radius = 0.48
    capsule_mesh.height = 1.9
    body_mesh.mesh = capsule_mesh
    skin_material = StandardMaterial3D.new()
    skin_material.albedo_color = Color(0.22, 0.48, 0.88)
    skin_material.roughness = 0.65
    body_mesh.material_override = skin_material
    add_child(body_mesh)
    if not camera:
        camera = Camera3D.new()
        camera.position = Vector3(0, 5, 9)
        camera.rotation_degrees.x = -20
        camera.current = true
        add_child(camera)

func _setup_input() -> void:
    var bindings := {
        "move_forward": KEY_W,
        "move_back": KEY_S,
        "move_left": KEY_A,
        "move_right": KEY_D,
        "jump": KEY_SPACE
    }
    for action in bindings:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        var event := InputEventKey.new()
        event.physical_keycode = bindings[action]
        InputMap.action_add_event(action, event)

func _physics_process(delta: float) -> void:
    var input_dir := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    )
    if game and game.has_method("get_mobile_move"):
        var touch: Vector2 = game.get_mobile_move()
        if touch.length() > 0.1:
            input_dir = touch
    var direction := Vector3(input_dir.x, 0, input_dir.y).normalized()
    var speed := run_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity
    move_and_slide()
    if direction.length() > 0.1:
        body_mesh.rotation.y = lerp_angle(body_mesh.rotation.y, atan2(-direction.x, -direction.z), delta * 10.0)

func set_skin_color(color: Color) -> void:
    if skin_material:
        skin_material.albedo_color = color
