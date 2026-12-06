extends "res://scripts/draw/newcharacters.gd"
# HIỂN THỊ KHUÔN VIÊN: sắp xếp chiều sâu, hiệu ứng trời và minimap.

const BG_MARGIN := 400.0
const BG_TRIGGER := 120.0

var _minimap_tex: ImageTexture

func _draw() -> void:
	var cc := cam.get_screen_center_position()
	view = Rect2(cc - Vector2(262, 152), Vector2(524, 304))
	_sync_static_bg()

	# Hoi truong B van duoc ve boi Main vi draw_hall_b_exterior() dung game.rc().
	for b in BUILDINGS:
		if str(b[0]) == "B":
			draw_building(b)
			break
	draw_fountain_dynamic()
	draw_sorted_items()
	for f in features:
		f.draw_front_layer()
	draw_sky_effects()
	draw_minimap()

func _sync_static_bg() -> void:
	if _static_bg == null:
		return
	var world_rect := Rect2(Vector2.ZERO, WORLD)
	var want := view.grow(BG_TRIGGER).intersection(world_rect)
	if _bg_rect.has_area() and _bg_rect.encloses(want):
		return
	_bg_rect = view.grow(BG_MARGIN).intersection(world_rect)
	_static_bg.view = _bg_rect
	_static_bg.queue_redraw()

func invalidate_static_bg() -> void:
	_bg_rect = Rect2()
	if _static_bg != null:
		_static_bg.queue_redraw()

func draw_fountain_dynamic() -> void:
	if view.intersects(Rect2(FOUNTAIN_CENTER - Vector2(130, 130), Vector2(260, 260))):
		SE.draw_fountain_plaza(self, FOUNTAIN_CENTER, 110.0, clock, SHOW_VEGETATION)

func draw_sorted_items() -> void:
	var items: Array = []
	# Draw the desk surfaces inside this world canvas, underneath the ordinary
	# y-sorted pass. This prevents both the baked layer and furniture shadow nodes
	# from hiding the desks or the characters sitting at them.
	for table_center in study_tables:
		_draw_study_table(table_center)
	var cull := view.grow(48.0)
	for t in trees:
		if cull.has_point(Vector2(float(t[0]), float(t[1]))):
			items.append([float(t[1]), 0, t])
	for n in npcs:
		if cull.has_point(n.pos):
			items.append([n.pos.y, 1, n])
	for l in lamps:
		if cull.has_point(l):
			items.append([l.y, 3, l])
	for bn in benches:
		if cull.has_point(get_bench_position(bn)):
			items.append([get_bench_position(bn).y, 4, bn])
	# Cổng trường: vẽ cột và xà ngang cổng HCMUS theo chiều sâu y để nhân vật đi xuyên bên dưới
	if view.intersects(Rect2(GATE_X - 100.0, GATE_Y - 70.0, GATE_W + 200.0, 100.0)):
		items.append([GATE_Y + 14.0, 6, null])
	# Mái vòm hành lang xanh lá: vẽ mái vòm che trên đầu nhân vật khi đi vào trong
	if SHOW_VEGETATION:
		for sec in WALKWAY_SECTIONS:
			items.append([sec.y + WW.WALKWAY_H + 1.0, 7, sec])
	for f in features:
		if f.has_method("draw_booth") and f.has_method("get_sort_y"):
			items.append([float(f.get_sort_y()), 8, f])
	items.append([player.y, 2, null])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		if it[1] == 0:
			draw_tree(it[2])
		elif it[1] == 3:
			if view.has_point(it[2]):
				draw_lamp(it[2])
		elif it[1] == 4:
			if view.has_point(get_bench_position(it[2])):
				draw_bench(it[2])
		elif it[1] == 6:
			if view.intersects(Rect2(GATE_X - 100.0, GATE_Y - 70.0, GATE_W + 200.0, 100.0)):
				draw_gate_arch()
		elif it[1] == 7:
			var sec: Dictionary = it[2]
			WW.draw_walkway_roof(self, sec.start_x, sec.end_x, sec.y, view, player)
		elif it[1] == 8:
			it[2].draw_booth()
		elif it[1] == 1:
			var n: Dictionary = it[2]
			if not view.has_point(n.pos):
				continue
			draw_person(n.pos, n.shirt, n.hair, n.face, n.anim, n.uni, n.long, n.pack, n.get("study", false))
			if n.get("study", false):
				_draw_study_book(n)
			if n.get("quiz", false):
				draw_quiz_marker(n)
			if n.say_t > 0.0:
				draw_speech(n)
		else:
			draw_person(player, Color.WHITE, Color("1b1b1b"), facing, anim, true, false, true)
			ctext("Bạn", player.x - 15, player.y - 28, 30, 8, Color("ffd23f"))

func _draw_study_book(n: Dictionary) -> void:
	# Place the open book on the near half of the tabletop for either seating side.
	var page_y: float = n.pos.y + 16.0 if int(n.face) == 0 else n.pos.y - 27.0
	var page := Rect2(n.pos.x + 10.0, page_y, 15.0, 10.0)
	rc(page.position.x - 1.0, page.position.y + 1.0, page.size.x + 2.0, page.size.y + 1.0, Color("49301f"))
	rc(page.position.x, page.position.y, page.size.x, page.size.y, Color("fff2cf"))
	rc(page.position.x + 7.0, page.position.y, 1.0, page.size.y, Color("bb9c70"))
	rc(page.position.x + 2.0, page.position.y + 3.0, 4.0, 1.0, Color("7f8b9a"))
	rc(page.position.x + 9.0, page.position.y + 3.0, 4.0, 1.0, Color("7f8b9a"))

func _draw_study_table(center: Vector2) -> void:
	var left := center.x - 56.0
	var top := center.y - 24.0
	# Compact wooden apron and two supports, with a clear top face and board grain.
	rc(left + 8.0, top + 7.0, 10.0, 34.0, Color("54351f"))
	rc(left + 94.0, top + 7.0, 10.0, 34.0, Color("54351f"))
	rc(left + 3.0, top + 4.0, 106.0, 38.0, Color("54351f"))
	rc(left, top + 1.0, 112.0, 39.0, Color("80512e"))
	rc(left + 2.0, top + 2.0, 108.0, 34.0, Color("a8733f"))
	rc(left + 5.0, top + 5.0, 102.0, 2.0, Color("c28a52"))
	rc(left + 6.0, top + 13.0, 100.0, 1.0, Color("8a5b35"))
	rc(left + 6.0, top + 23.0, 100.0, 1.0, Color("8a5b35"))
	rc(left + 6.0, top + 31.0, 100.0, 2.0, Color("c28a52"))
	rc(left + 2.0, top + 2.0, 1.0, 34.0, Color("d09a5d"))

func draw_sky_effects() -> void:
	for c in clouds:
		if not view.grow(c.r).has_point(Vector2(c.x, c.y)):
			continue
		draw_set_transform(Vector2(c.x, c.y), 0.0, Vector2(1.0, 0.5))
		draw_circle(Vector2.ZERO, c.r, Color(0, 0, 0, 0.06))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_minimap_rect(origin: Vector2, rect: Rect2, scale: float, color: Color) -> void:
	rc(
		origin.x + rect.position.x * scale,
		origin.y + rect.position.y * scale,
		rect.size.x * scale,
		rect.size.y * scale,
		color
	)

func _ensure_minimap_tex() -> void:
	if _minimap_tex != null:
		return
	var img := Image.create(96, 60, false, Image.FORMAT_RGBA8)
	img.fill(Color("4f8a45"))
	var sc := 96.0 / WORLD.x
	var road_color := Color("6a7078")
	var sidewalk_color := Color("dccaa0")
	var paint_rect := func(rect: Rect2, col: Color) -> void:
		var rx := clampi(int(round(rect.position.x * sc)), 0, 96)
		var ry := clampi(int(round(rect.position.y * sc)), 0, 60)
		var rw := maxi(1, int(round(rect.size.x * sc)))
		var rh := maxi(1, int(round(rect.size.y * sc)))
		img.fill_rect(Rect2i(rx, ry, mini(rw, 96 - rx), mini(rh, 60 - ry)), col)
	for road in [
		Rect2(0, 879, WORLD.x, 211),
		Rect2(1268, 0, 109, 879),
		Rect2(1822, 254, 97, 581),
		Rect2(2161, 254, 80, 581),
		Rect2(669, 191, WORLD.x - 669, 63),
		GATE_APPROACH_ROAD,
	]:
		paint_rect.call(road, road_color)
	for sidewalk in [
		Rect2(0, 835, WORLD.x, 44),
		Rect2(0, 1090, 1098, 80),
		Rect2(1507, 1090, WORLD.x - 1507, 39),
		Rect2(1249, 0, 19, 879),
		Rect2(1804, 254, 18, 581),
		Rect2(1919, 254, 18, 581),
		Rect2(2143, 254, 18, 581),
		Rect2(2241, 254, 18, 581),
		Rect2(669, 176, WORLD.x - 669, 15),
		Rect2(196, 370, 46, 26),
		Rect2(477, 370, 47, 26),
		Rect2(669, 520, 153, 26),
		Rect2(733, 520, 26, 315),
		Rect2(962, 520, 142, 26),
		Rect2(1020, 520, 26, 315),
		Rect2(2028, 797, 26, 38),
		Rect2(2350, 811, 26, 24),
		Rect2(2010, 1129, 26, 72),
		STRIP_T1_LEFT,
		STRIP_T1,
		Rect2(0, GATE_Y, GATE_X - 14, 14),
		Rect2(GATE_X + GATE_W + 14, GATE_Y, WORLD.x - GATE_X - GATE_W - 14, 14),
	]:
		paint_rect.call(sidewalk, sidewalk_color)
	paint_rect.call(PARKING1_RECT, Color("8d939c"))
	paint_rect.call(PARKING2_RECT, Color("8d939c"))
	for b in BUILDINGS:
		paint_rect.call(Rect2(b[1], b[2], b[3], b[4]), Color("e0b84a"))
	paint_rect.call(DIEUHANH, Color("e8e2d0"))
	_minimap_tex = ImageTexture.create_from_image(img)

func draw_minimap() -> void:
	_ensure_minimap_tex()
	var o := cam.get_screen_center_position() - Vector2(240, 135) + Vector2(376, 40)
	var sc := 96.0 / WORLD.x
	rc(o.x - 2, o.y - 2, 100, 64, Color(0, 0, 0, 0.6))
	draw_texture_rect(_minimap_tex, Rect2(o.x, o.y, 96, 60), false)
	draw_circle(o + FOUNT * sc, 2.5, Color("6fb7e0"))
	if int(clock * 3.0) % 2 == 0:
		rc(o.x + player.x * sc - 1.5, o.y + player.y * sc - 1.5, 3, 3, Color.WHITE)
	rc(o.x + player.x * sc - 0.5, o.y + player.y * sc - 0.5, 1, 1, Color("e5322d"))
