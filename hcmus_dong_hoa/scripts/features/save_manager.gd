extends "res://scripts/features/feature.gd"
# LƯU & TẢI TIẾN TRÌNH GAME (user://save.json).
# Tự động lưu mỗi 5 giây, khi sang ngày mới, khi đổi điểm/tiền, khi về menu chính hoặc khi thoát game.

const SAVE_PATH := "user://save.json"
const AUTO_SAVE_INTERVAL := 5.0

var _save_timer := 0.0
var _last_saved_day := -1

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if game == null:
		return
	if game.stats != null:
		if game.stats.has_signal("drl_changed") and not game.stats.drl_changed.is_connected(_on_stats_changed):
			game.stats.drl_changed.connect(_on_stats_changed)
		if game.stats.has_signal("money_changed") and not game.stats.money_changed.is_connected(_on_stats_changed):
			game.stats.money_changed.connect(_on_stats_changed)

	var start_mode := str(Engine.get_meta("daily_us_start_mode", ""))
	if start_mode != "new" and FileAccess.file_exists(SAVE_PATH):
		load_game()
	else:
		save_game()
	_last_saved_day = int(game.day)

func _process(delta: float) -> void:
	if game == null:
		return
	var cur_day := int(game.day)
	if cur_day != _last_saved_day:
		_last_saved_day = cur_day
		save_game()
	_save_timer += delta
	if _save_timer >= AUTO_SAVE_INTERVAL:
		_save_timer = 0.0
		save_game()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_EXIT_TREE:
		save_game()

func _on_stats_changed(_amount: int, _reason: String) -> void:
	save_game()

func save_game() -> void:
	if game == null:
		return
	var data: Dictionary = {
		"version": 1,
		"day": int(game.day),
		"game_min": float(game.game_min),
		"player": {
			"x": float(game.player.x),
			"y": float(game.player.y),
			"facing": int(game.facing),
		},
	}

	if game.stats != null:
		data["stats"] = {
			"gpa": float(game.stats.gpa),
			"drl": int(game.stats.drl),
			"midterm_tuition_resolved": bool(game.stats.get("midterm_tuition_resolved")),
			"midterm_tuition_paid": bool(game.stats.get("midterm_tuition_paid")),
			"final_tuition_resolved": bool(game.stats.get("final_tuition_resolved")),
			"final_tuition_paid": bool(game.stats.get("final_tuition_paid")),
			"expelled": bool(game.stats.get("expelled")),
		}

	var story := _find_feature_with_script("/scripts/features/daily_story.gd")
	if story != null:
		var shown_arr: Array = []
		var shown_dict: Variant = story.get("_shown_days")
		if shown_dict is Dictionary:
			for k in shown_dict.keys():
				shown_arr.append(int(k))
		var unlocked: Variant = story.get("_unlocked_objectives")
		var queue: Variant = story.get("_objective_queue")
		data["story"] = {
			"shown_days": shown_arr,
			"unlocked_objectives": unlocked.duplicate(true) if unlocked is Dictionary else {},
			"objective_queue": queue.duplicate(true) if queue is Array else [],
			"week_one_quest_version": int(story.call("get_week_one_quest_version")) if story.has_method("get_week_one_quest_version") else 0,
		}

	var attendance := _find_feature_with_script("/scripts/features/class_attendance.gd")
	if attendance != null:
		var sessions: Variant = attendance.get("_started_sessions")
		var homework: Variant = attendance.get("_homework_assignments")
		data["attendance"] = {
			"started_sessions": sessions.duplicate(true) if sessions is Dictionary else {},
			"homework_assignments": homework.duplicate(true) if homework is Array else [],
		}

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("save_manager: không ghi được %s" % SAVE_PATH)
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()

func load_game() -> void:
	if game == null or not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not (parsed is Dictionary):
		return
	var data: Dictionary = parsed

	if data.has("day"):
		game.day = maxi(int(data["day"]), 0)
	if data.has("game_min"):
		game.game_min = clampf(float(data["game_min"]), 0.0, 24.0 * 60.0)
	if data.get("player") is Dictionary:
		var p: Dictionary = data["player"]
		var pos := Vector2(float(p.get("x", game.player.x)), float(p.get("y", game.player.y)))
		if game.has_method("blocked") and game.blocked(pos):
			pos = Vector2(1322, 1380)
		game.player = pos
		game.facing = int(p.get("facing", game.facing))
		if game.cam != null:
			game.cam.position = game.player

	if game.stats != null and data.get("stats") is Dictionary:
		var st: Dictionary = data["stats"]
		if st.has("gpa"):
			game.stats.gpa = clampf(float(st["gpa"]), 0.0, 4.0)
		if st.has("drl"):
			game.stats.drl = clampi(int(st["drl"]), 0, 100)
		game.stats.set("midterm_tuition_resolved", bool(st.get("midterm_tuition_resolved", false)))
		game.stats.set("midterm_tuition_paid", bool(st.get("midterm_tuition_paid", false)))
		game.stats.set("final_tuition_resolved", bool(st.get("final_tuition_resolved", false)))
		game.stats.set("final_tuition_paid", bool(st.get("final_tuition_paid", false)))
		game.stats.set("expelled", bool(st.get("expelled", false)))

	var story := _find_feature_with_script("/scripts/features/daily_story.gd")
	if story != null and data.get("story") is Dictionary:
		var sdata: Dictionary = data["story"]
		var quest_version := int(sdata.get("week_one_quest_version", 0))
		if story.has_method("migrate_week_one_objectives"):
			story.call("migrate_week_one_objectives", quest_version)
		var shown_dict: Dictionary = {}
		var shown_arr: Variant = sdata.get("shown_days", [])
		if shown_arr is Array:
			for d in shown_arr:
				shown_dict[int(d)] = true
		story.set("_shown_days", shown_dict)
		if not story.has_method("get_week_one_quest_version") or quest_version >= int(story.call("get_week_one_quest_version")):
			if sdata.get("unlocked_objectives") is Dictionary:
				story.set("_unlocked_objectives", (sdata["unlocked_objectives"] as Dictionary).duplicate(true))
			var q_arr: Variant = sdata.get("objective_queue", [])
			if q_arr is Array:
				var target_q: Variant = story.get("_objective_queue")
				if target_q is Array:
					target_q.clear()
					for item in q_arr:
						if item is Dictionary:
							target_q.append((item as Dictionary).duplicate(true))
		if story.has_method("restore_objective_progress"):
			story.call("restore_objective_progress")

	var summary := _find_feature_with_script("/scripts/features/daily_summary.gd")
	if summary != null:
		summary.set("tracked_day", int(game.day))
		if summary.has_method("_snapshot_start_of_day"):
			summary.call("_snapshot_start_of_day")

	var attendance := _find_feature_with_script("/scripts/features/class_attendance.gd")
	if attendance != null and data.get("attendance") is Dictionary:
		var adata: Dictionary = data["attendance"]
		if adata.get("started_sessions") is Dictionary:
			attendance.set("_started_sessions", (adata["started_sessions"] as Dictionary).duplicate(true))
		var hw_arr: Variant = adata.get("homework_assignments", [])
		if hw_arr is Array:
			var target_hw: Variant = attendance.get("_homework_assignments")
			if target_hw is Array:
				target_hw.clear()
				for item in hw_arr:
					if item is Dictionary:
						target_hw.append((item as Dictionary).duplicate(true))

func _find_feature_with_script(path_suffix: String) -> Node:
	if game == null:
		return null
	for feature in game.features:
		if feature == null or not is_instance_valid(feature):
			continue
		var script: Variant = feature.get_script()
		if script is Script and str(script.resource_path).ends_with(path_suffix):
			return feature
	return null
