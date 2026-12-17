extends Node2D

const W := 72.0
const H := 36.0
const RECIPES := [
    {"name":"Café", "cost":10, "seconds":8, "reward":22, "xp":5},
    {"name":"Pão de queijo", "cost":20, "seconds":15, "reward":45, "xp":10},
    {"name":"Bolo", "cost":35, "seconds":25, "reward":75, "xp":16},
    {"name":"Pizza", "cost":60, "seconds":40, "reward":130, "xp":25},
    {"name":"Suco de laranja", "cost":12, "seconds":10, "reward":24, "xp":3},
    {"name":"Suco de uva", "cost":16, "seconds":13, "reward":33, "xp":4},
    {"name":"Suco de limão", "cost":22, "seconds":17, "reward":45, "xp":5},
    {"name":"Suco de abacaxi", "cost":28, "seconds":21, "reward":60, "xp":6},
    {"name":"Pizza de queijo", "cost":75, "seconds":48, "reward":170, "xp":30},
    {"name":"Pizza de calabresa", "cost":95, "seconds":58, "reward":220, "xp":38},
    {"name":"Hambúrguer", "cost":45, "seconds":32, "reward":105, "xp":18},
    {"name":"Lasanha", "cost":85, "seconds":55, "reward":190, "xp":32},
    {"name":"Batata frita", "cost":25, "seconds":18, "reward":60, "xp":9}
]
var energy := 100
var ingredients := 30
var energy_clock := 0.0
var coins := 350
var xp := 0
var portions := 0
var tables := 3
var selected := 0
var decor_style := 0
var recipe_mastery := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
var recipes_menu: OptionButton
var recipe_window: AcceptDialog
var stove_end := [0, 0, 0, 0]
var stove_recipe := [0, 0, 0, 0]
var customer_clock := 0.0
var animation_clock := 0.0
var notice := "Bem-vindo ao Meu Café!"
var hud: Label
var info: Label
var stove_buttons: Array[Button] = []

func _ready() -> void:
    _load()
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(12, 12)
    panel.custom_minimum_size = Vector2(300, 0)
    layer.add_child(panel)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 8)
    panel.add_child(column)
    hud = Label.new()
    column.add_child(hud)
    recipes_menu = OptionButton.new()
    for recipe in RECIPES:
        recipes_menu.add_item("%s | %d moedas" % [recipe["name"], recipe["cost"]])
    recipes_menu.select(selected)
    recipes_menu.item_selected.connect(func(i: int): selected = i; _save())
    column.add_child(recipes_menu)
    var catalog := Button.new()
    catalog.text = "CARDÁPIO  |  Receitas e sucos"
    catalog.pressed.connect(_open_catalog)
    column.add_child(catalog)
    var decorate := Button.new()
    decorate.text = "DECORAÇÃO  |  Trocar piso e mesas"
    decorate.pressed.connect(_change_decor)
    column.add_child(decorate)
    var supply := Button.new()
    supply.text = "Comprar 20 ingredientes | 40 moedas"
    supply.pressed.connect(_buy_supply)
    column.add_child(supply)
    _create_catalog(layer)
    var preview_3d := Button.new()
    preview_3d.text = "VER RESTAURANTE 3D"
    preview_3d.pressed.connect(func(): _save(); get_tree().change_scene_to_file("res://Cafe3D.tscn"))
    column.add_child(preview_3d)
    for i in range(4):
        var button := Button.new()
        button.custom_minimum_size = Vector2(280, 42)
        button.pressed.connect(_stove.bind(i))
        column.add_child(button)
        stove_buttons.append(button)
    var buy := Button.new()
    buy.text = "Comprar mesa: 150 moedas"
    buy.pressed.connect(_buy_table)
    column.add_child(buy)
    info = Label.new()
    info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    info.custom_minimum_size = Vector2(280, 44)
    column.add_child(info)
    _refresh()

func _process(delta: float) -> void:
    energy_clock += delta
    if energy_clock >= 12.0:
        energy_clock = 0.0
        if energy < 100:
            energy += 1
            _save()
    animation_clock += delta
    customer_clock += delta
    if customer_clock >= 4.0:
        customer_clock = 0.0
        if portions > 0:
            portions -= 1
            coins += 18
            xp += 2
            notice = "Cliente atendido! +18 moedas"
            _save()
        else:
            notice = "Os clientes estão esperando comida!"
    _refresh()

func _stove(index: int) -> void:
    var now := int(Time.get_unix_time_from_system())
    if stove_end[index] == 0:
        var recipe: Dictionary = RECIPES[selected]
        if coins < int(recipe["cost"]):
            notice = "Moedas insuficientes!"
            return
        if energy < 5 or ingredients < 2:
            notice = "Faltam energia ou ingredientes!"
            return
        energy -= 5
        ingredients -= 2
        coins -= int(recipe["cost"])
        stove_recipe[index] = selected
        stove_end[index] = now + int(recipe["seconds"])
        notice = "Preparando %s!" % recipe["name"]
    elif now >= stove_end[index]:
        var recipe: Dictionary = RECIPES[stove_recipe[index]]
        stove_end[index] = 0
        portions += 5
        xp += int(recipe["xp"])
        recipe_mastery[stove_recipe[index]] += 1
        coins += int(recipe["reward"]) / 5
        notice = "%s pronto! +5 porções" % recipe["name"]
    else:
        notice = "Ainda está cozinhando!"
    _save()
    _refresh()

func _buy_table() -> void:
    if tables >= 8:
        notice = "Limite de 8 mesas alcançado."
    elif coins < 150:
        notice = "Faltam moedas para comprar mesa."
    else:
        coins -= 150
        tables += 1
        notice = "Mesa nova comprada!"
        _save()
    _refresh()

func _change_decor() -> void:
    decor_style = (decor_style + 1) % 3
    notice = ["Estilo: salão clássico", "Estilo: cafeteria de madeira", "Estilo: mármore"][decor_style]
    _save()
    _refresh()

func _create_catalog(layer: CanvasLayer) -> void:
    recipe_window = AcceptDialog.new()
    recipe_window.title = "Meu Café - Cardápio"
    recipe_window.size = Vector2i(650, 460)
    layer.add_child(recipe_window)
    var scroll := ScrollContainer.new()
    scroll.custom_minimum_size = Vector2(610, 365)
    recipe_window.add_child(scroll)
    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 8)
    scroll.add_child(layout)
    var title := Label.new()
    title.text = "RECEITAS  •  Básico  •  Bebidas  •  Especialidades"
    layout.add_child(title)
    for i in range(RECIPES.size()):
        var recipe: Dictionary = RECIPES[i]
        var button := Button.new()
        button.custom_minimum_size = Vector2(560, 46)
        button.text = "%s   |   %d moedas   |   +%d XP   |   %ds   |   Preparados: %d" % [recipe["name"], recipe["cost"], recipe["xp"], recipe["seconds"], recipe_mastery[i]]
        button.pressed.connect(_choose_recipe.bind(i))
        layout.add_child(button)

func _open_catalog() -> void:
    recipe_window.popup_centered(Vector2i(680, 490))

func _choose_recipe(i: int) -> void:
    selected = i
    recipes_menu.select(i)
    notice = "Receita selecionada: %s" % RECIPES[i]["name"]
    recipe_window.hide()
    _save()
    _refresh()

func _refresh() -> void:
    hud.text = "MEU CAFÉ  |  Nível %d\nMoedas: %d   XP: %d   Pratos: %d\nMesas: %d" % [1 + xp / 100, coins, xp, portions, tables]
    hud.text += "\nEnergia: %d/100 | Estoque: %d" % [energy, ingredients]
    var now := int(Time.get_unix_time_from_system())
    for i in range(4):
        if stove_end[i] == 0:
            stove_buttons[i].text = "Fogão %d: preparar" % (i + 1)
        elif now >= stove_end[i]:
            stove_buttons[i].text = "Fogão %d: RECOLHER PRATO" % (i + 1)
        else:
            stove_buttons[i].text = "Fogão %d: %ds restantes" % [i + 1, stove_end[i] - now]
    info.text = notice
    queue_redraw()

func _diamond(p: Vector2, color: Color) -> void:
    draw_colored_polygon(PackedVector2Array([p + Vector2(0,-H/2),p+Vector2(W/2,0),p+Vector2(0,H/2),p+Vector2(-W/2,0)]),color)

func _person(p: Vector2, shirt: Color, phase: float) -> void:
    var bounce := sin(phase) * 2.0
    draw_ellipse_shadow(p)
    draw_line(p+Vector2(-5,-2),p+Vector2(-6,11),Color("#4a5263"),5)
    draw_line(p+Vector2(5,-2),p+Vector2(6,11),Color("#4a5263"),5)
    draw_rect(Rect2(p+Vector2(-10,-24+bounce),Vector2(20,24)),shirt)
    draw_circle(p+Vector2(0,-32+bounce),11,Color("#f2bd91"))
    draw_arc(p+Vector2(0,-36+bounce),10,PI,TAU,12,Color("#51372d"),5)

func draw_ellipse_shadow(p: Vector2) -> void:
    draw_set_transform(p, 0, Vector2(1.0,0.35))
    draw_circle(Vector2.ZERO,15,Color(0.1,0.15,0.15,0.22))
    draw_set_transform(Vector2.ZERO)

func _wood_table(p: Vector2) -> void:
    draw_ellipse_shadow(p + Vector2(0, 18))
    draw_rect(Rect2(p + Vector2(-6, 1), Vector2(12, 23)), Color("#865332"))
    draw_circle(p + Vector2(0, 2), 29, Color("#72472e"))
    draw_circle(p + Vector2(0, -4), 29, Color("#c68a51") if decor_style == 1 else Color("#8b1827"))
    draw_arc(p + Vector2(0, -4), 23, 0, TAU, 32, Color("#f3ca8c") if decor_style == 1 else Color("#f4d3c6"), 2)
    draw_line(p + Vector2(-17, -11), p + Vector2(18, 3), Color("#a66d3e"), 2)
    for dx in [-39, 30]:
        draw_rect(Rect2(p + Vector2(dx, -8), Vector2(12, 26)), Color("#75462f"))
        draw_rect(Rect2(p + Vector2(dx - 3, -14), Vector2(18, 9)), Color("#dcab75"))

func _cooker(p: Vector2, index: int) -> void:
    draw_rect(Rect2(p + Vector2(-33, -17), Vector2(67, 44)), Color("#4d6875"))
    draw_rect(Rect2(p + Vector2(-29, -33), Vector2(59, 28)), Color("#d8e0e2"))
    draw_rect(Rect2(p + Vector2(-25, -29), Vector2(51, 19)), Color("#9eb4bc"))
    for dx in [-15, 15]:
        draw_circle(p + Vector2(dx, -20), 10, Color("#343a42"))
        draw_circle(p + Vector2(dx, -20), 6, Color("#6e777c"))
    draw_rect(Rect2(p + Vector2(-24, 0), Vector2(49, 18)), Color("#293f4a"))
    if index == 3:
        draw_rect(Rect2(p + Vector2(-27, -41), Vector2(54, 10)), Color("#b75c3a"))
        draw_circle(p + Vector2(0, -40), 9, Color("#e9c07d"))
        for angle in [0.0, 2.1, 4.2]:
            draw_circle(p + Vector2(cos(angle)*5, -40 + sin(angle)*5), 2, Color("#c94f39"))
    draw_rect(Rect2(p + Vector2(-19, 4), Vector2(39, 10)), Color("#87a9b7"))
    for dx in [-20, 0, 20]:
        draw_circle(p + Vector2(dx, -3), 2.5, Color("#f4d8a2"))
    if stove_end[index] > 0:
        draw_circle(p + Vector2(0, -41), 13, Color("#6b3e2b"))
        draw_circle(p + Vector2(0, -43), 10, Color("#f2b64e"))
        for j in range(3):
            var smoke := sin(animation_clock * 2.0 + float(j)) * 3.0
            draw_circle(p + Vector2(-8 + j * 8 + smoke, -58 - j * 5), 5, Color(1, 1, 1, 0.35))

func _draw() -> void:
    draw_rect(Rect2(-100, -100, 1200, 800), Color("#8bc7b0"))
    draw_rect(Rect2(314, 44, 649, 454), Color("#4b704d") if decor_style == 0 else Color("#aa6b49"))
    for x in range(9):
        for y in range(9):
            var p := Vector2(638 + (x-y)*W/2, 72 + (x+y)*H/2)
            var base := (Color("#f8f8f4") if (x+y)%2==0 else Color("#e0e2df")) if decor_style == 0 else (Color("#c78c58") if (x+y)%2==0 else Color("#b67c4c"))
            if decor_style == 2:
                base = Color("#e7e5f2") if (x+y)%2==0 else Color("#b8c1d0")
            _diamond(p, base)
            draw_line(p + Vector2(-W/2, 0), p + Vector2(0, H/2), Color("#cba57c"), 1)
            draw_line(p + Vector2(0, H/2), p + Vector2(W/2, 0), Color("#fff4d9"), 1)
            if (x * 3 + y) % 5 == 0:
                draw_circle(p + Vector2(0, 2), 1.5, Color("#d8b78e"))
    draw_line(Vector2(638, 54), Vector2(962, 216), Color("#704c3b"), 13)
    draw_line(Vector2(638, 54), Vector2(314, 216), Color("#704c3b"), 13)
    draw_line(Vector2(638, 59), Vector2(956, 218), Color("#f5cb94"), 4)
    draw_line(Vector2(638, 59), Vector2(320, 218), Color("#f5cb94"), 4)
    # Decoracao de parede: quadros e plantas.
    for i in range(3):
        var frame := Vector2(514 + i * 92, 111 + i * 24)
        draw_rect(Rect2(frame, Vector2(42, 35)), Color("#6e4933"))
        draw_rect(Rect2(frame + Vector2(4, 4), Vector2(34, 27)), Color("#fff0ce"))
        draw_circle(frame + Vector2(21, 17), 9, [Color("#e89c6a"), Color("#8fc2a5"), Color("#c8a3db")][i])
    for i in range(4):
        _cooker(Vector2(650 + i*69, 168 + i*23), i)
    # Balcao de atendimento com vitrine e caixa.
    draw_rect(Rect2(494, 225, 130, 59), Color("#f2f1e9") if decor_style == 0 else Color("#7d4933"))
    for j in range(5):
        draw_line(Vector2(501 + j*25, 235), Vector2(501 + j*25, 281), Color("#9b6040"), 2)
    draw_rect(Rect2(488, 214, 142, 18), Color("#972b38") if decor_style == 0 else Color("#e5b47b"))
    draw_line(Vector2(489, 216), Vector2(628, 216), Color("#fff0bc"), 3)
    draw_rect(Rect2(586, 192, 27, 23), Color("#dce8e3"))
    draw_rect(Rect2(590, 195, 19, 13), Color("#74b7a2"))
    # Balcao buffet central com pratos coloridos.
    draw_rect(Rect2(636, 263, 166, 26), Color("#dedede"))
    draw_rect(Rect2(640, 253, 158, 14), Color("#333d42"))
    for k in range(4):
        var dish := Vector2(655 + k * 40, 254)
        draw_circle(dish, 14, Color("#faf9ee"))
        draw_circle(dish, 10, [Color("#df9b3b"), Color("#7ea657"), Color("#d46d44"), Color("#edc66c")][k])
    for i in range(tables):
        var p := Vector2(470 + (i%4)*103, 333 + int(i/4)*80)
        _wood_table(p)
        if i < 3:
            _person(p + Vector2(42, 14), [Color("#ed7785"), Color("#76a8e9"), Color("#c69be8")][i], animation_clock*2+i)
    _person(Vector2(586 + sin(animation_clock)*28, 280), Color("#f8f8ef"), animation_clock*5)
    for i in range(3):
        var plant := Vector2(365 + i*270, 447)
        draw_rect(Rect2(plant + Vector2(-10, 0), Vector2(20, 24)), Color("#a65f45"))
        draw_circle(plant + Vector2(0, -13), 18, Color("#397b52"))
        draw_circle(plant + Vector2(-9, -18), 12, Color("#65ae6b"))
        draw_circle(plant + Vector2(10, -19), 11, Color("#4d985d"))
    draw_rect(Rect2(325, 475, 620, 14), Color("#b58e67"))

func _save() -> void:
    var c := ConfigFile.new()
    for key in ["coins","xp","portions","tables","selected","stove_end","stove_recipe","decor_style","recipe_mastery","energy","ingredients"]:
        c.set_value("game",key,get(key))
    c.save("user://meu_cafe.cfg")

func _load() -> void:
    var c := ConfigFile.new()
    if c.load("user://meu_cafe.cfg") != OK:
        return
    energy = clampi(int(c.get_value("game","energy",100)),0,100)
    ingredients = maxi(0,int(c.get_value("game","ingredients",30)))
    coins = int(c.get_value("game","coins",350))
    xp = int(c.get_value("game","xp",0))
    portions = int(c.get_value("game","portions",0))
    tables = clampi(int(c.get_value("game","tables",3)),3,8)
    selected = clampi(int(c.get_value("game","selected",0)),0,RECIPES.size()-1)
    decor_style = clampi(int(c.get_value("game","decor_style",0)),0,2)
    var saved_mastery: Array = c.get_value("game","recipe_mastery",[0,0,0,0,0,0,0,0])
    for i in range(mini(saved_mastery.size(), RECIPES.size())):
        recipe_mastery[i] = int(saved_mastery[i])
    var ends: Array = c.get_value("game","stove_end",[0,0,0])
    var indexes: Array = c.get_value("game","stove_recipe",[0,0,0])
    for i in range(mini(ends.size(), stove_end.size())):
        stove_end[i] = int(ends[i])
    for i in range(mini(indexes.size(), stove_recipe.size())):
        stove_recipe[i] = clampi(int(indexes[i]), 0, RECIPES.size()-1)

func _buy_supply() -> void:
    if coins < 40:
        notice = "Moedas insuficientes para estoque."
        return
    coins -= 40
    ingredients += 20
    notice = "Estoque abastecido!"
    _save()
    _refresh()
