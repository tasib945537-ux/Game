extends CharacterBody3D

var idle_time := 0.0
var model_root: Node3D
var label: Label3D

func _ready() -> void:
    _make_collision()
    _build_character()
    label = Label3D.new()
    label.text = "%s  •  NPC" % name
    label.position = Vector3(0, 2.45, 0)
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.font_size =  thirty_two()
    add_child(label)

func _process(delta: float) -> void:
    idle_time += delta
    if model_root:
        model_root.position.y = sin(idle_time * 1.8) * 0.035

func _make_collision() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.38
    capsule.height = 1.75
    collision.shape = capsule
    collision.position.y = 0.88
    add_child(collision)

func _build_character() -> void:
    model_root = Node3D.new()
    model_root.name = "LowPolyCharacter"
    model_root.position.y = -1.0
    add_child(model_root)

    var cloth := Color(0.08, 0.48, 0.52)
    var trim := Color(0.88, 0.66, 0.30)
    var skin := Color(0.78, 0.56, 0.40)
    var hair := Color(0.16, 0.10, 0.08)
    var boot := Color(0.20, 0.13, 0.09)

    if name == "Rowan":
        cloth = Color(0.32, 0.38, 0.55)
        trim = Color(0.72, 0.76, 0.86)
        hair = Color(0.25, 0.27, 0.31)
    elif name == "Elio":
        cloth = Color(0.55, 0.28, 0.13)
        trim = Color(0.92, 0.72, 0.30)
        hair = Color(0.68, 0.48, 0.18)

    _add_part("Tunic", BoxMesh.new(), Vector3(0, 1.02, 0), Vector3(0.62, 0.72, 0.34), cloth)
    _add_part("ShoulderMantle", BoxMesh.new(), Vector3(0, 1.34, 0), Vector3(0.72, 0.18, 0.40), trim)
    _add_part("Head", SphereMesh.new(), Vector3(0, 1.72, 0), Vector3(0.38, 0.43, 0.36), skin)
    _add_part("Hair", SphereMesh.new(), Vector3(0, 1.91, -0.035), Vector3(0.41, 0.25, 0.39), hair)
    _add_part("Belt", BoxMesh.new(), Vector3(0, 0.78, 0), Vector3(0.66, 0.10, 0.38), boot)
    _add_part("Buckle", BoxMesh.new(), Vector3(0, 0.78, 0.20), Vector3(0.12, 0.12, 0.04), trim)

    _add_part("LeftEye", SphereMesh.new(), Vector3(-0.105, 1.74, 0.166), Vector3(0.045, 0.055, 0.025), Color(0.08, 0.07, 0.06))
    _add_part("RightEye", SphereMesh.new(), Vector3(0.105, 1.74, 0.166), Vector3(0.045, 0.055, 0.025), Color(0.08, 0.07, 0.06))

    _add_limb("LeftArm", Vector3(-0.39, 1.12, 0), Vector3(0.17, 0.56, 0.17), skin, -12.0)
    _add_limb("RightArm", Vector3(0.39, 1.12, 0), Vector3(0.17, 0.56, 0.17), skin, 12.0)
    _add_limb("LeftLeg", Vector3(-0.16, 0.34, 0), Vector3(0.19, 0.54, 0.20), cloth, 2.0)
    _add_limb("RightLeg", Vector3(0.16, 0.34, 0), Vector3(0.19, 0.54, 0.20), cloth, -2.0)
    _add_part("LeftBoot", BoxMesh.new(), Vector3(-0.16, 0.10, 0.07), Vector3(0.24, 0.20, 0.34), boot)
    _add_part("RightBoot", BoxMesh.new(), Vector3(0.16, 0.10, 0.07), Vector3(0.24, 0.20, 0.34), boot)
    _add_part("Cape", BoxMesh.new(), Vector3(0, 1.12, -0.23), Vector3(0.52, 0.82, 0.08), Color(0.12, 0.20, 0.29))

func _add_limb(part_name: String, pos: Vector3, size: Vector3, color: Color, tilt: float) -> void:
    var mesh := CapsuleMesh.new()
    _add_part(part_name, mesh, pos, size, color, Vector3(0, 0, deg_to_rad(tilt)))

func _add_part(part_name: String, mesh: Mesh, pos: Vector3, scale_value: Vector3, color: Color, rotation_value: Vector3 = Vector3.ZERO) -> void:
    var instance := MeshInstance3D.new()
    instance.name = part_name
    mesh.material = _material(color)
    instance.mesh = mesh
    instance.position = pos
    instance.scale = scale_value
    instance.rotation = rotation_value
    model_root.add_child(instance)

func _material(color: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.82
    return mat

func thirty_two() -> int:
    return 32
