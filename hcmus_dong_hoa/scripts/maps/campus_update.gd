extends "res://scripts/core/game_state.gd"
# CẬP NHẬT THẾ GIỚI KHUÔN VIÊN MỖI KHUNG HÌNH: người chơi, NPC, xe máy, vùng và ánh sáng.

func update_player(delta: float) -> void:
	var v := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		v.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		v.y += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		v.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		v.x += 1.0
	if v != Vector2.ZERO:
		v = v.normalized() * SPEED
		if absf(v.x) > absf(v.y):
			facing = 2 if v.x < 0.0 else 3
		else:
			facing = 1 if v.y < 0.0 else 0
		anim += delta
	player = move_player(player, v * delta)

func move_player(p: Vector2, v: Vector2) -> Vector2:
	var a := p + Vector2(v.x, 0.0)
	if blocked(a) or _blocked_by_npcs(p, a):
		a = p
	var b := a + Vector2(0.0, v.y)
	if blocked(b) or _blocked_by_npcs(a, b):
		b = a
	return b

func _blocked_by_npcs(cur_pos: Vector2, next_pos: Vector2) -> bool:
	var cur_hit := Rect2(cur_pos.x - 4.0, cur_pos.y - 4.0, 8.0, 4.0)
	var next_hit := Rect2(next_pos.x - 4.0, next_pos.y - 4.0, 8.0, 4.0)
	for n in npcs:
		if n is Dictionary and not bool(n.get("hidden", false)):
			var npos: Variant = n.get("pos")
			if npos is Vector2 and _npc_blocks_step(cur_pos, next_pos, cur_hit, next_hit, npos):
				return true
	var features_list: Variant = get("features")
	if features_list is Array:
		for f in features_list:
			if f == null or not is_instance_valid(f):
				continue
			var role_npcs: Variant = f.get("_npcs")
			if role_npcs is Array:
				for rn in role_npcs:
					if rn is Dictionary and rn.has("role") and not bool(rn.get("hidden", false)):
						var rpos: Variant = rn.get("pos")
						if rpos is Vector2 and _npc_blocks_step(cur_pos, next_pos, cur_hit, next_hit, rpos):
							return true
	return false

func _npc_blocks_step(cur_pos: Vector2, next_pos: Vector2, cur_hit: Rect2, next_hit: Rect2, npc_pos: Vector2) -> bool:
	var npc_hit := Rect2(npc_pos.x - 4.0, npc_pos.y - 4.0, 8.0, 4.0)
	if not next_hit.intersects(npc_hit):
		return false
	if cur_hit.intersects(npc_hit) and next_pos.distance_squared_to(npc_pos) > cur_pos.distance_squared_to(npc_pos):
		return false
	return true

func update_npcs(delta: float) -> void:
	for n in npcs:
		if n.get("study", false):
			continue
		if n.get("quiz", false):
			continue
		n.timer -= delta
		if n.timer <= 0.0:
			n.timer = randf_range(1.0, 3.0)
			n.dir = [Vector2.ZERO, Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT][randi() % 5]
			if randf() < 0.18:
				var npc_lines: Array = DialogueData.get_string_array("campus_npc_lines", "", LINES)
				n.say = str(npc_lines[randi() % npc_lines.size()])
				n.say_t = 2.2
		var np: Vector2 = move_entity(n.pos, n.dir * 22.0 * delta)
		if np == n.pos and n.dir != Vector2.ZERO:
			n.timer = 0.0
		elif n.dir != Vector2.ZERO:
			n.anim += delta
			if absf(n.dir.x) > 0.0:
				n.face = 2 if n.dir.x < 0.0 else 3
			else:
				n.face = 1 if n.dir.y < 0.0 else 0
		n.pos = np
		n.say_t -= delta

func blocked(p: Vector2) -> bool:
	if p.x < 8.0 or p.x > WORLD.x - 8.0 or p.y < 22.0 or p.y > WORLD.y - 6.0:
		return true
	var hit := Rect2(p.x - 4.0, p.y - 4.0, 8.0, 4.0)
	for s in solids:
		if hit.intersects(s):
			return true
	return false

func move_entity(p: Vector2, v: Vector2) -> Vector2:
	var a := p + Vector2(v.x, 0.0)
	if blocked(a):
		a = p
	var b := a + Vector2(0.0, v.y)
	if blocked(b):
		b = a
	return b

func place() -> String:
	if DIEUHANH.grow(20.0).has_point(player):
		return "Nhà Điều hành - Phòng Đào tạo, Công tác Sinh viên, Văn phòng Đoàn - Hội, Khảo thí, Kế hoạch - Tài chính, Văn phòng khoa (P.8.2)."
	for b in BUILDINGS:
		if Rect2(b[1], b[2], b[3], b[4]).grow(18.0).has_point(player):
			return b[7]
	for k in KIOSKS:
		if Rect2(k[1], k[2], 26, 20).grow(14.0).has_point(player):
			return k[4]
	for z in ZONES:
		if z[1].has_point(player):
			return z[0]
	return "Khuôn viên cơ sở Đông Hòa"

func update_ambient(delta: float) -> void:
	for c in clouds:
		c.x += c.sp * delta
		if c.x > WORLD.x + 150.0:
			c.x = -150.0

func update_daylight() -> void:
	var h := game_min / 60.0
	if h < 8.5:
		tint.color = Color(0.7, 0.8, 1.0, (8.5 - h) / 1.5 * 0.18)
	else:
		tint.color = Color(1, 1, 1, 0)

func update_hud() -> void:
	hud.text = place()   # giờ đã hiện ở student_hud.gd
