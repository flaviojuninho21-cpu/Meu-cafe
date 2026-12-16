extends Node2D
var coins: int = 1000
var xp: int = 0
var portions: int = 0
var stoves: Array = [0,0,0]
var recipes = [["Café",5,10,5],["Pão de queijo",10,20,8],["Bolo",20,35,12],["Sanduíche",30,45,16],["Sopa",45,60,20],["Pizza",60,80,30]]
var selected: int = 0
var hud: Label
var stove_buttons: Array[Button] = []
var customer_timer: float = 0
func _ready():
	_load_game()
	var ui := CanvasLayer.new()
	add_child(ui)
	hud = Label.new()
	hud.position = Vector2(20,12)
	ui.add_child(hud)
	var menu := OptionButton.new()
	menu.position = Vector2(20,55)
	for recipe in recipes:
		menu.add_item("%s - %d moedas / %ds" % [recipe[0],recipe[2],recipe[1]])
	menu.item_selected.connect(func(i): selected = i)
	ui.add_child(menu)
	for i in range(3):
		var b := Button.new()
		b.position = Vector2(20,110+i*55)
		b.custom_minimum_size = Vector2(210,48)
		b.pressed.connect(_stove_pressed.bind(i))
		ui.add_child(b)
		stove_buttons.append(b)
	_refresh()
func _stove_pressed(i: int):
	var now := int(Time.get_unix_time_from_system())
	if stoves[i] == 0:
		var cost: int = recipes[selected][2]
		if coins < cost: return
		coins -= cost
		stoves[i] = now + int(recipes[selected][1])
	elif stoves[i] <= now:
		stoves[i] = 0
		portions += 5
		xp += 5
	_save_game()
	_refresh()
func _process(delta: float):
	customer_timer += delta
	if customer_timer >= 3:
		customer_timer = 0
		if portions > 0:
			portions -= 1
			coins += 20
			xp += 1
			_save_game()
	_refresh()
func _refresh():
	hud.text = "Meu Café   |   Moedas: %d   XP: %d   Porções: %d" % [coins,xp,portions]
	var now := int(Time.get_unix_time_from_system())
	for i in range(3):
		stove_buttons[i].text = "Fogão %d: cozinhar" % (i+1) if stoves[i] == 0 else ("Recolher prato" if stoves[i] <= now else "Preparando: %ds" % (stoves[i]-now))
	queue_redraw()
func _draw():
	draw_rect(Rect2(0,0,960,540),Color("#293c45"))
	for x in range(8):
		for y in range(8):
			var p := Vector2(600+(x-y)*35,105+(x+y)*19)
			draw_colored_polygon(PackedVector2Array([p,p+Vector2(35,19),p+Vector2(0,38),p+Vector2(-35,19)]),Color("#ead7b5") if (x+y)%2==0 else Color("#d7b98e"))
	for i in range(3):
		draw_rect(Rect2(460+i*65,155+i*20,48,35),Color("#647784"))
		draw_circle(Vector2(472+i*65,166+i*20),7,Color("#303030"))
	for i in range(4):
		var p := Vector2(540+(i%2)*100,280+int(i/2)*75)
		draw_circle(p,24,Color("#925e3d"))
		draw_rect(Rect2(p+Vector2(-35,-10),12,20),Color("#bd8054"))
		draw_rect(Rect2(p+Vector2(23,-10),12,20),Color("#bd8054"))
func _save_game():
	var c := ConfigFile.new()
	c.set_value("cafe","coins",coins)
	c.set_value("cafe","xp",xp)
	c.set_value("cafe","portions",portions)
	c.set_value("cafe","stoves",stoves)
	c.save("user://cafe.cfg")
func _load_game():
	var c := ConfigFile.new()
	if c.load("user://cafe.cfg") == OK:
		coins = int(c.get_value("cafe","coins",1000))
		xp = int(c.get_value("cafe","xp",0))
		portions = int(c.get_value("cafe","portions",0))
		var saved = c.get_value("cafe","stoves",[0,0,0])
		if saved is Array and saved.size() == 3:
			stoves = saved
