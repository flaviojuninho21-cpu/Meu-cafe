extends Node3D

# Cena 3D isometrica original. Os modelos sao construidos com primitivas
# para evitar downloads e manter a compatibilidade com Android.
var clock := 0.0
var visitors: Array[Node3D] = []
var animated_food: Array[Node3D] = []
const GUEST_NAMES := ["Cat", "Miguel", "Noah", "Silvana", "Beto", "Wellington", "Mayara", "Iago"]
var wall_nodes: Array[Node3D] = []
var camera_angle := 0
var view_camera: Camera3D
var guest_label: Label
var guest_index := 0

func _ready() -> void:
    var camera := Camera3D.new()
    camera.position = Vector3(12, 15, 17)
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 19.0
    view_camera = camera
    current_camera(camera)
    camera.look_at(Vector3.ZERO)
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
    var right_wall := Node3D.new()
    add_child(right_wall)
    wall_nodes.append(right_wall)
    _block(Vector3(6.5, 1.5, -3.2), Vector3(0.2, 3, 4.6), Color("#315b4c"), right_wall)
    _block(Vector3(6.5, 1.5, 3.2), Vector3(0.2, 3, 4.6), Color("#315b4c"), right_wall)
    _block(Vector3(6.5, 2.65, 0), Vector3(0.2, 0.7, 1.9), Color("#315b4c"), right_wall)
    _block(Vector3(6.55, 1.05, 0), Vector3(0.14, 2.1, 1.5), Color("#ab754a"), right_wall)
    _ball(Vector3(6.68, 1.1, 0.45), 0.08, Color("#e4bc67"), right_wall)
    _block(Vector3(0, 0.28, -5.34), Vector3(12.8, 0.18, 0.12), Color("#e0b76e"))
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
    _block(Vector3(0, 0.55, -2.9), Vector3(5.8, 1.1, 0.18), Color("#c39868"))
    for x in [-5.8, 5.8]:
        for z in [-2.0, 4.5]:
            _block(Vector3(x, 0.3, z), Vector3(0.55, 0.6, 0.55), Color("#bc7651"))
            for j in range(5):
                _ball(Vector3(x + sin(float(j)*1.3)*0.22, 0.75 + float(j%2)*0.18, z + cos(float(j)*1.3)*0.22), 0.24, Color("#4b985e"))
    _visual_upgrade()
    _hud()
    for i in range(GUEST_NAMES.size()):
        var person := Node3D.new()
        add_child(person)
        person.position = Vector3(-5.0 + float(i % 4)*3.1, 0, 1.4 + float(i / 4)*2.0)
        _person(person, [Color("#ef8595"), Color("#83b7ed"), Color("#b99ae9"), Color("#e2b65e"), Color("#86bd9b"), Color("#f4a17b"), Color("#9ec7de"), Color("#b6a2e1")][i])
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
    var walls := Button.new()
    walls.text = "Mostrar/ocultar parede"
    walls.pressed.connect(_toggle_walls)
    row.add_child(walls)
    var rotate := Button.new()
    rotate.text = "Girar camera"
    rotate.pressed.connect(_rotate_camera)
    row.add_child(rotate)
    var zoom := Button.new()
    zoom.text = "Zoom"
    zoom.pressed.connect(func(): view_camera.size = 12.0 if view_camera.size > 15.0 else 19.0)
    row.add_child(zoom)
    var next_guest := Button.new()
    next_guest.text = "Proximo visitante"
    next_guest.pressed.connect(_next_guest)
    row.add_child(next_guest)
    guest_label = Label.new()
    guest_label.text = "  Visitante: " + GUEST_NAMES[guest_index]
    row.add_child(guest_label)

func _toggle_walls() -> void:
    for wall in wall_nodes:
        wall.visible = not wall.visible

func _rotate_camera() -> void:
    camera_angle = (camera_angle + 1) % 4
    var a := deg_to_rad(45.0 + float(camera_angle) * 90.0)
    view_camera.position = Vector3(sin(a)*20.0, 17.0, cos(a)*20.0)
    view_camera.look_at(Vector3(0, 0, 0))

func _next_guest() -> void:
    guest_index = (guest_index + 1) % GUEST_NAMES.size()
    guest_label.text = "  Visitante: " + GUEST_NAMES[guest_index]

func current_camera(camera: Camera3D) -> void:
    add_child(camera)
    camera.current = true

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.65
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
    sphere.radial_segments = 16
    sphere.rings = 8
    mesh.mesh = sphere
    mesh.material_override = _material(color)
    mesh.position = pos
    parent.add_child(mesh)

func _table(p: Vector3) -> void:
    _block(p + Vector3(0, 0.46, 0), Vector3(0.2, 0.9, 0.2), Color("#9b6547"))
    _block(p + Vector3(0, 0.94, 0), Vector3(1.55, 0.16, 0.88), Color("#9c2637"))
    _block(p + Vector3(0, 1.03, 0), Vector3(0.42, 0.025, 0.78), Color("#f5d9a3"))
    for dx in [-0.48, 0.48]:
        _ball(p + Vector3(dx, 1.04, 0), 0.12, Color("#fff5e4"))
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
    var skin := [Color("#eebd92"), Color("#b77d55"), Color("#f4d1ad"), Color("#86543c")][visitors.size()%4]
    _ball(Vector3(0, 0.85, 0), 0.30, shirt, parent)
    _block(Vector3(0, 0.72, 0), Vector3(0.45, 0.28, 0.34), shirt, parent)
    _block(Vector3(0, 0.52, 0), Vector3(0.49, 0.17, 0.35), Color("#f3e9db"), parent)
    _ball(Vector3(0, 1.42, 0), 0.27, skin, parent)
    var hair := [Color("#51352d"), Color("#26212b"), Color("#a56c36"), Color("#733d2c")][visitors.size()%4]
    _ball(Vector3(0, 1.59, -0.07), 0.255, hair, parent)
    for j in range(3):
        _ball(Vector3(-0.13 + float(j)*0.13, 1.62, 0.13), 0.105, hair, parent)
    for x in [-0.11, 0.11]:
        _ball(Vector3(x, 1.44, 0.238), 0.037, Color("#29343d"), parent)
        _ball(Vector3(x - 0.01, 1.455, 0.267), 0.012, Color("#ffffff"), parent)
        _block(Vector3(x*1.4, 0.25, 0), Vector3(0.16, 0.52, 0.18), Color("#46516d"), parent)
        _block(Vector3(x*1.4, 0.04, 0.09), Vector3(0.23, 0.1, 0.33), Color("#47352e"), parent)
        _block(Vector3(x*2.7, 0.88, 0), Vector3(0.14, 0.48, 0.16), skin, parent)
    _ball(Vector3(0, 1.37, 0.26), 0.045, skin, parent)
    for x in [-0.11, 0.11]:
        _block(Vector3(x, 1.51, 0.23), Vector3(0.085, 0.023, 0.025), Color("#51352d"), parent)
        _ball(Vector3(x*2.4, 1.4, 0), 0.065, skin, parent)
    _block(Vector3(0, 1.29, 0.263), Vector3(0.14, 0.028, 0.025), Color("#ad665d"), parent)
    _block(Vector3(0, 0.91, 0.195), Vector3(0.13, 0.13, 0.025), Color("#f6f0e6"), parent)

func _process(delta: float) -> void:
    clock += delta
    for i in range(visitors.size()):
        var visitor := visitors[i]
        visitor.position.x = -5.0 + float(i % 4)*3.1 + sin(clock*0.7 + float(i))*0.3
        visitor.position.y = abs(sin(clock*3.0 + float(i))) * 0.045
        visitor.rotation.y = sin(clock*0.5 + float(i)) * 0.2
    for i in range(animated_food.size()):
        animated_food[i].position.y = 1.36 + sin(clock*1.4 + float(i))*0.015

func _visual_upgrade() -> void:
    # Molduras, rodapes, luminarias e equipamentos de cozinha.
    for x in [-4.5, -1.5, 1.5, 4.5]:
        for dx in [-0.73, 0.73]:
            _block(Vector3(x+dx, 1.85, -5.24), Vector3(0.09, 1.32, 0.10), Color("#e9c38a"))
        _block(Vector3(x, 1.22, -5.20), Vector3(1.55, 0.10, 0.23), Color("#e9c38a"))
        _block(Vector3(x, 1.85, -5.19), Vector3(0.055, 1.15, 0.06), Color("#f2e8d3"))
    for x in [-3.0, 0.0, 3.0]:
        _block(Vector3(x, 3.15, 0), Vector3(0.045, 0.8, 0.045), Color("#65584a"))
        _ball(Vector3(x, 2.65, 0), 0.24, Color("#ffdca0"))
    _block(Vector3(-5.65, 1.0, -3.3), Vector3(0.85, 2.0, 0.8), Color("#dce8e9"))
    _block(Vector3(-5.65, 1.35, -2.88), Vector3(0.65, 0.035, 0.035), Color("#667b84"))
    _block(Vector3(-5.4, 0.9, -2.87), Vector3(0.06, 0.34, 0.06), Color("#667b84"))
    for i in range(4):
        var x := -5.1 + float(i)*1.45
        _block(Vector3(x, 0.65, -3.91), Vector3(0.85, 0.48, 0.035), Color("#34424b"))
        _block(Vector3(x, 0.95, -3.87), Vector3(0.65, 0.06, 0.07), Color("#9baab1"))
        for j in range(3):
            _ball(Vector3(x-0.30+float(j)*0.30, 1.05, -3.89), 0.055, Color("#e2bb77"))
