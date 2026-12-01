extends Node2D

const Depot = preload("res://depot.gd")
const PLAYER_SPEED := 182.0
const CHASE_RADIUS := 145.0
const MAX_HEALTH := 3
const RETRY_BUTTON := Rect2(388, 283, 184, 49)
const JOYSTICK_RADIUS := 40.0
const SPRITES := preload("res://assets/depot_sprites.png")
const SURVIVOR_SPRITE := Rect2(138, 34, 341, 592)
const ZOMBIE_SPRITE := Rect2(768, 16, 309, 599)
const BATTERY_SPRITE := Rect2(150, 814, 330, 262)
const GATE_SPRITE := Rect2(742, 640, 396, 601)
const CREAM := Color("#ded9cc")
const MUTED := Color("#9ca39e")
const AMBER := Color("#ceaa71")
const MINT := Color("#9eb6a2")
const RED := Color("#bd7562")

enum State { PLAYING, WON, LOST }


class Zombie:
	var position: Vector2
	var patrol: Array
	var patrol_index := 1
	var facing := Vector2.RIGHT
	var chasing := false
	var speed: float

	func _init(spawn: Vector2, route: Array, movement_speed: float) -> void:
		position = spawn
		patrol = route
		speed = movement_speed


@onready var depot: Depot = $Depot
var player := Vector2.ZERO
var player_facing := Vector2.RIGHT
var zombies: Array[Zombie] = []
var batteries: Array[Vector2] = []
var health := MAX_HEALTH
var protection := 0.0
var elapsed := 0.0
var state := State.PLAYING
var touch_index := -1
var touch_origin := Vector2.ZERO
var touch_vector := Vector2.ZERO


func _ready() -> void:
	_restart()


func _restart() -> void:
	state = State.PLAYING
	player = depot.center(Depot.START)
	player_facing = Vector2.RIGHT
	health = MAX_HEALTH
	protection = 0.0
	elapsed = 0.0
	_clear_touch()
	batteries.clear()
	for cell: Vector2i in Depot.BATTERY_CELLS:
		batteries.append(depot.center(cell))
	zombies.clear()
	for i in range(Depot.PATROLS.size()):
		var route: Array = Depot.PATROLS[i]
		zombies.append(Zombie.new(depot.center(route[0]), route, 57.0 + 4.0 * i))
	depot.aim_flashlight(player, player_facing)
	queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if state != State.PLAYING:
				if RETRY_BUTTON.has_point(event.position):
					_restart()
			elif touch_index == -1:
				touch_index = event.index
				touch_origin = event.position
		elif event.index == touch_index:
			_clear_touch()
	elif event is InputEventScreenDrag and event.index == touch_index:
		touch_vector = (event.position - touch_origin).limit_length(JOYSTICK_RADIUS)
	elif state != State.PLAYING:
		if event.is_action_pressed("ui_accept"):
			_restart()
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if RETRY_BUTTON.has_point(event.position):
				_restart()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_clear_touch()


func _clear_touch() -> void:
	touch_index = -1
	touch_vector = Vector2.ZERO


func _physics_process(delta: float) -> void:
	if state != State.PLAYING:
		return

	elapsed += delta
	protection = maxf(0.0, protection - delta)
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if touch_index != -1:
		direction = touch_vector / JOYSTICK_RADIUS
	if direction.length_squared() > 0.01:
		player_facing = direction.normalized()
		player = depot.move_actor(player, direction * PLAYER_SPEED * delta, 11.0)
		depot.aim_flashlight(player, player_facing)

	for index in range(batteries.size() - 1, -1, -1):
		if player.distance_to(batteries[index]) < 21.0:
			batteries.remove_at(index)

	for zombie: Zombie in zombies:
		_move_zombie(zombie, delta)
		if protection == 0.0 and player.distance_to(zombie.position) < 22.0:
			health -= 1
			protection = 1.35
			if health == 0:
				state = State.LOST
				break

	if state == State.PLAYING and batteries.is_empty() and player.distance_to(depot.center(Depot.EXIT)) < 24.0:
		state = State.WON
	if state != State.PLAYING:
		_clear_touch()
	queue_redraw()


func _move_zombie(zombie: Zombie, delta: float) -> void:
	var patrol_goal := depot.center(zombie.patrol[zombie.patrol_index])
	zombie.chasing = zombie.position.distance_to(player) < CHASE_RADIUS
	if not zombie.chasing and zombie.position.distance_to(patrol_goal) < 3.0:
		zombie.patrol_index = (zombie.patrol_index + 1) % zombie.patrol.size()
		patrol_goal = depot.center(zombie.patrol[zombie.patrol_index])

	var goal := player if zombie.chasing else patrol_goal
	var waypoint := depot.next_step(zombie.position, goal)
	var speed := zombie.speed * (1.65 if zombie.chasing else 1.0)
	var motion := (waypoint - zombie.position).limit_length(speed * delta)
	var previous := zombie.position
	zombie.position = depot.move_actor(previous, motion, 10.0)
	if zombie.position.distance_squared_to(previous) > 0.001:
		zombie.facing = previous.direction_to(zombie.position)


func _draw() -> void:
	_draw_gate()
	for battery: Vector2 in batteries:
		_draw_battery(battery)
	for zombie: Zombie in zombies:
		_draw_zombie(zombie)
	if protection == 0.0 or int(protection * 13.0) % 2 == 0:
		_draw_player()
	_draw_hud()
	if touch_index != -1:
		draw_circle(touch_origin, JOYSTICK_RADIUS, Color(0.70, 0.83, 0.77, 0.14), true, -1.0, true)
		draw_arc(touch_origin, JOYSTICK_RADIUS, 0.0, TAU, 32, Color(0.70, 0.83, 0.77, 0.50), 1.5, true)
		draw_circle(touch_origin + touch_vector, 13.0, Color(0.73, 0.90, 0.82, 0.56), true, -1.0, true)
	if state != State.PLAYING:
		_draw_result()


func _draw_gate() -> void:
	var location := depot.center(Depot.EXIT)
	var color := MINT if batteries.is_empty() else RED
	draw_rect(Rect2(location - Vector2(16, 21), Vector2(35, 48)), Color(0.03, 0.04, 0.04, 0.6))
	draw_texture_rect_region(SPRITES, Rect2(location - Vector2(15, 23), Vector2(30, 46)), GATE_SPRITE)
	draw_rect(Rect2(location + Vector2(9, -16), Vector2(4, 5)), color)
	_text(location + Vector2(-12, 39), "EXIT", 12, color)


func _draw_battery(location: Vector2) -> void:
	draw_set_transform(location + Vector2(2, 3), 0.0, Vector2(1.0, 0.69))
	draw_circle(Vector2.ZERO, 13.0, Color(0.025, 0.03, 0.025, 0.49), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect_region(SPRITES, Rect2(location - Vector2(11, 8), Vector2(22, 17.5)), BATTERY_SPRITE)


func _draw_zombie(zombie: Zombie) -> void:
	var sway := sin(elapsed * (11.0 if zombie.chasing else 7.0) + zombie.speed) * 0.10
	var shade := Color("#e0dbcf") if zombie.chasing else Color("#bfcbc1")
	_draw_character(zombie.position, zombie.facing.angle() + PI * 0.5 + sway, Vector2(22, 42), ZOMBIE_SPRITE, shade)


func _draw_player() -> void:
	_draw_character(player, player_facing.angle() + PI * 0.5, Vector2(24, 42), SURVIVOR_SPRITE, Color(1.23, 1.20, 1.13))
	var lens := player + player_facing * 19.0 + player_facing.orthogonal() * 6.0
	draw_circle(lens, 3.2, Color(0.93, 0.91, 0.78, 0.19), true, -1.0, true)
	draw_circle(lens, 1.5, Color("#e6e3ca"), true, -1.0, true)


func _draw_character(location: Vector2, angle: float, size: Vector2, sprite: Rect2, tint: Color) -> void:
	draw_set_transform(location + Vector2(3, 5), angle, Vector2(1.0, 1.65))
	draw_circle(Vector2.ZERO, 10.0, Color(0.02, 0.027, 0.025, 0.56), true, -1.0, true)
	draw_set_transform(location, angle)
	draw_texture_rect_region(SPRITES, Rect2(-size * 0.5, size), sprite, tint)
	draw_set_transform(Vector2.ZERO)


func _draw_hud() -> void:
	_text(Vector2(40, 43), "NIGHT DEPOT", 23, CREAM)
	var collected := Depot.BATTERY_CELLS.size() - batteries.size()
	_text(Vector2(423, 42), "BATTERIES   %d / %d" % [collected, Depot.BATTERY_CELLS.size()], 14, AMBER)
	_text(Vector2(775, 42), "HEALTH", 14, MUTED)
	for i in range(MAX_HEALTH):
		var color := RED if i < health else Color("#363933")
		draw_rect(Rect2(842 + i * 23, 34, 17, 6), color)
	var objective := "Exit powered. Reach the green gate." if batteries.is_empty() else "Collect the batteries to power the exit."
	_text(Vector2(40, 460), objective, 15, MINT if batteries.is_empty() else CREAM)
	_text(Vector2(669, 460), "Drag to move  /  WASD or arrows", 14, MUTED)


func _draw_result() -> void:
	draw_rect(Rect2(0, 0, 960, 480), Color(0.03, 0.05, 0.05, 0.77))
	draw_rect(Rect2(270, 147, 420, 204), Color("#171d1d"))
	draw_rect(Rect2(270, 147, 420, 204), Color("#565d55"), false, 2.0)
	if state == State.WON:
		_center_text(210, "Escaped the depot", 35, MINT)
		_center_text(251, "All batteries secured in %.1f s." % elapsed, 18, CREAM)
	else:
		_center_text(210, "Overrun", 35, RED)
		_center_text(251, "Batteries secured: %d / %d" % [
			Depot.BATTERY_CELLS.size() - batteries.size(), Depot.BATTERY_CELLS.size()
		], 18, CREAM)
	draw_rect(RETRY_BUTTON, MINT)
	_center_text(314, "Play again", 20, Color("#19231e"))


func _text(at: Vector2, message: String, size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, at, message, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _center_text(y: float, message: String, size: int, color: Color) -> void:
	var width := ThemeDB.fallback_font.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	_text(Vector2((960.0 - width) * 0.5, y), message, size, color)
