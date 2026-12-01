extends Node2D

const TILE := 40
const ORIGIN := Vector2(40, 68)
const SIZE := Vector2i(22, 9)
const FLOOR := Rect2(ORIGIN, Vector2(SIZE) * TILE)
const START := Vector2i(1, 4)
const EXIT := Vector2i(20, 4)
const BATTERY_CELLS := [
	Vector2i(2, 1), Vector2i(8, 3), Vector2i(9, 8), Vector2i(15, 1), Vector2i(19, 7),
]
const PATROLS := [
	[Vector2i(5, 4), Vector2i(5, 7), Vector2i(1, 7), Vector2i(1, 5)],
	[Vector2i(8, 1), Vector2i(11, 1), Vector2i(11, 3), Vector2i(8, 3)],
	[Vector2i(10, 7), Vector2i(13, 7), Vector2i(13, 4), Vector2i(10, 4)],
	[Vector2i(17, 2), Vector2i(20, 2), Vector2i(20, 5), Vector2i(17, 5)],
	[Vector2i(20, 7), Vector2i(16, 7), Vector2i(16, 5), Vector2i(20, 5)],
]
const BARRIERS := [
	Rect2i(3, 2, 3, 1),
	Rect2i(3, 5, 1, 2),
	Rect2i(6, 6, 3, 1),
	Rect2i(7, 2, 1, 2),
	Rect2i(10, 2, 1, 1),
	Rect2i(10, 5, 3, 1),
	Rect2i(13, 1, 1, 3),
	Rect2i(15, 4, 1, 3),
	Rect2i(18, 1, 2, 1),
	Rect2i(18, 3, 1, 2),
	Rect2i(17, 6, 3, 1),
]
const SURFACES := preload("res://assets/depot_surfaces.png")
const ASPHALT := Rect2(4, 4, 616, 616)
const CONTAINER_ROOFS := [Rect2(630, 2, 622, 623), Rect2(2, 628, 623, 624), Rect2(630, 628, 622, 624)]

@onready var lighting: ShaderMaterial = $Lighting.material

var navigation := AStarGrid2D.new()
var walls: Array[Rect2] = []


func _ready() -> void:
	navigation.region = Rect2i(Vector2i.ZERO, SIZE)
	navigation.cell_size = Vector2(TILE, TILE)
	navigation.offset = ORIGIN + Vector2.ONE * (TILE * 0.5)
	navigation.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	navigation.update()
	for barrier: Rect2i in BARRIERS:
		navigation.fill_solid_region(barrier)
		walls.append(Rect2(ORIGIN + Vector2(barrier.position) * TILE, Vector2(barrier.size) * TILE))


func center(cell: Vector2i) -> Vector2:
	return ORIGIN + (Vector2(cell) + Vector2(0.5, 0.5)) * TILE


func next_step(from: Vector2, goal: Vector2) -> Vector2:
	var path := navigation.get_point_path(
		Vector2i(((from - ORIGIN) / TILE).floor()),
		Vector2i(((goal - ORIGIN) / TILE).floor())
	)
	return path[1] if path.size() > 1 else goal


func move_actor(from: Vector2, motion: Vector2, radius: float) -> Vector2:
	# Resolve one axis at a time so actors can slide along container edges.
	var horizontal := from + Vector2(motion.x, 0)
	if not _blocked(horizontal, radius):
		from.x = horizontal.x
	var vertical := from + Vector2(0, motion.y)
	if not _blocked(vertical, radius):
		from.y = vertical.y
	return from


func _blocked(point: Vector2, radius: float) -> bool:
	if not FLOOR.grow(-radius).has_point(point):
		return true
	for wall: Rect2 in walls:
		if wall.grow(radius).has_point(point):
			return true
	return false


func aim_flashlight(location: Vector2, direction: Vector2) -> void:
	lighting.set_shader_parameter("flashlight_position", location - ORIGIN)
	lighting.set_shader_parameter("flashlight_direction", direction)


func _draw() -> void:
	draw_rect(FLOOR.grow(7), Color("#111718"))
	draw_rect(FLOOR.grow(4), Color("#4b4e49"), false, 2.0)
	draw_texture_rect_region(SURFACES, FLOOR, ASPHALT)

	# Worn markings follow the central lane and the approach to the service gate.
	for x in range(58, 898, 33):
		var color := Color(0.82, 0.68, 0.37, 0.18 + (x % 7) * 0.035)
		draw_rect(Rect2(x, 247, 18, 2), color)
	draw_line(Vector2(895, 79), Vector2(895, 418), Color(0.76, 0.64, 0.37, 0.3), 2.0)
	draw_rect(FLOOR.grow(-6), Color(0.68, 0.67, 0.55, 0.35), false, 1.0)
	for x in range(42, 920, 42):
		draw_rect(Rect2(x, 63, 4, 8), Color("#6a6b60"))
		draw_rect(Rect2(x, 425, 4, 8), Color("#6a6b60"))

	for index in range(walls.size()):
		var box := walls[index].grow(-2)
		draw_rect(Rect2(box.position + Vector2(5, 8), box.size).grow(2), Color(0.04, 0.046, 0.04, 0.55))
		draw_rect(Rect2(box.position + Vector2(3, 5), box.size), Color("#252723"))
		var roof: Rect2 = CONTAINER_ROOFS[index % CONTAINER_ROOFS.size()]
		if box.size.y > box.size.x:
			var rotated_size := Vector2(box.size.y, box.size.x)
			draw_set_transform(box.get_center(), PI * 0.5)
			draw_texture_rect_region(SURFACES, Rect2(-rotated_size * 0.5, rotated_size), roof)
			draw_set_transform(Vector2.ZERO)
		else:
			draw_texture_rect_region(SURFACES, box, roof)
