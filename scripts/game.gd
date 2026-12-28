extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")
const NPC_SCRIPT = preload("res://scripts/npc.gd")

var player: CharacterBody3D
var enemies: Array[Node3D] = []
var quest_done := false
var xp := 0
var gold := 0
var level := 1
var hp := 100
var status_label: Label
var quest_label: Label
var dialogue_label: Label
var mobile_move := Vector2.ZERO
var attack_requested := false
var interact_requested := false
var world_time := 0.0
var day_light: DirectionalLight3D
var selected_skin := 0
var skin_colors: Array[Color] = [Color(0.22, 0.48, 0.88), Color(0.78, 0.24, 0.30), Color(0.20, 0.62, 0.42), Color(0.62, 0.36, 0.82), Color(0.88, 0.62, 0.20)]
var skin_names := ["Azure", "Crimson", "Forest", "Mystic", "Golden"]

func _ready() -> void:
    _build_world()
    _build_player()
    _build_npcs()
    _spawn_enemies()
    _build_ui()
    _refresh_hud()

func _process(delta: float) -> void:
    world_time += delta
    if day_light:
        day_light.rotation.x = deg_to_rad(-35.0 + sin(world_time * 0.035) * 18.0)
    if attack_requested:
        attack_requested = false
        _player_attack()
    if interact_requested:
        interact_requested = false
        _interact()
    for enemy in enemies:
        if is_instance_valid(enemy) and enemy.has_method("update_ai"):
            enemy.update_ai(player, delta)

func _build_world() -> void:
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.10, 0.24, 0.48)
    sky_material.sky_horizon_color = Color(0.62, 0.78, 0.92)
    sky_material.ground_bottom_color = Color(0.12, 0.16, 0.20)
    sky_material.ground_horizon_color = Color(0.42, 0.48, 0.40)
    sky_material.sun_angle_max = 18.0
    sky_material.sun_curve = 0.12
    sky_material.energy_multiplier = 1.0
    sky.sky_material = sky_material
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.55, 0.65, 0.82)
    environment.ambient_light_energy = 0.7
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.tonemap_exposure = 1.0
    environment.tonemap_white = 1.15
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.58, 0.70, 0.82)
    environment.fog_density = 0.0018
    environment.fog_sun_scatter = 0.18
    environment.glow_enabled = true
    environment.glow_intensity = 0.35
    environment.glow_strength = 0.55
    env.environment = environment
    add_child(env)
    _build_clouds()

    day_light = DirectionalLight3D.new()
    day_light.rotation_degrees = Vector3(-35, -25, 0)
    day_light.light_energy = 1.2
    day_light.shadow_enabled = true
    day_light.shadow_blur = 1.2
    add_child(day_light)

    var ground := _make_box("Grassland", Vector3(0, -0.6, 0), Vector3(90, 1, 90), Color(0.18, 0.38, 0.22))
    ground.material_override = _make_terrain_material()
    _build_water()
    _make_box("StonePath", Vector3(0, -0.04, 4), Vector3(5, 0.12, 42), Color(0.42, 0.39, 0.34))
    _make_box("VillageSquare", Vector3(0, 0.0, -10), Vector3(22, 0.15, 14), Color(0.48, 0.44, 0.37))
    for i in range(24):
        var angle := TAU * float(i) / 24.0
        var x := cos(angle) * randf_range(23.0, 38.0)
        var z := sin(angle) * randf_range(23.0, 38.0)
        _make_tree(Vector3(x, 0, z))
    _make_house(Vector3(-8, 0, -14), Color(0.55, 0.27, 0.19))
    _make_house(Vector3(8, 0, -14), Color(0.28, 0.34, 0.56))
    _make_house(Vector3(0, 0, -23), Color(0.55, 0.43, 0.2))

func _make_box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var mesh := MeshInstance3D.new()
    mesh.name = label
    var shape := BoxMesh.new()
    shape.size = size
    mesh.mesh = shape
    mesh.position = pos
    mesh.material_override = _material(color)
    add_child(mesh)
    var body := StaticBody3D.new()
    var collision := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = size
    collision.shape = box
    body.add_child(collision)
    body.position = pos
    add_child(body)
    return mesh

func _make_tree(pos: Vector3) -> void:
    var trunk := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = 0.22
    cylinder.bottom_radius = 0.32
    cylinder.height = 2.3
    trunk.mesh = cylinder
    trunk.position = pos + Vector3(0, 1.1, 0)
    trunk.material_override = _material(Color(0.28, 0.16, 0.09))
    add_child(trunk)
    var crown := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.25
    sphere.height = 2.5
    crown.mesh = sphere
    crown.position = pos + Vector3(0, 2.9, 0)
    crown.material_override = _material(Color(0.12, 0.31, 0.16))
    add_child(crown)

func _make_house(pos: Vector3, color: Color) -> void:
    _make_box("House", pos + Vector3(0, 1.5, 0), Vector3(5, 3, 4), color)
    var roof := MeshInstance3D.new()
    var prism := PrismMesh.new()
    prism.size = Vector3(5.8, 2.0, 4.8)
    roof.mesh = prism
    roof.position = pos + Vector3(0, 4.0, 0)
    roof.material_override = _material(Color(0.18, 0.13, 0.12))
    add_child(roof)

func _material(color: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.82
    mat.metallic = 0.0
    return mat

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Hero"
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 1, 9)
    add_child(player)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 5.0, 9.0)
    camera.rotation_degrees = Vector3(-20, 0, 0)
    camera.current = true
    player.add_child(camera)
    player.set("camera", camera)

func _build_npcs() -> void:
    _spawn_npc("Mira", Vector3(3, 0, -9))
    _spawn_npc("Rowan", Vector3(-6, 0, -11))
    _spawn_npc("Elio", Vector3(7, 0, -20))

func _spawn_npc(npc_name: String, spawn_position: Vector3) -> void:
    var npc := CharacterBody3D.new()
    npc.name = npc_name
    npc.set_script(NPC_SCRIPT)
    npc.position = spawn_position
    add_child(npc)

func _spawn_enemies() -> void:
    for i in range(5):
        var enemy := CharacterBody3D.new()
        enemy.name = "Forest Slime %d" % (i + 1)
        enemy.set_script(ENEMY_SCRIPT)
        enemy.position = Vector3(randf_range(-15, 15), 0.8, randf_range(13, 24))
        add_child(enemy)
        enemies.append(enemy)

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(16, 14)
    panel.custom_minimum_size = Vector2(290, 112)
    layer.add_child(panel)
    var column := VBoxContainer.new()
    panel.add_child(column)
    status_label = Label.new()
    status_label.add_theme_font_size_override("font_size", 18)
    column.add_child(status_label)
    quest_label = Label.new()
    quest_label.text = "QUEST: Talk to Mira in the village"
    column.add_child(quest_label)
    dialogue_label = Label.new()
    dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    dialogue_label.custom_minimum_size = Vector2(270, 42)
    dialogue_label.text = "Welcome to AETHERIA. Find Mira."
    column.add_child(dialogue_label)

    var attack := _make_button(layer, "ATTACK", Vector2(-145, -115), Vector2(120, 58), Vector2(1, 1))
    attack.pressed.connect(func(): attack_requested = true)
    var skin := _make_button(layer, "SKIN: AZURE", Vector2(16, 132), Vector2(150, 46), Vector2(0, 0))
    skin.pressed.connect(_cycle_skin.bind(skin))
    var interact := _make_button(layer, "TALK / USE", Vector2(-285, -185), Vector2(130, 54), Vector2(1, 1))
    interact.pressed.connect(func(): interact_requested = true)
    var up := _make_button(layer, "▲", Vector2(35, -190), Vector2(58, 58), Vector2(0, 1))
    up.button_down.connect(func(): mobile_move.y = -1)
    up.button_up.connect(func(): mobile_move.y = 0)
    var down := _make_button(layer, "▼", Vector2(35, -65), Vector2(58, 58), Vector2(0, 1))
    down.button_down.connect(func(): mobile_move.y = 1)
    down.button_up.connect(func(): mobile_move.y = 0)
    var left := _make_button(layer, "◀", Vector2(0, -127), Vector2(58, 58), Vector2(0, 1))
    left.button_down.connect(func(): mobile_move.x = -1)
    left.button_up.connect(func(): mobile_move.x = 0)
    var right := _make_button(layer, "▶", Vector2(70, -127), Vector2(58, 58), Vector2(0, 1))
    right.button_down.connect(func(): mobile_move.x = 1)
    right.button_up.connect(func(): mobile_move.x = 0)

func _make_button(parent: Node, label: String, offset: Vector2, size: Vector2, anchor: Vector2) -> Button:
    var button := Button.new()
    button.text = label
    button.custom_minimum_size = size
    button.anchor_left = anchor.x
    button.anchor_right = anchor.x
    button.anchor_top = anchor.y
    button.anchor_bottom = anchor.y
    button.position = offset
    button.add_theme_font_size_override("font_size", 18)
    parent.add_child(button)
    return button

func get_mobile_move() -> Vector2:
    return mobile_move

func _player_attack() -> void:
    for enemy in enemies:
        if is_instance_valid(enemy) and player.global_position.distance_to(enemy.global_position) < 4.0:
            if enemy.has_method("take_damage"):
                enemy.take_damage(35)
                if not is_instance_valid(enemy) or enemy.get("dead"):
                    xp += 20
                    gold += 5
                    if xp >= level * 50:
                        xp = 0
                        level += 1
                    _refresh_hud()
            return
    dialogue_label.text = "No enemy close enough. Move nearer!"

func _interact() -> void:
    var nearest_npc: Node3D
    var nearest_distance := 5.0
    for npc_name in ["Mira", "Rowan", "Elio"]:
        var npc := get_node_or_null(npc_name) as Node3D
        if npc:
            var distance := player.global_position.distance_to(npc.global_position)
            if distance < nearest_distance:
                nearest_distance = distance
                nearest_npc = npc
    if nearest_npc:
        if nearest_npc.name == "Mira":
            quest_done = true
            quest_label.text = "QUEST: Defeat 3 Forest Slimes (%d/3)" % _defeated_count()
            dialogue_label.text = "Mira: The forest slimes are troubling our village. Please protect the path!"
        elif nearest_npc.name == "Rowan":
            dialogue_label.text = "Rowan: The old road leads to the Whispering Woods. Stay alert, adventurer."
        else:
            dialogue_label.text = "Elio: I trade herbs and supplies. Bring me something from the forest!"
        return
    dialogue_label.text = "Move closer to a villager to talk."

func _defeated_count() -> int:
    var count := 0
    for enemy in enemies:
        if not is_instance_valid(enemy) or enemy.get("dead"):
            count += 1
    return count

func _refresh_hud() -> void:
    if status_label:
        status_label.text = "AETHERIA  |  Lv.%d   HP %d   XP %d   Gold %d" % [level, hp, xp, gold]

func _cycle_skin(button: Button) -> void:
    selected_skin = (selected_skin + 1) % skin_colors.size()
    if player and player.has_method("set_skin_color"):
        player.set_skin_color(skin_colors[selected_skin])
    button.text = "SKIN: " + skin_names[selected_skin].to_upper()
    dialogue_label.text = "Outfit changed: " + skin_names[selected_skin] + " style."


func _make_terrain_material() -> ShaderMaterial:
    var shader := Shader.new()
    shader.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 grass_a : source_color = vec3(0.10, 0.25, 0.12);
uniform vec3 grass_b : source_color = vec3(0.24, 0.42, 0.19);
uniform float noise_scale = 0.16;
float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
               mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
    float n = noise(UV * 90.0 * noise_scale) * 0.65 + noise(UV * 210.0) * 0.35;
    ALBEDO = mix(grass_a, grass_b, smoothstep(0.25, 0.8, n));
    ROUGHNESS = 0.94;
}
"""
    var material := ShaderMaterial.new()
    material.shader = shader
    return material

func _build_water() -> void:
    var water := MeshInstance3D.new()
    water.name = "WhisperingPond"
    var plane := PlaneMesh.new()
    plane.size = Vector2(26.0, 18.0)
    water.mesh = plane
    water.position = Vector3(24.0, -0.02, -13.0)
    var shader := Shader.new()
    shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;
uniform vec4 water_color : source_color = vec4(0.055, 0.28, 0.38, 0.88);
uniform float wave_speed = 0.55;
uniform float wave_scale = 5.0;
void vertex() {
    float wave = sin(VERTEX.x * wave_scale + TIME * wave_speed) * 0.035;
    wave += cos(VERTEX.z * (wave_scale * 0.7) + TIME * (wave_speed * 0.8)) * 0.025;
    VERTEX.y += wave;
}
void fragment() {
    float ripple = sin(UV.x * 38.0 + TIME) * cos(UV.y * 31.0 - TIME * 0.7);
    ALBEDO = water_color.rgb + vec3(0.015) * ripple;
    ROUGHNESS = 0.16;
    METALLIC = 0.18;
    ALPHA = water_color.a;
}
"""
    var material := ShaderMaterial.new()
    material.shader = shader
    water.material_override = material
    add_child(water)

func _build_clouds() -> void:
    var cloud_mat := StandardMaterial3D.new()
    cloud_mat.albedo_color = Color(0.88, 0.93, 1.0, 0.88)
    cloud_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    cloud_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    for i in range(7):
        var cloud := Node3D.new()
        cloud.position = Vector3(-42.0 + float(i) * 14.0, 23.0 + float(i % 3) * 2.0, -34.0 + float((i * 7) % 60))
        add_child(cloud)
        for j in range(3):
            var puff := MeshInstance3D.new()
            var sphere := SphereMesh.new()
            sphere.radius = 2.2 if j == 1 else 1.7
            sphere.height = sphere.radius * 1.25
            puff.mesh = sphere
            puff.position = Vector3(float(j - 1) * 1.8, 0.0 if j == 1 else 0.35, 0)
            puff.material_override = cloud_mat
            cloud.add_child(puff)
