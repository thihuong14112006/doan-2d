# Game thám hiểm 2D — Godot 4.8 (GDScript)

Game hành động – thám hiểm 16-bit: hiệp sĩ đi trong hầm ngục, chém quái bằng kiếm và 4 chiêu,
xuống 3 tầng hầm, hạ Quỷ Vương. Có animation nhân vật, hiệu ứng vòng lặp, nhạc nền, menu tạm dừng
và lưu/tiếp tục.

![Menu + hướng dẫn](docs/screenshots/menu_help.png)
![Thanh chiêu 1 2 3 4](docs/screenshots/skillbar.png)

## Yêu cầu

- **Godot 4.8** trở lên, bản **standard** (`Godot_v4.8-stable_win64.exe`).
- **Không cần .NET/Mono** — project thuần **GDScript**, không có file C# nào.
- Không cần cài thêm plugin/gói asset nào: toàn bộ ảnh, âm thanh, nhạc đã nằm trong repo.

## Tải về và chạy

```bash
git clone <địa-chỉ-repo> buithanhdat
cd buithanhdat
```

1. Mở Godot → **Import** → trỏ tới file `project.godot` → **Import & Edit**.
2. Lần đầu mở, Godot tự import lại ảnh/âm thanh (vài giây, có thanh tiến trình) — chờ xong là được.
3. Bấm **F5** (Run Project). Scene chính: `scenes/StartMenu.tscn`.

Chạy bằng dòng lệnh (thay đường dẫn Godot của bạn):

```powershell
<duong-dan-toi-godot>/Godot_v4.8-stable_win64.exe --path "<thu-muc-project>"
```

## Điều khiển

| Phím | Tác dụng |
|---|---|
| `W` `A` `S` `D` hoặc phím mũi tên | Đi 4 hướng |
| `Space` hoặc chuột trái | Chém thường (hồi 0.35s) |
| `1` | **Quả Cầu Xanh** — bắn cầu năng lượng xanh, xuyên tối đa 4 quái, hồi 4s |
| `2` | **Lướt Chém** — lướt nhanh bất tử, 30 sát thương, hồi 5s |
| `3` | **Dao Ném** — ném dao bay xoay, 45 sát thương, hồi 5s |
| `4` | **Hồi Phục** — +40 máu, hồi 15s |
| `Esc` | Tạm dừng (tiếp tục / lưu game / về menu / thoát) |
| Bước vào cầu thang | Sang tầng tiếp theo (góc phòng) |

## Nội dung

- **3 màn**: `Tầng 1 — sảnh dungeon` → `Tầng 2 — hầm tối` → `Hang ổ Quỷ Vương` (boss cuối).
  Hạ boss → màn hình **CHIẾN THẮNG**.
- **Nhân vật có animation** (idle / đi / trúng đòn / chết × 3 hướng) từ pack CC0 Snoblin.
- **Quái**: bộ xương, ma, slime (ảnh tĩnh + nhún/nghiêng + loé trắng khi trúng đòn, xoay ngã khi chết)
  và **grunt / grunt_brute** dùng animation đầy đủ.
- **Boss Quỷ Vương**: đuổi theo, lao tới (có **báo trước 0.3s** để né), ném rìu theo loạt, thanh máu riêng.
- **Chiến đấu**: vệt chém hình lưỡi liềm vẽ bằng code + tia lửa khi trúng; 4 chiêu có hào quang/vệt lửa.
- **HUD**: thanh máu, số quái đã hạ, tên tầng, gợi ý, thanh chiêu 4 ô (icon + phím + số giây hồi chiêu).
- **Nhạc nền + hiệu ứng âm thanh** (CC0), **menu tạm dừng (Esc)**, **lưu / tiếp tục**.

## Lưu game

- Tự lưu mỗi khi vào màn mới (máu, số quái, màn hiện tại) + nút **Lưu game** trong menu tạm dừng.
- File lưu: `user://save.json` → trên Windows là
  `%APPDATA%\Godot\app_userdata\do-an\save.json`.
- Menu chính hiện nút **Tiếp tục** khi có file lưu; **Bắt đầu chơi** sẽ xoá file lưu cũ.

## Cấu trúc

```
project.godot            # main scene = StartMenu, autoload GameState/Sfx/Music, input WASD + 1 2 3 4
scenes/
├── StartMenu.tscn       # menu: Tiếp tục / Bắt đầu / Hướng dẫn chơi / Thoát
├── Main.tscn            # Tầng 1
├── Level2.tscn          # Tầng 2
├── Level3.tscn          # Hang Quỷ Vương (boss + màn thắng)
├── Victory.tscn         # màn hình CHIẾN THẮNG
├── Player.tscn          # CharacterBody2D + AnimatedSprite2D (hero.tres)
├── Monster.tscn         # CharacterBody2D + ảnh tĩnh hoặc AnimatedSprite2D (grunt.tres)
├── Boss.tscn            # Quỷ Vương
├── Slash.tscn           # vệt chém (cung vẽ bằng code + tia lửa)
├── Orb.tscn             # quả cầu xanh (chiêu 1, bay xuyên quái)
├── Knife.tscn           # dao ném (chiêu 3, bay xoay)
├── EnemyProjectile.tscn # rìu bay của boss
├── SkillBar.tscn        # thanh chiêu 4 ô
├── PauseMenu.tscn       # menu tạm dừng
├── HUD.tscn             # HUD + SkillBar + PauseMenu
└── Stairs.tscn          # cầu thang đổi màn
scripts/                 # GameState, Sfx, Music, Player, Monster, Boss, Slash, SlashArc,
                         # SkillDB, SkillBar, Orb, Knife, EnemyProjectile, HUD, PauseMenu, ...
assets/
├── tiny_dungeon/        # Kenney Tiny Dungeon (CC0) — tile 16×16, icon chiêu
├── audio/sfx/           # 10 hiệu ứng Kenney (CC0)
├── audio/music/         # dungeon.ogg, boss.ogg (CC0, Super 16-Bit Sounds)
├── generated/           # ảnh map/cầu thang ghép sẵn từ tile
├── store/               # asset tải từ Godot Asset Store (đều CC0, xem CREDITS.md)
│   ├── snoblin_topdown/       # sheet nhân vật + anim/hero.tres, grunt.tres
│   ├── free_pixel_effects/    # VFX 1 lần: hit spark, nổ, phép
│   └── free_pixel_loops/      # VFX vòng lặp: hào quang, lửa
├── ui/skills/           # icon 4 chiêu
└── CREDITS.md           # nguồn + giấy phép từng pack
tools/                   # script test tự động (không cần cho game)
docs/screenshots/        # ảnh chụp khi kiểm thử
plans/                   # kế hoạch làm việc
```

## Asset & bản quyền

Tất cả asset đều **CC0 1.0** (dùng tự do, kể cả thương mại). Chi tiết + link nguồn: **`assets/CREDITS.md`**.

| Pack | Tác giả | Dùng cho |
|---|---|---|
| Tiny Dungeon | Kenney | tile, icon chiêu |
| RPG/Interface/Impact Audio | Kenney | hiệu ứng âm thanh |
| Top-Down Prototype Character | Snoblin | animation nhân vật/quái |
| Free Pixel Effects | cs5475 | VFX chém/nổ/phép |
| Free Pixel Loops | cs5475 | hào quang, lửa cho chiêu |
| Super 16-Bit Sounds | Dylann Taylor | nhạc nền |

## Test tự động (không bắt buộc)

```powershell
<godot> --headless --path . res://tools/validate_project.tscn   # kiểm tra thiếu file / scene lỗi
<godot> --headless --path . res://tools/smoke_test.tscn         # chiêu 1 2 3 4 + bàn phím + thanh chiêu
<godot> --headless --path . res://tools/smoke_anim.tscn         # animation nhân vật + vệt chém
<godot> --headless --path . res://tools/smoke_boss.tscn         # hạ boss → thắng
<godot> --headless --path . res://tools/smoke_menu.tscn         # menu + bảng hướng dẫn
<godot> --headless --path . res://tools/smoke_phase6.tscn       # pause, nhạc, lưu/tải, quái animation
```

Mỗi test in `... ok=true` và trả mã thoát 0 khi đạt.

## Công cụ dev (không cần thiết để chơi)

Repo có kèm `addons/godot_mcp/` — plugin editor **MCP** dùng để AI đọc/sửa scene lúc phát triển,
và autoload `MCPRuntimeProbe` (chỉ hoạt động khi chạy từ editor ở chế độ debug, **không ảnh hưởng
game** và tự tắt trong bản export).

Nếu không dùng, có thể gỡ sạch mà game vẫn chạy y hệt:

1. **Project → Project Settings → Plugins** → tắt `godot_mcp`.
2. **Project Settings → Globals/Autoload** → xoá `MCPRuntimeProbe`.
3. Xoá thư mục `addons/godot_mcp` (và `tools/` nếu không cần test).

## Ghi chú kỹ thuật

- Cửa sổ mặc định 1152×648, map 960×640 (60×40 ô 16px), camera zoom **4x** ở màn thường.
- Renderer **GL Compatibility**, `default_texture_filter = Nearest` để pixel sắc nét khi zoom.
- Nền map là **ảnh ghép sẵn** (`assets/generated/`) thay vì `texture_repeat` cho ổn định trên mọi máy.
- Va chạm: tường `StaticBody2D`; người chơi/quái `CharacterBody2D` (Floating); group `player`/`monsters`.
- Vị trí xuất hiện lấy từ `Marker2D` trong node `Spawns` qua `GameState.next_spawn`.

## Hạn chế đã biết

- Map là ảnh tĩnh (chưa dùng `TileMapLayer`) nên sửa map phải sinh lại ảnh trong `assets/generated/`.
- Quái bộ xương/ma/slime dùng ảnh tĩnh (chỉ nhún/nghiêng + hiệu ứng trúng đòn/chết), chưa có
  animation đi 4 hướng như nhân vật.
- Chưa có `export_presets.cfg`: muốn xuất `.exe` thì mở **Project → Export** và thêm preset Windows Desktop.