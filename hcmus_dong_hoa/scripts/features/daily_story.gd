extends "res://scripts/features/feature.gd"
# Hiển thị đoạn cốt truyện ngắn ở những ngày có mốc sự kiện (trước daily_summary).
# Chỉ hiện 1 lần/ngày. Nhấn Enter / Space / Esc để bỏ qua.

const Schedule := preload("res://scripts/features/schedule_data.gd")
const WEEK_ONE_QUEST_VERSION := 3

# ---------- NỘI DUNG CỐT TRUYỆN THEO NGÀY ----------
# Key = game.day (0 = ngày đầu tiên, tính từ Thứ 2 tuần 1)
# Value = [dòng 1, dòng 2, ...] (tối đa ~3 dòng cho gọn)
const DAY_STORIES: Dictionary = {
	0: [
		"☀  Sáng thứ Hai, tiếng chuông báo tiết đầu vang lên từ phía Nhà Thể Dục.",
		"Bạn siết quai ba lô, hít một hơi rồi bước vào khuôn viên — học kỳ đầu tiên chính thức bắt đầu.",
		"Ở sân trường, vài gương mặt mới cũng đang loay hoay tìm đường như bạn."
	],
	1: [
		"🧮  Thứ Ba, bạn có ca thực hành Vi tích phân ở B4.2 rồi học lý thuyết buổi chiều.",
		"Thầy LKH nhắc cả lớp ghi lại câu nào chưa hiểu để hỏi sau giờ học.",
		"Bác bảo vệ bảo rằng hồ trường có vài con cá rất khó câu."
	],
	2: [
		"💻  Thứ Tư, Cơ sở lập trình chiếm gần hết buổi sáng.",
		"Buổi chiều, bạn có ca thực hành Nhập môn Công nghệ Thông tin ở Tòa D.",
		"Thầy LĐK nhắc kiểm tra lại bài trước khi nộp — hôm nay lịch học khá dày."
	],
	3: [
		"🖥  Thứ Năm, tiết Nhập môn Công nghệ Thông tin ở Tòa E bắt đầu lúc 12:40.",
		"Thầy DNHD nhắc cả lớp đừng chỉ làm game bằng vibe code mà không hiểu chương trình.",
		"Nhớ vào đúng phòng và ngồi vào bàn trước khi hết tiết nhé."
	],
	4: [
		"🎵  Thứ Sáu, bạn có ca thực hành Toán rời rạc buổi sáng.",
		"Sau giờ học, hội trường B mở cửa cho sinh viên ngồi nghỉ và nghe thử chương trình cuối tuần.",
		"Thử ngồi yên một chút — có khi gặp được người cần giúp."
	],
	5: [
		"🎣  Thứ Bảy. Không có tiết học, khu hồ yên ắng hơn thường lệ.",
		"Bác bảo vệ đố bạn câu được cá koi vàng — nghe nói cả tháng mới có người gặp một lần.",
		"Cẩn thận kẻo vớt lên đôi dép tổ ong của ai đó."
	],
	6: [
		"🌿  Chủ nhật. Bạn ghé cổng trường trước khi bắt đầu tuần mới.",
		"Bác bảo vệ kể chuyện ngày xưa từng cứu một con cá mắc cạn ở mép hồ.",
		"Tặng bác một con cá bạn câu được — coi như lời cảm ơn vì đã chỉ chỗ câu."
	],
	7: [
		"📝  Tuần 2 bắt đầu. Thời khóa biểu đã vào nếp hơn tuần trước.",
		"Thầy LTC nhắc lịch nộp bài tập tuần này vào cuối tiết Vi tích phân.",
		"Bạn ghi vội vào sổ: \"Nộp bài trước Thứ 6.\""
	],
	10: [
		"💡  Thầy LĐK hướng dẫn vòng lặp trong buổi thực hành CSLT — \"Cứ lặp đến khi đúng.\"",
		"Cả lớp cười. Bạn ghi câu đó vào lề vở."
	],
	11: [
		"🌧  Mưa nhỏ. Mái hiên Tòa C đông người trú mưa hơn thường lệ.",
		"Ai đó để quên ô màu xanh ở gốc cột — đến tối vẫn chưa thấy ai lấy.",
		"Thời tiết mưa khiến buổi học cuối ngày trở nên buồn ngủ hơn."
	],
	13: [
		"🤔  Chủ nhật tuần 2. Bài tập CSLT đã nộp từ thứ Sáu.",
		"Bạn tranh thủ nghỉ ngơi, nhưng trong đầu vẫn nghĩ về mấy câu cuối cùng của bài.",
		"Ít nhất deadline đầu tiên đã qua. Thở phào."
	],
	14: [
		"🌞  Thứ Hai tuần 3. Bạn bắt đầu quen với nhịp sống đại học.",
		"Dậy sớm hơn, ngủ muộn hơn — nghe có vẻ mâu thuẫn nhưng đó là thực tế.",
		"Hai tuần trôi qua. Còn 15 tuần nữa của học kỳ."
	],
	21: [
		"📊  Tuần 4. GPA chưa cập nhật nhưng bạn tự cảm thấy mình đang... cố gắng.",
		"Trong sổ tay, bài thực hành Vi tích phân vẫn còn hạn nộp vào cuối tuần.",
		"Bạn mở máy tính lúc 10 giờ đêm. Màn hình quen thuộc hiện ra."
	],
	27: [
		"🏋  Tuần 4 đang trôi qua nhanh chóng. Lịch học dày đặc không còn xa lạ nữa.",
		"Điểm danh, ngồi đúng chỗ, ghi chép — thói quen hình thành từ lúc nào.",
		"Bác bảo vệ hôm nay chào bạn bằng tên — chắc đã quen mặt rồi."
	],
	34: [
		"⚠  Thầy LĐK thông báo: \"Tuần 8 thi giữa kỳ CSLT. Các em chuẩn bị kỹ nhé.\"",
		"Cả lớp im lặng vài giây rồi nhao nhao hỏi \"Thi những gì thầy ơi?\"",
		"Bạn mở lại tất cả bài ghi từ đầu kỳ. Nhiều hơn tưởng tượng."
	],
	42: [
		"🧠  Tuần 7. Phòng thư viện đông kín người ôn thi.",
		"Giữa kỳ còn 1 tuần nữa — không khí bắt đầu căng thẳng.",
		"Bạn tự nhủ: học đều còn hơn nhồi nhét."
	],
	48: [
		"📋  Ngày mai bắt đầu tuần thi giữa kỳ. CSLT sẽ thi vào buổi học thứ Năm.",
		"Bạn kiểm tra lại lịch thi và xếp tài liệu cần ôn lên bàn.",
		"Tuần này sẽ dài đây."
	],
	51: [
		"📝  Ngày mai thi giữa kỳ CSLT trong tiết của thầy LĐK.",
		"Thầy LTC nhắc: tuần sau đến lượt giữa kỳ Vi tích phân.",
		"\"Chưa xong đâu\" — câu nói quen thuộc của mùa thi."
	],
	52: [
		"✏  Thi giữa kỳ CSLT. Thầy LĐK ra đề — 60 phút, không được xem tài liệu.",
		"Bàn tay bạn gõ phím nhanh hơn bình thường. Đồng hồ đếm ngược.",
		"Nộp bài. Bước ra khỏi phòng. Thở."
	],
	58: [
		"📐  Thi Vi tích phân giữa kỳ. Tích phân từng phần — bài số 3 khó nhất.",
		"Thầy LTC đi qua dãy bàn, nhìn vào tờ bài của bạn rồi gật đầu.",
		"Không biết có phải dấu hiệu tốt không."
	],
	62: [
		"📈  Điểm giữa kỳ CSLT vừa được công bố.",
		"Bạn nhìn vào điểm của mình — cảm giác lẫn lộn giữa nhẹ nhõm và muốn làm tốt hơn.",
		"Còn nửa học kỳ. Vẫn còn kịp."
	],
	70: [
		"🍂  Tuần 11. Thời tiết bắt đầu mát hơn một chút.",
		"Sinh viên năm 2, năm 3 đang bàn chuyện đăng ký môn học kỳ sau.",
		"Bạn nhắc nhở: học kỳ này chưa xong, từ từ đã."
	],
	77: [
		"💼  Tuần 12. Câu lạc bộ IT thông báo tuyển thành viên mới.",
		"Một vài người bạn rủ tham gia. Bạn ghi tên vào — biết đâu hay.",
		"Điểm rèn luyện có thể tăng nếu tham gia tích cực."
	],
	84: [
		"🔔  Tuần 13. Thầy NKT nhắc bài tập Toán rời rạc nộp cuối tuần.",
		"Bài chứng minh đồ thị Euler — nghe hay nhưng làm thì đau đầu.",
		"Bạn ngồi lại thư viện đến 4 giờ chiều. Bác bảo vệ nhắc giờ đóng cổng."
	],
	91: [
		"🏆  Tuần 14. Học kỳ dần về đích. Mọi thứ bắt đầu dồn vào cuối kỳ.",
		"Deadline, bài tập lớn, ôn thi — danh sách việc cần làm dài ra mỗi ngày.",
		"Nhưng bạn đã đi được đến đây rồi. Thêm một chút nữa thôi."
	],
	98: [
		"⚡  Tuần 15. Thầy LĐK ra bài tập lập trình cuối kỳ — lớn nhất từ trước đến nay.",
		"\"Làm theo nhóm 2 người, nộp trước tuần thi cuối kỳ.\"",
		"Bạn nhắn tin cho người bạn cùng nhóm: \"Bắt đầu chưa?\""
	],
	105: [
		"📚  Tuần 16 — TUẦN THI CUỐI KỲ. Lịch thi dán khắp bảng thông báo.",
		"Thư viện mở cửa đến 5 giờ chiều — bạn tranh thủ đến ôn bài sau giờ học.",
		"Đây là chặng cuối. Tập trung."
	],
	108: [
		"🧠  Tuần thi cuối kỳ. Lịch CSLT dán kín bảng thông báo.",
		"Bạn dành buổi sáng ở thư viện rà lại thuật toán và những dòng code còn bỏ dở.",
		"Còn vài ngày nữa là đến môn thi cuối cùng. Không được chủ quan."
	],
	114: [
		"📐  Thi cuối kỳ Vi tích phân. Thầy LTC ra đề vừa sức — không dễ, không quá khó.",
		"Bạn làm được phần lớn bài. Còn 10 phút — kiểm tra lại.",
		"Nộp bài. Ra ngoài. Nắng chiều trải dài trên sân trường."
	],
	116: [
		"🎓  Kỳ thi cuối cùng kết thúc. Bạn đứng ở sân trường nhìn lại.",
		"Học kỳ 1 — 17 tuần — đã qua.",
		"Dù kết quả thế nào, bạn đã trải qua tất cả. Chờ bảng điểm thôi."
	],
}

# Mốc nhiệm vụ mở cùng ngày có sự kiện. Mục tiêu chỉ dẫn đường, không phạt nếu bỏ lỡ.
const STORY_OBJECTIVES: Array[Dictionary] = [
	{"id": "w1_d0_class", "day": 0, "title": "Tiết Thể dục đầu tiên", "text": "Vào Nhà Thể dục trong tiết Thể dục 1, Thứ Hai 08:20–11:50.", "kind": "scheduled_module", "module": "nha_the_duc.gd", "course": "Thể dục 1", "place": "NHÀ THỂ DỤC", "deadline_minute": 710.0},
	{"id": "w1_d0_library", "day": 0, "title": "Làm quen thư viện", "text": "Ghé thư viện trong ngày.", "kind": "enter_module", "module": "thu_vien.gd", "deadline_minute": 1020.0},
	{"id": "w1_d1_class", "day": 1, "title": "Thực hành Vi tích phân", "text": "Đến B4.2 và ngồi vào bàn đúng ca Thực hành Vi tích phân, Thứ Ba 09:45–11:50.", "kind": "class_started", "course": "VTP1_PRACTICAL", "session_start": 585, "deadline_minute": 710.0},
	{"id": "w1_d1_canteen", "day": 1, "title": "Nghỉ trưa ở căn tin", "text": "Ghé căn tin sau buổi thực hành.", "kind": "enter_module", "module": "canteen.gd", "deadline_minute": 1020.0},
	{"id": "w1_d2_class", "day": 2, "title": "Nhập môn CNTT ở Tòa D", "text": "Đến Tòa D và ngồi vào bàn đúng tiết Nhập môn CNTT thực hành, Thứ Tư 14:55–17:00.", "kind": "class_started", "course": "INTRO_IT", "session_start": 895, "deadline_minute": 1020.0},
	{"id": "w1_d2_library", "day": 2, "title": "Ghé thư viện", "text": "Đến thư viện sau giờ học.", "kind": "enter_module", "module": "thu_vien.gd", "deadline_minute": 1020.0},
	{"id": "w1_d3_class", "day": 3, "title": "Nhập môn CNTT ở Tòa E", "text": "Đến Tòa E và ngồi vào bàn đúng tiết lý thuyết Nhập môn CNTT, Thứ Năm 12:40–16:10.", "kind": "class_started", "course": "INTRO_IT", "session_start": 760, "deadline_minute": 970.0},
	{"id": "w1_d3_canteen", "day": 3, "title": "Nạp năng lượng ở căn tin", "text": "Ghé căn tin trước khi kết thúc ngày.", "kind": "enter_module", "module": "canteen.gd", "deadline_minute": 1020.0},
	{"id": "w1_d4_hall", "day": 4, "title": "Tham gia buổi tuyên truyền", "text": "Sau ca học sáng, vào Hội trường B và ngồi nghe 30 giây. +1 ĐRL.", "kind": "hall_sit", "after_minute": 710.0, "deadline_minute": 1020.0, "seconds": 30.0, "drl_reward": 1},
	{"id": "w1_d4_mc", "day": 4, "title": "Nghe thông báo ở Hội trường B", "text": "Đến gần MC trên sân khấu, nhấn E để nghe thông báo. +1 ĐRL.", "kind": "hall_mc_talk", "deadline_minute": 1020.0, "drl_reward": 1},
	{"id": "w1_d5_koi", "day": 5, "title": "Thử thách cá koi vàng", "text": "Ngày nghỉ: ra hồ sinh viên và câu được cá koi vàng. +2 ĐRL.", "kind": "rare_fish_caught", "deadline_minute": 1020.0, "drl_reward": 2},
	{"id": "w1_d5_book", "day": 5, "title": "Đổi không khí cuối tuần", "text": "Ghé căn tin gặp gỡ mọi người. +1 ĐRL.", "kind": "enter_module", "module": "canteen.gd", "deadline_minute": 1020.0, "drl_reward": 1},
	{"id": "w1_d6_gift", "day": 6, "title": "Món quà cho bác bảo vệ", "text": "Tặng bác bảo vệ một con cá bạn câu được. Bác sẽ thả nó lại hồ; +2 ĐRL.", "kind": "fish_gift_guard", "deadline_minute": 1020.0, "drl_reward": 2},
	{"id": "w1_d6_hall", "day": 6, "title": "Nghe chuyện ở Hội trường B", "text": "Ghé Hội trường B và nghe MC chia sẻ một câu chuyện. +1 ĐRL.", "kind": "hall_mc_talk", "deadline_minute": 1020.0, "drl_reward": 1},
	{"day": 13, "title": "Bài tập đầu tiên", "text": "Mở sổ tay bằng Tab → B và hoàn thành bài tập CSLT.", "kind": "homework_completed", "course": "CSLT", "drl_reward": 2},
	{"day": 34, "title": "Chuẩn bị giữa kỳ", "text": "Tự học 2 giờ trong game ở thư viện để tăng GPA và nhận ĐRL.", "kind": "library_study", "minutes": 120.0, "drl_reward": 2},
	{"day": 42, "title": "Ôn tập lần cuối", "text": "Tự học thêm 2 giờ trong game ở thư viện trước tuần thi.", "kind": "library_study", "minutes": 120.0, "drl_reward": 2},
	{"day": 52, "title": "Thi giữa kỳ CSLT", "text": "Hoàn thành lượt thi CSLT trong tuần 8.", "kind": "exam_completed", "exam": "CSLT_midterm", "deadline_week": 8, "drl_reward": 2},
	{"day": 58, "title": "Thi giữa kỳ Vi tích phân", "text": "Hoàn thành lượt thi Vi tích phân trong tuần 9.", "kind": "exam_completed", "exam": "VTP1_midterm", "deadline_week": 9, "drl_reward": 2},
	{"day": 84, "title": "Giữ nhịp học tập", "text": "Dành thêm 2 giờ trong game tự học ở thư viện.", "kind": "library_study", "minutes": 120.0, "drl_reward": 2},
	{"day": 105, "title": "Học phí cuối kỳ", "text": "Đọc kỹ thông báo và chọn cách xử lý học phí cuối kỳ.", "kind": "tuition_resolved", "drl_reward": 2},
	{"day": 108, "title": "Ôn CSLT cuối kỳ", "text": "Tự học thêm 2 giờ trong game ở thư viện để củng cố kiến thức.", "kind": "library_study", "minutes": 120.0, "drl_reward": 2},
	{"day": 114, "title": "Thi cuối kỳ Vi tích phân", "text": "Hoàn thành lượt thi cuối kỳ Vi tích phân.", "kind": "exam_completed", "exam": "VTP1_final", "deadline_week": 17, "drl_reward": 2},
]

# Hai hoạt động phụ xoay vòng mỗi ngày để người chơi khám phá các tính năng ngoài lớp học.
const DAILY_SIDE_ACTIVITIES: Array[Dictionary] = [
	{"id": "soccer_kicks", "title": "Tập sút bóng", "text": "Sút bóng đá 5 lần ở Nhà Thể dục.", "kind": "progress_counter", "feature": "/scripts/maps/nha_the_duc.gd", "counter": "soccer_kicks_total", "target": 5, "drl_reward": 1},
	{"id": "rasengan_casts", "title": "Luyện Rasengan", "text": "Thi triển Rasengan 2 lần gần NPC.", "kind": "progress_counter", "feature": "/scripts/features/rasengan.gd", "counter": "cast_total", "target": 2, "drl_reward": 1},
	{"id": "chidori_casts", "title": "Luyện Chidori", "text": "Thi triển Chidori 3 lần gần NPC.", "kind": "progress_counter", "feature": "/scripts/features/chidori.gd", "counter": "cast_total", "target": 3, "drl_reward": 1},
	{"id": "talk_guard", "title": "Thăm hỏi bác bảo vệ", "text": "Nói chuyện với bác bảo vệ.", "kind": "progress_counter", "feature": "/scripts/features/character.gd", "counter": "talked_to_guard_total", "target": 1, "drl_reward": 1},
	{"id": "talk_cleaner", "title": "Gặp cô lao công", "text": "Nói chuyện với cô lao công.", "kind": "progress_counter", "feature": "/scripts/features/character.gd", "counter": "talked_to_cleaner_total", "target": 1, "drl_reward": 1},
	{"id": "piano_listen", "title": "Thư giãn cùng tiếng đàn", "text": "Vào Nhà Điều hành và nghe piano 30 giây.", "kind": "progress_counter", "feature": "/scripts/maps/nha_dieu_hanh.gd", "counter": "piano_listen_total", "target": 30, "drl_reward": 1},
]

# ---------- BIẾN TRẠNG THÁI ----------
var _layer: CanvasLayer
var _bg: ColorRect
var _story_label: RichTextLabel
var _hint_label: Label
var _shown_days: Dictionary = {}   # {day: true} để không hiện 2 lần
var _stories: Dictionary = {}
var _visible: bool = false
var _was_paused: bool = false

# Typewriter
var _full_text: String = ""
var _char_index: int = 0
var _type_timer: float = 0.0
const TYPE_SPEED: float = 0.025   # giây/ký tự

# Tick sound
var _tick_player: AudioStreamPlayer
var _tick_last_ms: int = 0
var _objective_layer: CanvasLayer
var _objective_panel: PanelContainer
var _objective_title: Label
var _objective_text: Label
var _objective_detail: Label
var _objective_toggle_hint: Label
var _objective_queue: Array[Dictionary] = []
var _unlocked_objectives: Dictionary = {}
var _objective_feedback := ""
var _objective_feedback_time := 0.0
var _objective_display_cache := ""
var _objective_hud_expanded := false
var _current_story_day := -1
var _endgame_shown := false
var _endgame_layer: CanvasLayer
var _endgame_title: Label
var _endgame_body: Label
var _endgame_menu_btn: Button

func get_week_one_quest_version() -> int:
	return WEEK_ONE_QUEST_VERSION

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_stories = DialogueData.get_day_stories(DAY_STORIES)
	_layer = CanvasLayer.new()
	_layer.layer = 33   # trên daily_summary (32)
	_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_layer)
	_build_ui()
	_build_objective_ui()
	_build_endgame_ui()
	_setup_tick()
	_layer.visible = false

# ---------- PHÁT HIỆN NGÀY MỚI ----------
func _process(delta: float) -> void:
	if game == null:
		return
	_update_objectives(delta)

	if _visible:
		if _char_index < _full_text.length():
			_type_timer -= delta
			if _type_timer <= 0.0:
				_type_timer = TYPE_SPEED
				_char_index += 1
				_story_label.text = _full_text.left(_char_index)
				if _char_index < _full_text.length():
					_play_tick()
		return

	if get_tree().paused or game.is_busy():
		return

	if _stories.has(game.day) and not _shown_days.has(game.day):
		_show_story(game.day)
	elif game.day >= 117 and not _endgame_shown:
		_show_semester_endgame()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_O:
		_objective_hud_expanded = not _objective_hud_expanded
		_refresh_objective_ui()
		get_viewport().set_input_as_handled()
		return
	if not _visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
			# Nếu đang gõ chữ, nhấn Enter = skip thẳng
			if _char_index < _full_text.length():
				_char_index = _full_text.length()
				_story_label.text = _full_text
			else:
				_close()
			get_viewport().set_input_as_handled()

# ---------- HIỆN / ẨN ----------
func _show_story(day: int) -> void:
	_current_story_day = day
	_shown_days[day] = true
	_was_paused = get_tree().paused
	var lines: Array = _stories[day]
	if day == 116:
		lines = _semester_ending_lines()
	_full_text = "\n".join(lines)
	_char_index = 0
	_type_timer = 0.0
	_story_label.text = ""
	_hint_label.text = "Nhấn ENTER để tiếp tục..."
	_layer.visible = true
	_visible = true
	get_tree().paused = true

func _semester_ending_lines() -> Array:
	var stats: Node = game.stats
	if stats == null:
		return DAY_STORIES[116]
	var gpa_value := float(stats.get("gpa"))
	var drl_value := int(stats.get("drl"))
	var ending: Array
	if gpa_value >= 3.2 and drl_value >= 80:
		ending = [
			"🎓  Học kỳ đầu tiên khép lại. Bạn nhìn bảng điểm rồi bật cười — những ngày đến lớp và những buổi ôn bài đã thực sự có ý nghĩa.",
			"GPA %.2f, điểm rèn luyện %d. Bạn không chỉ vượt qua kỳ thi, mà còn trở thành một phần của ngôi trường này." % [gpa_value, drl_value],
			"Ngoài sân, nhóm bạn hẹn nhau học kỳ sau lại cùng cố gắng. Câu chuyện ở HCMUS vẫn còn tiếp tục."
		]
	elif gpa_value < 2.0 or drl_value < 50:
		ending = [
			"🎓  Kỳ thi cuối cùng đã qua. Bảng điểm chưa như mong đợi, và bạn biết vài lựa chọn trong học kỳ này đã để lại hậu quả.",
			"GPA %.2f, điểm rèn luyện %d. Thất bại không xóa được những gì bạn đã học về cách đứng dậy." % [gpa_value, drl_value],
			"Bạn mở sổ tay, khoanh ngày đầu học kỳ tới. Lần sau, mình sẽ bắt đầu sớm hơn."
		]
	else:
		ending = [
			"🎓  Học kỳ đầu tiên kết thúc. Bạn đã có những ngày làm tốt, cũng có lúc để deadline và bài thi cuốn đi.",
			"GPA %.2f, điểm rèn luyện %d — chưa hoàn hảo, nhưng là kết quả của chính những lựa chọn bạn đã làm." % [gpa_value, drl_value],
			"Trên đường về, bạn nhắn nhóm bạn: \"Học kỳ sau vẫn học chung chứ?\" Một chương khép lại, một chương mới chờ phía trước."
		]
	return ending

func _close() -> void:
	_layer.visible = false
	_visible = false
	get_tree().paused = _was_paused
	if _current_story_day == 116 and not _endgame_shown:
		_show_semester_endgame()

# ---------- TUYẾN NHIỆM VỤ / EVENT ----------
func _update_objectives(delta: float) -> void:
	for previous in _objective_queue:
		if int(previous.get("day", -1)) < game.day and str(previous.get("status", "")) == "active":
			previous["status"] = "superseded"
	var todays_objectives: Array[Dictionary] = []
	for story_objective in STORY_OBJECTIVES:
		if int(story_objective.get("day", -1)) == game.day:
			todays_objectives.append(story_objective)
	for slot in 2:
		var activity_index := posmod(game.day + slot * 3, DAILY_SIDE_ACTIVITIES.size())
		var daily_activity: Dictionary = DAILY_SIDE_ACTIVITIES[activity_index].duplicate(true)
		daily_activity["id"] = "daily_%d_%s" % [game.day, str(daily_activity.get("id", "activity"))]
		daily_activity["day"] = game.day
		todays_objectives.append(daily_activity)
	for objective in todays_objectives:
		var event_day := int(objective.get("day", -1))
		var event_key := str(objective.get("id", str(event_day)))
		if event_day == game.day and not _unlocked_objectives.has(event_key):
			var unlocked: Dictionary = objective.duplicate(true)
			unlocked["status"] = "active"
			match str(unlocked.get("kind", "")):
				"library_study":
					unlocked["baseline_study"] = _total_library_study_minutes()
				"hall_sit":
					unlocked["progress_seconds"] = 0.0
				"rare_fish_caught":
					var rare_fishing := _find_fishing_feature()
					unlocked["baseline_rare"] = int(rare_fishing.get("rare_caught_total")) if rare_fishing != null else 0
				"fish_gift_guard":
					var gift_fishing := _find_fishing_feature()
					unlocked["baseline_gifts"] = int(gift_fishing.get("gifted_fish_total")) if gift_fishing != null else 0
				"hall_mc_talk":
					var hall_mc := _find_map_feature("hoitruongB.gd")
					unlocked["baseline_mc_talks"] = int(hall_mc.get("mc_talk_total")) if hall_mc != null else 0
				"progress_counter":
					var counter_feature := _find_feature_with_script(str(unlocked.get("feature", "")))
					unlocked["baseline_count"] = int(counter_feature.get(str(unlocked.get("counter", "")))) if counter_feature != null else 0
					unlocked["progress_count"] = 0
			_objective_queue.append(unlocked)
			_unlocked_objectives[event_key] = true
			_objective_layer.visible = true

	if _objective_feedback_time > 0.0:
		_objective_feedback_time = maxf(0.0, _objective_feedback_time - delta)
	for objective in _objective_queue:
		if str(objective.get("status", "")) != "active":
			continue
		if str(objective.get("kind", "")) == "progress_counter":
			var progress_feature := _find_feature_with_script(str(objective.get("feature", "")))
			if progress_feature != null:
				var observed_count := int(progress_feature.get(str(objective.get("counter", "")))) - int(objective.get("baseline_count", 0))
				objective["progress_count"] = maxi(int(objective.get("progress_count", 0)), observed_count)
		if str(objective.get("kind", "")) == "hall_sit" and not get_tree().paused and game.day == int(objective.get("day", -1)) and game.game_min >= float(objective.get("after_minute", 0.0)):
			var hall := _find_map_feature("hoitruongB.gd")
			if hall != null and bool(hall.get("inside")) and int(hall.get("seat_idx")) >= 0:
				objective["progress_seconds"] = float(objective.get("progress_seconds", 0.0)) + delta
		if _is_objective_complete(objective):
			objective["status"] = "complete"
			var drl_reward := int(objective.get("drl_reward", 1))
			if drl_reward > 0 and game.stats != null:
				game.stats.add_drl(drl_reward, "Nhiệm vụ ngày: " + str(objective.get("title", "")))
			_objective_feedback = "✓ Hoàn thành: " + str(objective.get("title", ""))
			if drl_reward > 0:
				_objective_feedback += " · +%d ĐRL" % drl_reward
			_objective_feedback_time = 3.2
			continue
		var deadline := int(objective.get("deadline_week", 0))
		var objective_day := int(objective.get("day", -1))
		var deadline_minute := float(objective.get("deadline_minute", -1.0))
		var day_expired: bool = deadline_minute >= 0.0 and objective_day >= 0 and (game.day > objective_day or (game.day == objective_day and game.game_min >= deadline_minute))
		if (deadline > 0 and Schedule.week_no(game.day) > deadline) or day_expired:
			objective["status"] = "expired"
			_objective_feedback = "Sự kiện đã qua: " + str(objective.get("title", ""))
			_objective_feedback_time = 3.0
	_refresh_objective_ui()


func _current_objectives() -> Array[Dictionary]:
	var current: Array[Dictionary] = []
	for objective in _objective_queue:
		if str(objective.get("status", "")) in ["active", "complete", "expired"] and int(objective.get("day", -1)) == game.day:
			current.append(objective)
	return current


func _is_objective_complete(objective: Dictionary) -> bool:
	var kind := str(objective.get("kind", ""))
	match kind:
		"enter_module":
			var module := _find_map_feature(str(objective.get("module", "")))
			return module != null and bool(module.get("inside"))
		"scheduled_module":
			var scheduled_module := _find_map_feature(str(objective.get("module", "")))
			return scheduled_module != null and bool(scheduled_module.get("inside")) and _scheduled_course_active(str(objective.get("course", "")), str(objective.get("place", "")))
		"borrow_book":
			var library := _find_map_feature("thu_vien.gd")
			return library != null and not str(library.get("_borrowed")).is_empty()
		"class_started":
			var classes := _find_feature_with_script("/scripts/features/class_attendance.gd")
			if classes == null:
				return false
			var sessions: Variant = classes.get("_started_sessions")
			if typeof(sessions) != TYPE_DICTIONARY:
				return false
			for session_id in sessions:
				var fields := str(session_id).split(":")
				if fields.size() >= 3 and int(fields[0]) == int(objective.get("day", -1)) and fields[1] == str(objective.get("course", "")) and int(fields[2]) == int(objective.get("session_start", -1)):
					return true
			return false
		"hall_sit":
			return float(objective.get("progress_seconds", 0.0)) >= float(objective.get("seconds", 30.0))
		"hall_mc_talk":
			var hall_mc := _find_map_feature("hoitruongB.gd")
			return hall_mc != null and int(hall_mc.get("mc_talk_total")) > int(objective.get("baseline_mc_talks", 0))
		"progress_counter":
			return int(objective.get("progress_count", 0)) >= int(objective.get("target", 1))
		"rare_fish_caught":
			var fishing := _find_fishing_feature()
			return fishing != null and int(fishing.get("rare_caught_total")) > int(objective.get("baseline_rare", 0))
		"fish_gift_guard":
			var fishing := _find_fishing_feature()
			return fishing != null and int(fishing.get("gifted_fish_total")) > int(objective.get("baseline_gifts", 0))
		"homework_completed":
			var classes := _find_feature_with_script("/scripts/features/class_attendance.gd")
			if classes == null or not classes.has_method("get_homework_assignments"):
				return false
			for assignment in classes.call("get_homework_assignments"):
				if bool(assignment.get("completed", false)) and str(assignment.get("course_code", "")).begins_with(str(objective.get("course", ""))):
					return true
			return false
		"library_study":
			return _total_library_study_minutes() - float(objective.get("baseline_study", 0.0)) >= float(objective.get("minutes", 30.0))
		"exam_completed":
			var quiz := _find_feature_with_script("/scripts/features/math_quiz.gd")
			if quiz == null:
				return false
			var attempts: Variant = quiz.get("official_exam_attempts")
			if typeof(attempts) != TYPE_DICTIONARY:
				return false
			var attempt: Variant = attempts.get(str(objective.get("exam", "")), {})
			return typeof(attempt) == TYPE_DICTIONARY and str(attempt.get("status", "")) == "completed"
		"tuition_resolved":
			return game.stats != null and bool(game.stats.get("final_tuition_resolved"))
	return false

func _scheduled_course_active(course_name: String, place: String) -> bool:
	var weekday := Schedule.weekday(game.day) + 2
	for course_value in Schedule.courses_on(weekday):
		if typeof(course_value) != TYPE_ARRAY:
			continue
		var course: Array = course_value
		if course.size() < 5 or str(course[0]) != course_name or str(course[4]) != place:
			continue
		var span := Schedule.time_range(str(course[1]), str(course[3]))
		if game.game_min >= float(span[0]) and game.game_min < float(span[1]):
			return true
	return false

func _find_fishing_feature() -> Node:
	return _find_feature_with_script("/scripts/features/fishing.gd")

func _objective_body(objective: Dictionary) -> String:
	var kind := str(objective.get("kind", ""))
	if kind == "hall_sit":
		var remaining := maxi(ceili(float(objective.get("seconds", 30.0)) - float(objective.get("progress_seconds", 0.0))), 0)
		return "%s · Còn %d giây ngồi yên." % [str(objective.get("text", "")), remaining]
	if kind == "rare_fish_caught":
		var fishing := _find_fishing_feature()
		var caught := maxi(int(fishing.get("rare_caught_total")) - int(objective.get("baseline_rare", 0)), 0) if fishing != null else 0
		return "%s · Cá koi mới câu: %d/1." % [str(objective.get("text", "")), caught]
	if kind == "fish_gift_guard":
		var fishing := _find_fishing_feature()
		return "%s · Cá đang có: %d." % [str(objective.get("text", "")), _fish_inventory_count(fishing)]
	return str(objective.get("text", ""))

func _fish_inventory_count(fishing: Node) -> int:
	if fishing == null:
		return 0
	var counts: Variant = fishing.get("counts")
	var items: Variant = fishing.get("ITEMS")
	if not counts is Dictionary or not items is Array:
		return 0
	var total := 0
	for item in items:
		if int(item.get("kind", 1)) == 0:
			total += int(counts.get(str(item.get("name", "")), 0))
	return total

func wants_fish_donation() -> bool:
	for objective in _current_objectives():
		if str(objective.get("status", "")) == "active" and str(objective.get("kind", "")) == "fish_gift_guard":
			return true
	return false

func migrate_week_one_objectives(saved_version: int) -> void:
	if saved_version >= WEEK_ONE_QUEST_VERSION:
		return
	var kept: Array[Dictionary] = []
	for objective in _objective_queue:
		if int(objective.get("day", -1)) > 6:
			kept.append(objective)
	_objective_queue = kept
	for key in _unlocked_objectives.keys():
		if str(key).begins_with("w1_d") or str(key) in ["0", "1", "2", "3", "4", "5", "6"]:
			_unlocked_objectives.erase(key)
	if game.day > 6:
		for objective in STORY_OBJECTIVES:
			if int(objective.get("day", -1)) <= 6:
				_unlocked_objectives[str(objective.get("id", str(objective.get("day", -1))))] = true


func restore_objective_progress() -> void:
	for objective in _objective_queue:
		if str(objective.get("kind", "")) != "progress_counter":
			continue
		var counter_feature := _find_feature_with_script(str(objective.get("feature", "")))
		if counter_feature == null:
			continue
		var current_count := int(counter_feature.get(str(objective.get("counter", ""))))
		objective["baseline_count"] = current_count - int(objective.get("progress_count", 0))


func _find_map_feature(filename: String) -> Node:
	return _find_feature_with_script("/scripts/maps/" + filename)


func _find_feature_with_script(path_suffix: String) -> Node:
	for feature in game.features:
		var script: Variant = feature.get_script()
		if script is Script and str(script.resource_path).ends_with(path_suffix):
			return feature
	return null


func _total_library_study_minutes() -> float:
	var library := _find_map_feature("thu_vien.gd")
	if library == null:
		return 0.0
	var study: Variant = library.get("_study_today")
	if typeof(study) != TYPE_DICTIONARY:
		return 0.0
	var total := 0.0
	for minutes in study.values():
		total += float(minutes)
	return total


func _build_objective_ui() -> void:
	_objective_layer = CanvasLayer.new()
	_objective_layer.layer = 7
	_objective_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_objective_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_objective_layer.add_child(root)
	_objective_panel = PanelContainer.new()
	_objective_panel.anchor_left = 0.0
	_objective_panel.anchor_right = 0.0
	_objective_panel.offset_left = 6.0
	_objective_panel.offset_right = 114.0
	_objective_panel.offset_top = 39.0
	_objective_panel.offset_bottom = 55.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.075, 0.14, 0.94)
	style.border_color = Color("75c8ff")
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(3)
	_objective_panel.add_theme_stylebox_override("panel", style)
	_objective_panel.visible = false
	root.add_child(_objective_panel)
	var theme := Theme.new()
	theme.default_font = game.font
	_objective_panel.theme = theme
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	_objective_panel.add_child(column)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	column.add_child(row)
	_objective_title = Label.new()
	_objective_title.add_theme_font_size_override("font_size", 5)
	_objective_title.add_theme_color_override("font_color", Color("ffd23f"))
	row.add_child(_objective_title)
	_objective_text = Label.new()
	_objective_text.autowrap_mode = TextServer.AUTOWRAP_OFF
	_objective_text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_objective_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_objective_text.add_theme_font_size_override("font_size", 5)
	_objective_text.add_theme_color_override("font_color", Color("f4f7ff"))
	row.add_child(_objective_text)
	_objective_toggle_hint = Label.new()
	_objective_toggle_hint.add_theme_font_size_override("font_size", 5)
	_objective_toggle_hint.add_theme_color_override("font_color", Color("a9b8cd"))
	row.add_child(_objective_toggle_hint)
	_objective_detail = Label.new()
	_objective_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective_detail.add_theme_font_size_override("font_size", 8)
	_objective_detail.add_theme_color_override("font_color", Color("f4f7ff"))
	_objective_detail.visible = false
	column.add_child(_objective_detail)


func _is_student_panel_open() -> bool:
	var panel_feature := _find_feature_with_script("/scripts/features/student_panel.gd")
	return panel_feature != null and bool(panel_feature.get("active"))

func _refresh_objective_ui() -> void:
	if _objective_layer == null:
		return
	var current := _current_objectives()
	var shown := not current.is_empty() or _objective_feedback_time > 0.0
	var title := ""
	var body := ""
	var detail := ""
	var text_color := Color("f4f7ff")
	var complete_count := 0
	var resolved_count := 0
	var active_objective: Dictionary = {}
	var detail_lines: Array[String] = []
	var activity_title := "HOẠT ĐỘNG HẰNG NGÀY" if _objective_hud_expanded else "HOẠT ĐỘNG"
	for objective in current:
		var status := str(objective.get("status", ""))
		if status == "complete":
			complete_count += 1
			resolved_count += 1
		elif status == "expired":
			resolved_count += 1
		if status == "complete":
			detail_lines.append("✓ %s — %s · Đã hoàn thành" % [str(objective.get("title", "")), _objective_body(objective)])
		elif status == "expired":
			detail_lines.append("× %s — %s · Đã hết hạn" % [str(objective.get("title", "")), _objective_body(objective)])
		else:
			detail_lines.append("› %s — %s" % [str(objective.get("title", "")), _objective_body(objective)])
		if status == "active" and active_objective.is_empty():
			active_objective = objective
	detail = "\n".join(detail_lines)
	if _objective_feedback_time > 0.0:
		title = activity_title
		body = _objective_feedback if _objective_hud_expanded else "✓"
		text_color = Color("8ff0ad") if _objective_feedback.begins_with("✓") else Color("ffd23f")
	elif not current.is_empty():
		if active_objective.is_empty():
			if complete_count == current.size():
				title = activity_title
				body = "Hoàn tất %d/%d" % [complete_count, current.size()] if _objective_hud_expanded else "%d/%d" % [complete_count, current.size()]
				text_color = Color("8ff0ad")
			else:
				title = activity_title
				body = "Đã qua · %d/%d xong" % [complete_count, current.size()] if _objective_hud_expanded else "%d/%d" % [resolved_count, current.size()]
		else:
			title = activity_title
			body = "%d/%d · %s" % [resolved_count + 1, current.size(), str(active_objective.get("title", ""))] if _objective_hud_expanded else "%d/%d" % [resolved_count + 1, current.size()]
	var should_show := shown and not _is_student_panel_open()
	var display_key := "%s|%s|%s|%s|%s|%s" % [str(should_show), str(_objective_hud_expanded), title, body, detail, text_color.to_html(true)]
	if display_key == _objective_display_cache:
		return
	_objective_display_cache = display_key
	_objective_panel.visible = should_show
	_objective_title.text = title
	_objective_text.text = body
	_objective_text.add_theme_color_override("font_color", text_color)
	_objective_detail.text = detail
	_objective_detail.visible = _objective_hud_expanded and not detail.is_empty()
	_objective_detail.custom_minimum_size = Vector2(0.0, float(current.size()) * 34.0 if _objective_hud_expanded else 0.0)
	_objective_toggle_hint.text = "O -" if _objective_hud_expanded else "O +"
	_objective_title.add_theme_font_size_override("font_size", 8 if _objective_hud_expanded else 5)
	_objective_text.add_theme_font_size_override("font_size", 9 if _objective_hud_expanded else 5)
	_objective_toggle_hint.add_theme_font_size_override("font_size", 7 if _objective_hud_expanded else 5)
	_objective_panel.anchor_left = 0.08 if _objective_hud_expanded else 0.0
	_objective_panel.anchor_right = 0.92 if _objective_hud_expanded else 0.0
	_objective_panel.offset_left = 0.0 if _objective_hud_expanded else 6.0
	_objective_panel.offset_right = 0.0 if _objective_hud_expanded else 114.0
	_objective_panel.offset_top = 6.0 if _objective_hud_expanded else 39.0
	_objective_panel.offset_bottom = 48.0 + float(current.size()) * 34.0 if _objective_hud_expanded else 55.0


func _objective_one_line(objective: Dictionary) -> String:
	var kind := str(objective.get("kind", ""))
	match kind:
		"scheduled_module":
			return "%s · Vào đúng tiết ở Nhà Thể dục." % str(objective.get("title", ""))
		"class_started":
			return "%s · Đến đúng phòng và ngồi vào bàn đúng giờ." % str(objective.get("title", ""))
		"enter_module":
			var destination := "thư viện" if str(objective.get("module", "")) == "thu_vien.gd" else "căn tin"
			return "%s · Ghé %s trong ngày." % [str(objective.get("title", "")), destination]
		"hall_sit":
			var remaining := maxi(ceili(float(objective.get("seconds", 30.0)) - float(objective.get("progress_seconds", 0.0))), 0)
			return "Ngồi nghe tuyên truyền ở Hội trường B · còn %d giây." % remaining
		"hall_mc_talk":
			return "Nghe MC ở Hội trường B · nhấn E gần sân khấu."
		"rare_fish_caught":
			var fishing := _find_fishing_feature()
			var caught := maxi(int(fishing.get("rare_caught_total")) - int(objective.get("baseline_rare", 0)), 0) if fishing != null else 0
			return "Câu cá koi vàng · %d/1." % caught
		"fish_gift_guard":
			var fishing := _find_fishing_feature()
			return "Tặng cá cho bác bảo vệ · cá trong túi: %d." % _fish_inventory_count(fishing)
		"progress_counter":
			var count := int(objective.get("progress_count", 0))
			return "%s · %d/%d." % [str(objective.get("text", "")), count, int(objective.get("target", 1))]
	return str(objective.get("title", "")) + " · " + str(objective.get("text", ""))

# ---------- TYPEWRITER TICK SOUND ----------
func _setup_tick() -> void:
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 22050.0
	gen.buffer_length = 0.05
	_tick_player = AudioStreamPlayer.new()
	_tick_player.stream = gen
	_tick_player.volume_db = -14.0
	_tick_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_tick_player)
	_tick_player.play()

func _play_tick() -> void:
	var now := Time.get_ticks_msec()
	if now - _tick_last_ms < 42:
		return
	_tick_last_ms = now
	if not _tick_player.playing:
		_tick_player.play()
	var pb := (_tick_player.get_stream_playback() as AudioStreamGeneratorPlayback)
	if pb == null:
		return
	var frames := pb.get_frames_available()
	for i in frames:
		var t := float(i) / 22050.0
		var env := exp(-t * 90.0)
		var s := sin(TAU * 920.0 * t) * env * 0.35
		pb.push_frame(Vector2(s, s))

# ---------- XÂY DỰNG UI ----------
func _build_ui() -> void:
	# Nền mờ
	_bg = ColorRect.new()
	_bg.color = Color(0.0, 0.0, 0.0, 0.72)
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(_bg)

	# Panel giữa màn hình
	var panel := PanelContainer.new()
	panel.position = Vector2(50, 60)
	panel.size = Vector2(380, 160)
	panel.custom_minimum_size = Vector2(380, 160)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("0f172a")
	style.border_color = Color("facc15")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", style)
	_layer.add_child(panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)

	# Icon + tiêu đề
	var title := Label.new()
	title.text = "✦ NHẬT KÝ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", Color("facc15"))
	col.add_child(title)

	# Text cốt truyện
	_story_label = RichTextLabel.new()
	_story_label.bbcode_enabled = false
	_story_label.fit_content = true
	_story_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story_label.custom_minimum_size = Vector2(348, 72)
	_story_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_story_label.add_theme_font_size_override("normal_font_size", 12)
	_story_label.add_theme_color_override("default_color", Color("f8fafc"))
	col.add_child(_story_label)

	# Hint
	_hint_label = Label.new()
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint_label.add_theme_font_size_override("font_size", 10)
	_hint_label.add_theme_color_override("font_color", Color("64748b"))
	col.add_child(_hint_label)


func _build_endgame_ui() -> void:
	_endgame_layer = CanvasLayer.new()
	_endgame_layer.layer = 35
	_endgame_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	_endgame_layer.visible = false
	add_child(_endgame_layer)

	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.04, 0.09, 0.86)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_endgame_layer.add_child(bg)

	var panel := PanelContainer.new()
	panel.position = Vector2(36, 26)
	panel.size = Vector2(408, 218)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("0f172a")
	style.border_color = Color("ffd23f")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	_endgame_layer.add_child(panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)

	_endgame_title = Label.new()
	_endgame_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_endgame_title.add_theme_font_size_override("font_size", 13)
	_endgame_title.add_theme_color_override("font_color", Color("ffd23f"))
	col.add_child(_endgame_title)

	_endgame_body = Label.new()
	_endgame_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_endgame_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_endgame_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_endgame_body.add_theme_font_size_override("font_size", 9)
	_endgame_body.add_theme_color_override("font_color", Color("f8fafc"))
	col.add_child(_endgame_body)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 12)
	col.add_child(btn_row)

	_endgame_menu_btn = _make_endgame_button("VỀ MENU CHÍNH", Color("8b2635"), Color("b94b58"))
	_endgame_menu_btn.pressed.connect(_go_to_main_menu)
	btn_row.add_child(_endgame_menu_btn)

	var free_btn := _make_endgame_button("TIẾP TỤC DẠO CHƠI", Color("1e3a5f"), Color("2c5282"))
	free_btn.pressed.connect(_close_endgame_continue)
	btn_row.add_child(free_btn)


func _make_endgame_button(text: String, bg: Color, hover_bg: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(150, 24)
	btn.add_theme_font_size_override("font_size", 9)
	btn.add_theme_color_override("font_color", Color.WHITE)
	var normal := StyleBoxFlat.new()
	normal.bg_color = bg
	normal.border_color = Color("64748b")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(6)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = hover_bg
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", normal)
	return btn


func _show_semester_endgame() -> void:
	_endgame_shown = true
	var gpa_v := float(game.stats.get("gpa")) if game.stats != null else 3.0
	var drl_v := int(game.stats.get("drl")) if game.stats != null else 70
	var rank := "HOÀN THÀNH HỌC KỲ"
	if gpa_v >= 3.2 and drl_v >= 80:
		rank = "XUẤT SẮC · SINH VIÊN TIÊU BIỂU"
	elif gpa_v < 2.0 or drl_v < 50:
		rank = "CẢNH BÁO HỌC VỤ"
	_endgame_title.text = "🎓 KẾT THÚC HỌC KỲ · END GAME"
	_endgame_body.text = "Xếp loại: %s\nGPA: %.2f/4.0   |   Điểm rèn luyện: %d/100\n\nChúc mừng bạn đã hoàn thành trọn vẹn học kỳ đầu tiên tại HCMUS Cơ sở Đông Hòa!\nCảm ơn bạn đã đồng hành và trải nghiệm Daily US.\nChúc bạn nhiều sức khỏe, học tốt và hẹn gặp lại!" % [rank, gpa_v, drl_v]
	super.begin()
	_endgame_layer.visible = true
	get_tree().paused = true
	_endgame_menu_btn.grab_focus()


func _close_endgame_continue() -> void:
	_endgame_layer.visible = false
	get_tree().paused = false
	super.finish()


func _go_to_main_menu() -> void:
	for feature in game.features:
		if feature != null and is_instance_valid(feature) and feature.has_method("save_game"):
			feature.call("save_game")
			break
	_endgame_layer.visible = false
	get_tree().paused = false
	super.finish()
	get_tree().change_scene_to_file("res://scripts/menu/main_menu.tscn")
