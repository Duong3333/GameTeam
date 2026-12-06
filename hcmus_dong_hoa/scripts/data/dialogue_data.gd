extends RefCounted
class_name DialogueData
# Đọc toàn bộ thoại và cốt truyện từ res://data/dialogues.json.
# Nếu file chưa tồn tại hoặc lỗi cú pháp JSON, tự động dùng dữ liệu mặc định trong script.

const DIALOGUES_PATH := "res://data/dialogues.json"
static var _cache: Dictionary = {}
static var _loaded := false

static func load_all() -> Dictionary:
	if _loaded:
		return _cache
	_loaded = true
	if not FileAccess.file_exists(DIALOGUES_PATH):
		return _cache
	var file := FileAccess.open(DIALOGUES_PATH, FileAccess.READ)
	if file == null:
		return _cache
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		_cache = parsed
	else:
		push_warning("DialogueData: không đọc được %s, đang dùng thoại mặc định." % DIALOGUES_PATH)
	return _cache

static func get_string_array(section: String, key: String, fallback: Array) -> Array:
	var data := load_all()
	var value: Variant = null
	if key.is_empty():
		value = data.get(section)
	elif data.get(section) is Dictionary:
		value = (data[section] as Dictionary).get(key)
	if value is Array and not (value as Array).is_empty():
		var out: Array = []
		for item in value:
			out.append(str(item))
		return out
	return fallback.duplicate()

static func get_text(section: String, key: String, fallback: String) -> String:
	var data := load_all()
	if data.get(section) is Dictionary:
		var s: Dictionary = data[section]
		if s.has(key) and not str(s[key]).is_empty():
			return str(s[key])
	return fallback

static func get_role_npc_info(id: String, fallback_name: String, fallback_lines: Array) -> Dictionary:
	var data := load_all()
	var roles: Variant = data.get("role_npcs")
	if roles is Dictionary and (roles as Dictionary).get(id) is Dictionary:
		var entry: Dictionary = (roles as Dictionary)[id]
		var npc_name := str(entry.get("name", fallback_name))
		var lines_val: Variant = entry.get("lines")
		var lines := fallback_lines.duplicate()
		if lines_val is Array and not (lines_val as Array).is_empty():
			lines = []
			for l in lines_val:
				lines.append(str(l))
		return {"name": npc_name, "lines": lines}
	return {"name": fallback_name, "lines": fallback_lines.duplicate()}

static func get_day_stories(fallback: Dictionary) -> Dictionary:
	var out: Dictionary = fallback.duplicate(true)
	var data := load_all()
	var raw: Variant = data.get("day_stories")
	if not (raw is Dictionary):
		return out
	for k in (raw as Dictionary).keys():
		var day_num := int(k)
		var lines_val: Variant = (raw as Dictionary)[k]
		if lines_val is Array and not (lines_val as Array).is_empty():
			var lines: Array = []
			for l in lines_val:
				lines.append(str(l))
			out[day_num] = lines
	return out
