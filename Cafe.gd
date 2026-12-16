extends Node2D
var coins: int = 1000
var xp: int = 0
var portions: int = 0
var stoves: Array = [0,0,0]
var recipes = [["Café",5,10,5],["Pão de queijo",10,20,8],["Bolo",20,35,12],["Sanduíche",30,45,16],["Sopa",45,60,20],["Pizza",60,80,30]]
var selected: int = 0
var satisfaction: int = 100
var spoiled: int = 0
var tables: int = 4
var info: Label
var stove_recipe: Array = [0,0,0]
var hud: Label
var stove_buttons: Array[Button] = []
var customer_timer: float = 0
var animation_time: float = 0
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
	info = Label.new()
	info.position = Vector2(20,290)
	ui.add_child(info)
	var buy := Button.new()
	buy.text = "Comprar mesa (250 moedas)"
	buy.position = Vector2(20,350)
	buy.pressed.connect(_buy_table)
	ui.add_child(buy)
	_refresh()
func _buy_table():
	if coins >= 250 and tables < 8:
		coins -= 250
		tables += 1
		_save_game()
func _stove_pressed(i: int):
	var now := int(Time.get_unix_time_from_system())
	if stoves[i] == 0:
		var cost: int = recipes[selected][2]
		if coins < cost: return
		coins -= cost
		stove_recipe[i] = selected
		stoves[i] = now + int(recipes[selected][1])
	elif stoves[i] <= now:
		if now > stoves[i] + 120:
			spoiled += 1
		else:
			portions += 5 + int(stove_recipe[i])
			xp += int(recipes[stove_recipe[i]][3])
		stoves[i] = 0
	_save_game()
	_refresh()
func _process(delta: float):
	animation_time += delta
	customer_timer += delta
	if customer_timer >= 3:
		customer_timer = 0
		if portions > 0:
			portions -= 1
			coins += 20
			xp += 1
			satisfaction = mini(100,satisfaction+2)
			_save_game()
		else:
			satisfaction = maxi(0,satisfaction-1)
	_refresh()
func _refresh():
	hud.text = "Meu Café   |   Moedas: %d   XP: %d   Porções: %d" % [coins,xp,portions]
	var now := int(Time.get_unix_time_from_system())
	for i in range(3):
		stove_buttons[i].text = "Fogão %d: cozinhar" % (i+1) if stoves[i] == 0 else ("Recolher prato" if stoves[i] <= now else "Preparando: %ds" % (stoves[i]-now))
	if is_instance_valid(info):
		info.text = "Nível: %d | Satisfação: %d%%\nMesas: %d | Pratos perdidos: %d" % [1+int(xp/100),satisfaction,tables,spoiled]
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
	for i in range(tables):
		var p := Vector2(500+(i%4)*65,280+int(i/4)*75)
		draw_circle(p,24,Color("#925e3d"))
		draw_rect(Rect2(p+Vector2(-35,-10),Vector2(12,20)),Color("#bd8054"))
		draw_rect(Rect2(p+Vector2(23,-10),Vector2(12,20)),Color("#bd8054"))
	# Balcoes e personagens provisórios desenhados em camadas.
	for i in range(2):
		var p := Vector2(690+i*52,235+i*24)
		draw_rect(Rect2(p,Vector2(48,30)),Color("#a46d45"))
		draw_rect(Rect2(p-Vector2(0,8),Vector2(48,12)),Color("#fff1d0"))
		if portions > 0:
			draw_circle(p+Vector2(24,-3),9,Color("#ffffff"))
			draw_circle(p+Vector2(24,-3),5,Color("#e69a42"))
	for i in range(3):
		if stoves[i] > int(Time.get_unix_time_from_system()):
			for j in range(3):
				var t := fposmod(animation_time*0.7+j/3.0,1.0)
				draw_circle(Vector2(472+i*65+sin(t*6.0)*5,150+i*20-t*30),4+t*4,Color(1,1,1,(1-t)*0.55))
	var phase := fposmod(animation_time/8.0,1.0)
	var waiter := Vector2(650,245).lerp(Vector2(610,365),1.0-abs(phase*2.0-1.0))
	_draw_person(waiter,Color("#ffffff"),true)
	for i in range(3):
		var t := fposmod(animation_time/12.0+i/3.0,1.0)
		var p := Vector2(420,320).lerp(Vector2(505+i*48,350+i*14),minf(t*3.0,1.0))
		_draw_person(p,Color.from_hsv(i*0.28,0.65,0.8),t<0.33)
func _draw_person(p: Vector2, shirt: Color, walking: bool):
	var swing := sin(animation_time*12.0)*4.0 if walking else 0.0
	draw_circle(p+Vector2(0,2),10,Color(0,0,0,0.18))
	draw_line(p+Vector2(-4,-12),p+Vector2(-5+swing,0),Color("#39404d"),5,true)
	draw_line(p+Vector2(4,-12),p+Vector2(5-swing,0),Color("#39404d"),5,true)
	draw_rect(Rect2(p+Vector2(-8,-28),Vector2(16,18)),shirt)
	draw_line(p+Vector2(-8,-24),p+Vector2(-12,-15+swing),Color("#e9b68e"),4,true)
	draw_line(p+Vector2(8,-24),p+Vector2(12,-15-swing),Color("#e9b68e"),4,true)
	draw_circle(p+Vector2(0,-35),10,Color("#e9b68e"))
	draw_arc(p+Vector2(0,-35),9,PI,TAU,16,Color("#493125"),5,true)
	draw_circle(p+Vector2(-3,-35),1.2,Color("#352b25"))
	draw_circle(p+Vector2(3,-35),1.2,Color("#352b25"))
func _save_game():
	var c := ConfigFile.new()
	c.set_value("cafe","coins",coins)
	c.set_value("cafe","xp",xp)
	c.set_value("cafe","portions",portions)
	c.set_value("cafe","stoves",stoves)
	c.set_value("cafe","tables",tables)
	c.set_value("cafe","spoiled",spoiled)
	c.set_value("cafe","satisfaction",satisfaction)
	c.set_value("cafe","stove_recipe",stove_recipe)
	c.save("user://cafe.cfg")
func _load_game():
	var c := ConfigFile.new()
	if c.load("user://cafe.cfg") == OK:
		tables = clampi(int(c.get_value("cafe","tables",4)),4,8)
		spoiled = int(c.get_value("cafe","spoiled",0))
		satisfaction = int(c.get_value("cafe","satisfaction",100))
		var sr = c.get_value("cafe","stove_recipe",[0,0,0])
		if sr is Array and sr.size() == 3:
			stove_recipe = sr
		coins = int(c.get_value("cafe","coins",1000))
		xp = int(c.get_value("cafe","xp",0))
		portions = int(c.get_value("cafe","portions",0))
		var saved = c.get_value("cafe","stoves",[0,0,0])
		if saved is Array and saved.size() == 3:
			stoves = saved
