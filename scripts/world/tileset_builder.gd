extends RefCounted
## Dựng TileSet bằng code từ terrain.png và shore.png (tương thích TileMapLayer của Godot 4.2 - 4.7+).
## Tile nước và đá có va chạm (chặn người chơi).

const Defs := preload("res://scripts/data/sprite_defs.gd")
const T := 32
const SRC_TERRAIN := 0
const SRC_SHORE := 1

# Tọa độ ô trong terrain.png (8 cột x 2 hàng)
const GRASS := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)]
const GRASS_FLOWER := Vector2i(4, 0)
const GRASS_TUFT := Vector2i(5, 0)
const DIRT := [Vector2i(6, 0), Vector2i(7, 0)]
const PATH := [Vector2i(0, 1), Vector2i(1, 1)]
const PLAZA := [Vector2i(2, 1), Vector2i(3, 1)]
const ROCK := [Vector2i(4, 1), Vector2i(5, 1)]
const WATER := Vector2i(6, 1)
const WATER2 := Vector2i(7, 1)


static func build() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	ts.add_physics_layer()

	var terrain_tex: Texture2D = load(Defs.TERRAIN_SHEET)
	if terrain_tex != null:
		var terrain := _make_source(terrain_tex, Vector2i(8, 2))
		ts.add_source(terrain, SRC_TERRAIN)
		for c in ROCK + [WATER, WATER2]:
			_add_solid(terrain, c)

	var shore_tex: Texture2D = load(Defs.SHORE_SHEET)
	if shore_tex != null:
		var shore := _make_source(shore_tex, Vector2i(4, 4))
		ts.add_source(shore, SRC_SHORE)
	return ts


static func _make_source(tex: Texture2D, grid: Vector2i) -> TileSetAtlasSource:
	var src := TileSetAtlasSource.new()
	src.texture = tex
	src.texture_region_size = Vector2i(T, T)
	var tex_size := tex.get_size()
	var max_x := mini(grid.x, int(tex_size.x) / T)
	var max_y := mini(grid.y, int(tex_size.y) / T)
	for x in max_x:
		for y in max_y:
			var coords := Vector2i(x, y)
			if not src.has_tile(coords):
				src.create_tile(coords)
	return src


static func _add_solid(src: TileSetAtlasSource, coords: Vector2i) -> void:
	if not src.has_tile(coords):
		return
	var td := src.get_tile_data(coords, 0)
	if td == null:
		return
	td.add_collision_polygon(0)
	var h := T / 2.0
	td.set_collision_polygon_points(0, 0, PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)]))
