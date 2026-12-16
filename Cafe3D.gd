extends Node3D

# Cena 3D isometrica original. Os modelos sao construidos com primitivas
# para evitar downloads e manter a compatibilidade com Android.
var clock := 0.0
var visitors: Array[Node3D] = []
var animated_food: Array[Node3D] = []

func _ready() -> void:
    var camera := Camera3D.new()
    camera.position = Vector3(12, 15, 17)
    camera.look_at(Vector3(0, 0, 0))
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 17.0
    current_camera(camera)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55, -35, 0)
    sun.light_energy = 1.5
    sun.shadow_enabled = true
    add_child(sun)
    var env := WorldEnvironment.new()
    var settings := Environment.new()
    settings.background_mode = Environment.BG_COLOR
    settings.background_color = Color("#8ac6a9")
    settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    settings.ambient_light_color = Color("#ffffff")
    settings.ambient_light_energy = 0.65
    env.environment = settings
    add_child(env)
    _block(Vector3(0, -0.15, 0), Vector3(13, 0.25, 11), Color("#d8d5ce"))
    for x in range(13):
        for z in range(11):
            _block(Vector3(x - 6, 0.01, z - 5), Vector3(0.98, 0.04, 0.98), Color("#f6f5ef") if (x+z)%2==0 else Color("#dedbd5"))
    _block(Vector3(0, 1.5, -5.5), Vector3(13, 3, 0.2), Color("#315b4c"))
    _block(Vector3(-6.5, 1.5, 0), Vector3(0.2, 3, 11), Color("#315b4c"))
    for x in [-4.5, -1.5, 1.5, 4.5]:
        _block(Vector3(x, 2.5, -5.35), Vector3(1.6, 0.15, 0.1), Color("#d4ac63"))
        _block(Vector3(x, 1.8, -5.35), Vector3(1.35, 1.1, 0.12), Color("#9ccbd0"))
        _block(Vector3(x, 2.45, -5.22), Vector3(1.5, 0.22, 0.14), Color("#8c2638"))
    for x in [-4.5, -1.5, 1.5, 4.5]:
        for z in [-2.5, 0.5, 3.5]:
            _table(Vector3(x, 0, z))
    for i in range(4):
        _stove(Vector3(-5.1 + i*1.45, 0, -4.4))
    _pizza_oven(Vector3(5.2, 0, -1.2))
    _block(Vector3(3.1, 0.55, -3.6), Vector3(4.6, 1.1, 1.2), Color("#ece9df"))
    _block(Vector3(3.1, 1.12, -3.6), Vector3(4.9, 0.18, 1.45), Color("#9c2838"))
    for i in range(4):
        _block(Vector3(1.4 + i*1.1, 1.28, -3.6), Vector3(0.65, 0.18, 0.65), [Color("#e2a148"), Color("#7ba35d"), Color("#d76b45"), Color("#f0cf73")][i])
    # Exposicao de alimentos com relevo e ingredientes.
    for i in range(4):
        var platter := Node3D.new()
        add_child(platter)
        platter.position = Vector3(1.4 + i*1.1, 1.36, -3.6)
        _dish(platter, i)
        animated_food.append(platter)
    _hud()
    for i in range(5):
        var person := Node3D.new()
        add_child(person)
        person.position = Vector3(-4 + i*1.8, 0, 2.3)
        _person(person, [Color("#ef8595"), Color("#83b7ed"), Color("#b99ae9"), Color("#e2b65e"), Color("#86bd9b")][i])
        visitors.append(person)

func _dish(parent: Node3D, kind: int) -> void:
    _block(Vector3(0, 0, 0), Vector3(0.85, 0.08, 0.65), Color("#f5f2e7"), parent)
    if kind == 0:
        _ball(Vector3(0, 0.11, 0), 0.27, Color("#e6ad58"), parent)
        for angle in [0.0, 1.5, 3.0, 4.5]:
            _ball(Vector3(cos(angle)*0.16, 0.34, sin(angle)*0.16), 0.065, Color("#b64b39"), parent)
    elif kind == 1:
        for x in [-0.19, 0.0, 0.19]:
            _block(Vector3(x, 0.13, 0), Vector3(0.13, 0.16, 0.4), Color("#f1b849"), parent)
    elif kind == 2:
        _block(Vector3(0, 0.11, 0), Vector3(0.5, 0.16, 0.4), Color("#b37a3c"), parent)
        _block(Vector3(0, 0.23, 0), Vector3(0.54, 0.07, 0.44), Color("#d55b3c"), parent)
        _block(Vector3(0, 0.29, 0), Vector3(0.52, 0.05, 0.42), Color("#eec16c"), parent)
    else:
        _ball(Vector3(0, 0.12, 0), 0.28, Color("#f5d39b"), parent)
        for x in [-0.14, 0.0, 0.14]:
            _ball(Vector3(x, 0.33, 0.02), 0.09, Color("#a6414b"), parent)

func _hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(12, 12)
    layer.add_child(panel)
    var row := HBoxContainer.new()
    panel.add_child(row)
    var back := Button.new()
    back.text = "← Voltar ao café"
    back.pressed.connect(func(): get_tree().change_scene_to_file("res://Main.tscn"))
    row.add_child(back)
    var title := Label.new()
    title.text = "  MEU CAFÉ 3D • Prévia dos modelos e alimentos"
    row.add_child(title)

func current_camera(camera: Camera3D) -> void:
    add_child(camera)
    camera.current = true

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.72
    return material

func _block(pos: Vector3, scale_size: Vector3, color: Color, parent: Node3D = self) -> void:
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = scale_size
    mesh.mesh = box
    mesh.material_override = _material(color)
    mesh.position = pos
    parent.add_child(mesh)

func _ball(pos: Vector3, radius: float, color: Color, parent: Node3D = self) -> void:
    var mesh := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = radius
    sphere.height = radius*2.0
    mesh.mesh = sphere
    mesh.material_override = _material(color)
    mesh.position = pos
    parent.add_child(mesh)

func _table(p: Vector3) -> void:
    _block(p + Vector3(0, 0.46, 0), Vector3(0.2, 0.9, 0.2), Color("#9b6547"))
    _block(p + Vector3(0, 0.94, 0), Vector3(1.55, 0.16, 0.88), Color("#9c2637"))
    for side in [-1, 1]:
        _block(p + Vector3(0, 0.48, side*0.9), Vector3(0.85, 0.13, 0.7), Color("#e5e3df"))
        _block(p + Vector3(0, 0.85, side*1.2), Vector3(0.85, 0.8, 0.15), Color("#a32737"))
        for dx in [-0.3, 0.3]:
            _block(p + Vector3(dx, 0.24, side*0.9), Vector3(0.09, 0.5, 0.09), Color("#e1ddd5"))

func _stove(p: Vector3) -> void:
    _block(p + Vector3(0, 0.55, 0), Vector3(1.2, 1.1, 0.95), Color("#c8d3d6"))
    _block(p + Vector3(0, 1.14, 0), Vector3(1.24, 0.12, 0.98), Color("#4b5860"))
    for x in [-0.3, 0.3]:
        _block(p + Vector3(x, 1.23, 0), Vector3(0.35, 0.04, 0.35), Color("#252d35"))

func _pizza_oven(p: Vector3) -> void:
    _block(p + Vector3(0, 0.6, 0), Vector3(1.6, 1.2, 1.2), Color("#b9513b"))
    _block(p + Vector3(0, 1.3, 0), Vector3(1.8, 0.22, 1.4), Color("#d89b69"))
    _block(p + Vector3(0, 0.75, 0.62), Vector3(1.1, 0.52, 0.08), Color("#3b3030"))
    _block(p + Vector3(0, 0.7, 0.68), Vector3(0.9, 0.3, 0.06), Color("#eeaa51"))
    _ball(p + Vector3(0, 1.45, 0), 0.48, Color("#e8c17e"))
    for angle in [0.0, 1.6, 3.1, 4.7]:
        _ball(p + Vector3(cos(angle)*0.23, 1.84, sin(angle)*0.23), 0.075, Color("#bd4237"))

func _person(parent: Node3D, shirt: Color) -> void:
    # Personagens originais com corpo, rosto, cabelo e roupas em relevo.
    var skin := Color("#eebd92")
    _block(Vector3(0, 0.85, 0), Vector3(0.52, 0.65, 0.36), shirt, parent)
    _block(Vector3(0, 0.52, 0), Vector3(0.49, 0.17, 0.35), Color("#f3e9db"), parent)
    _ball(Vector3(0, 1.42, 0), 0.27, skin, parent)
    _ball(Vector3(0, 1.59, -0.07), 0.255, Color("#51352d"), parent)
    for x in [-0.11, 0.11]:
        _ball(Vector3(x, 1.44, 0.238), 0.037, Color("#29343d"), parent)
        _ball(Vector3(x - 0.01, 1.455, 0.267), 0.012, Color("#ffffff"), parent)
        _block(Vector3(x*1.4, 0.25, 0), Vector3(0.16, 0.52, 0.18), Color("#46516d"), parent)
        _block(Vector3(x*1.4, 0.04, 0.09), Vector3(0.23, 0.1, 0.33), Color("#47352e"), parent)
        _block(Vector3(x*2.7, 0.88, 0), Vector3(0.14, 0.48, 0.16), skin, parent)
    _block(Vector3(0, 1.29, 0.263), Vector3(0.14, 0.028, 0.025), Color("#ad665d"), parent)
    _block(Vector3(0, 0.91, 0.195), Vector3(0.13, 0.13, 0.025), Color("#f6f0e6"), parent)

func _process(delta: float) -> void:
    clock += delta
    for i in range(visitors.size()):
        var visitor := visitors[i]
        visitor.position.x = -4.0 + float(i)*1.8 + sin(clock*0.7 + float(i))*0.3
        visitor.position.y = abs(sin(clock*3.0 + float(i))) * 0.045
        visitor.rotation.y = sin(clock*0.5 + float(i)) * 0.2
    for i in range(animated_food.size()):
        animated_food[i].position.y = 1.36 + sin(clock*1.4 + float(i))*0.015
