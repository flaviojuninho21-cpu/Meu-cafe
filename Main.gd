extends Node2D

const W := 72.0
const H := 36.0
const RECIPES := [
    {"name":"Café", "cost":10, "seconds":8, "reward":22, "xp":5},
    {"name":"Pão de queijo", "cost":20, "seconds":15, "reward":45, "xp":10},
    {"name":"Bolo", "cost":35, "seconds":25, "reward":75, "xp":16},
    {"name":"Pizza", "cost":60, "seconds":40, "reward":130, "xp":25}
]
var coins := 350
var xp := 0
var portions := 0
var tables := 3
var selected := 0
var stove_end := [0, 0, 0]
var stove_recipe := [0, 0, 0]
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
    var recipes_menu := OptionButton.new()
    for recipe in RECIPES:
        recipes_menu.add_item("%s | %d moedas" % [recipe["name"], recipe["cost"]])
    recipes_menu.selected = selected
    recipes_menu.item_selected.connect(func(i: int): selected = i; _save())
    column.add_child(recipes_menu)
    for i in range(3):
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
        coins -= int(recipe["cost"])
        stove_recipe[index] = selected
        stove_end[index] = now + int(recipe["seconds"])
        notice = "Preparando %s!" % recipe["name"]
    elif now >= stove_end[index]:
        var recipe: Dictionary = RECIPES[stove_recipe[index]]
        stove_end[index] = 0
        portions += 5
        xp += int(recipe["xp"])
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

func _refresh() -> void:
    hud.text = "MEU CAFÉ  |  Nível %d\nMoedas: %d   XP: %d   Pratos: %d\nMesas: %d" % [1 + xp / 100, coins, xp, portions, tables]
    var now := int(Time.get_unix_time_from_system())
    for i in range(3):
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

func _draw() -> void:
    draw_rect(Rect2(-100,-100,1200,800),Color("#80c9c2"))
    draw_rect(Rect2(315,44,630,480),Color("#67a88d"))
    for x in range(9):
        for y in range(9):
            var p := Vector2(638+(x-y)*W/2,72+(x+y)*H/2)
            _diamond(p,Color("#f8e8c8") if (x+y)%2==0 else Color("#e6d2ad"))
    draw_line(Vector2(638,54),Vector2(962,216),Color("#b87e64"),10)
    draw_line(Vector2(638,54),Vector2(314,216),Color("#b87e64"),10)
    for i in range(3):
        var p := Vector2(665+i*73,176+i*24)
        draw_rect(Rect2(p+Vector2(-30,-26),Vector2(62,44)),Color("#7a9da9"))
        draw_rect(Rect2(p+Vector2(-26,-34),Vector2(54,15)),Color("#c9d7db"))
        draw_circle(p+Vector2(-12,-26),8,Color("#414a53"))
        draw_circle(p+Vector2(14,-26),8,Color("#414a53"))
        if stove_end[i] > 0:
            draw_circle(p+Vector2(0,-50-sin(animation_clock*3+i)*3),7,Color(1,1,1,0.5))
    draw_rect(Rect2(504,225,110,52),Color("#a36a46"))
    draw_rect(Rect2(498,215,122,17),Color("#e5ae6d"))
    for i in range(tables):
        var p := Vector2(470+(i%4)*103,333+(i/4)*80)
        draw_ellipse_shadow(p+Vector2(0,15))
        draw_circle(p,25,Color("#ad764e"))
        draw_circle(p+Vector2(0,-5),25,Color("#dfad72"))
        draw_rect(Rect2(p+Vector2(-36,-7),Vector2(12,24)),Color("#996748"))
        draw_rect(Rect2(p+Vector2(24,-7),Vector2(12,24)),Color("#996748"))
        if i < 3:
            _person(p+Vector2(42,14),[Color("#ed7785"),Color("#76a8e9"),Color("#c69be8")][i],animation_clock*2+i)
    _person(Vector2(586+sin(animation_clock)*28,280),Color("#f8f8ef"),animation_clock*5)
    draw_rect(Rect2(325,475,620,14),Color("#b58e67"))

func _save() -> void:
    var c := ConfigFile.new()
    for key in ["coins","xp","portions","tables","selected","stove_end","stove_recipe"]:
        c.set_value("game",key,get(key))
    c.save("user://meu_cafe.cfg")

func _load() -> void:
    var c := ConfigFile.new()
    if c.load("user://meu_cafe.cfg") != OK:
        return
    coins = int(c.get_value("game","coins",350))
    xp = int(c.get_value("game","xp",0))
    portions = int(c.get_value("game","portions",0))
    tables = clampi(int(c.get_value("game","tables",3)),3,8)
    selected = clampi(int(c.get_value("game","selected",0)),0,RECIPES.size()-1)
    var ends: Array = c.get_value("game","stove_end",[0,0,0])
    var indexes: Array = c.get_value("game","stove_recipe",[0,0,0])
    if ends.size() == 3:
        stove_end = ends
    if indexes.size() == 3:
        stove_recipe = indexes
