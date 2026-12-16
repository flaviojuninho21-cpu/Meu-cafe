extends Node2D

const TILE_W := 72.0
const TILE_H := 36.0
var coins: int = 200
var cooking_until: int = 0
var portions: int = 0
var status_label: Label

func _ready() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    status_label = Label.new()
    status_label.position = Vector2(24, 18)
    layer.add_child(status_label)
    var cook_button := Button.new()
    cook_button.text = "Preparar café (10 moedas)"
    cook_button.position = Vector2(24, 60)
    cook_button.custom_minimum_size = Vector2(260, 48)
    cook_button.pressed.connect(_on_cook)
    layer.add_child(cook_button)
    _refresh()

func _process(_delta: float) -> void:
    _refresh()

func _on_cook() -> void:
    var now := int(Time.get_unix_time_from_system())
    if cooking_until > 0 and now >= cooking_until:
        cooking_until = 0
        portions += 5
    elif cooking_until == 0 and coins >= 10:
        coins -= 10
        cooking_until = now + 10
    _refresh()

func _refresh() -> void:
    var now := int(Time.get_unix_time_from_system())
    var text_status := "Pronto para cozinhar"
    if cooking_until > now:
        text_status = "Cozinhando: %ds" % (cooking_until - now)
    elif cooking_until > 0:
        text_status = "Café pronto! Toque para recolher"
    status_label.text = "MEU CAFÉ  |  Moedas: %d  |  Porções: %d\n%s" % [coins, portions, text_status]
    queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(0, 0, 960, 540), Color("#8ec6cf"))
    for x in range(8):
        for y in range(8):
            var center := Vector2(500 + (x - y) * TILE_W * 0.5, 105 + (x + y) * TILE_H * 0.5)
            var points := PackedVector2Array([
                center + Vector2(0, -TILE_H * 0.5),
                center + Vector2(TILE_W * 0.5, 0),
                center + Vector2(0, TILE_H * 0.5),
                center + Vector2(-TILE_W * 0.5, 0)
            ])
            draw_colored_polygon(points, Color("#f6e5c6") if (x + y) % 2 == 0 else Color("#dfc9a6"))
    draw_rect(Rect2(515, 155, 85, 55), Color("#a45e3c"))
    draw_rect(Rect2(650, 230, 64, 45), Color("#6e7882"))
    draw_circle(Vector2(670, 243), 10, Color("#31363a"))
    draw_circle(Vector2(692, 243), 10, Color("#31363a"))
    draw_rect(Rect2(420, 300, 85, 35), Color("#ad754e"))
    draw_circle(Vector2(463, 315), 18, Color("#d5a06c"))
