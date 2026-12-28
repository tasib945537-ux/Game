extends CharacterBody3D

var health := 70
var dead := false
var attack_cooldown := 0.0
var body_mesh: MeshInstance3D
var gravity := 18.0

func _ready() -> void:
    var collision := CollisionShape3D.new()
    var sphere := SphereShape3D.new()
    sphere.radius = 0.75
    collision.shape = sphere
    add_child(collision)
    body_mesh = MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 0.75
    mesh.height = 1.5
    body_mesh.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.25, 0.78, 0.48)
    mat.roughness = 0.55
    body_mesh.material_override = mat
    add_child(body_mesh)

func update_ai(player: Node3D, delta: float) -> void:
    if dead or not is_instance_valid(player):
        return
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    var distance := global_position.distance_to(player.global_position)
    if distance < 13.0 and distance > 1.6:
        var direction := (player.global_position - global_position).normalized()
        velocity.x = direction.x * 2.1
        velocity.z = direction.z * 2.1
        move_and_slide()
    else:
        velocity.x = move_toward(velocity.x, 0, 5 * delta)
        velocity.z = move_toward(velocity.z, 0, 5 * delta)
        move_and_slide()

func take_damage(amount: int) -> void:
    if dead:
        return
    health -= amount
    body_mesh.scale = Vector3.ONE * 0.82 if health > 0 else Vector3.ONE * 0.01
    if health <= 0:
        dead = true
        queue_free()
