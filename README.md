# 🎓 Một ngày ở HCMUS — Đông Hòa

> **Một trò chơi 2D góc nhìn từ trên xuống về nhịp sống trong khuôn viên HCMUS cơ sở Đông Hòa.**
> Khám phá khuôn viên, trò chuyện với NPC và trải nghiệm các hoạt động học tập trong game.

<p align="center">
  <img src="https://img.shields.io/badge/Engine-Godot_4.7-478CBF?logo=godot-engine&logoColor=white" alt="Godot 4.7">
  <img src="https://img.shields.io/badge/Language-GDScript-355570" alt="GDScript">
  <img src="https://img.shields.io/badge/Project-Student_game-7C3AED" alt="Student game">
</p>

## 🌿 Về dự án

Game tái hiện khuôn viên trường theo phong cách pixel art được vẽ bằng code. Người chơi có thể đi quanh trường, gặp các nhân vật, vào một số công trình và tham gia những hoạt động gắn với đời sống sinh viên.

Repo gồm hai phần:

| Thư mục | Nội dung |
| --- | --- |
| [`hcmus_dong_hoa/`](hcmus_dong_hoa/) | Game chính, phát triển bằng Godot 4.7 |
| [`online_judge_server/`](online_judge_server/) | Dịch vụ chấm bài C++17 dùng cho tính năng lập trình trong game |

## ✨ Một số điểm nổi bật

- Khám phá bản đồ khuôn viên HCMUS — Đông Hòa và đi vào một số công trình.
- Gặp NPC, trò chuyện và tương tác trong thế giới game.
- Tham gia các hoạt động học tập như quiz Toán và lập trình.
- Dự án được chia thành các module bản đồ và gameplay để thuận tiện phát triển theo nhóm.

## 🚀 Chạy game

1. Cài [Godot 4.7](https://godotengine.org/download/).
2. Mở Godot Project Manager, chọn **Import**.
3. Chọn file `hcmus_dong_hoa/project.godot`.
4. Mở project và nhấn **F6** hoặc **F5** để chạy.

Khi chạy lần đầu, Godot có thể cần một chút thời gian để import tài nguyên.

## 🎮 Điều khiển cơ bản

| Phím | Tác vụ |
| --- | --- |
| `W A S D` hoặc phím mũi tên | Di chuyển |
| `E` | Tương tác, trò chuyện hoặc vào/ra công trình khi đứng gần |
| `Esc` | Mở menu tạm dừng |

Các tính năng khác có thể hiển thị hướng dẫn ngay trong game. Xem [`HUONG_DAN.md`](hcmus_dong_hoa/HUONG_DAN.md) để biết chi tiết.

## 🧩 Cấu trúc dự án

```text
GameTeam/
├── hcmus_dong_hoa/          # Game Godot
│   ├── main.gd              # Điều phối game
│   ├── project.godot        # Cấu hình project
│   └── scripts/
│       ├── core/            # Trạng thái và cập nhật thế giới
│       ├── draw/            # Công cụ vẽ và nhân vật
│       ├── maps/            # Bản đồ, công trình và registry bản đồ
│       ├── features/        # Gameplay và registry tính năng
│       └── systems/         # Hệ thống dùng chung
└── online_judge_server/     # API chấm bài C++17
```

Gameplay dùng chung được đăng ký trong `hcmus_dong_hoa/scripts/features/registry.gd`; module địa điểm riêng của bản đồ được đăng ký trong `hcmus_dong_hoa/scripts/maps/registry.gd`.

## 👥 Phát triển cùng nhóm

Nhóm dùng GitHub để làm việc trên các nhánh riêng và gộp thay đổi qua Pull Request. Hướng dẫn chi tiết:

- [Hướng dẫn làm việc bằng Git](hcmus_dong_hoa/HUONG_DAN_GIT.md)
- [Hướng dẫn cấu trúc và phát triển game](hcmus_dong_hoa/HUONG_DAN.md)
- [Hướng dẫn quiz](hcmus_dong_hoa/HUONG_DAN_QUIZ.md)

## 🖥️ Online Judge

Máy chủ chấm bài chỉ cần chạy riêng khi dùng tính năng chấm C++ từ xa. Cách chạy local, Docker và cấu hình endpoint được ghi trong [`online_judge_server/README.md`](online_judge_server/README.md).

---

*Đồ án nhóm — phát triển với Godot và GDScript.*
