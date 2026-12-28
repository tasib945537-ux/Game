extends CharacterBody3D

func _ready() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.45
    capsule.height = 1.8
    collision.shape = capsule
    add_child(collision)
    var mesh := MeshInstance3D.new()
    var capsule_mesh := CapsuleMesh.new()
    capsule_mesh.radius = 0.45
    capsule_mesh.height = 1.8
    mesh.mesh = capsule_mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.88, 0.63, 0.82)
    mesh.material_override = mat
    add_child(mesh)
    var marker := Label3D.new()
    marker.text = "Mira  •  Quest Giver"
    marker.position.y = 1.5
    marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(marker)
