# Game thám hiểm 2D — Godot 4.8 (.NET)

Demo game hành động - thám hiểm chơi được: hiệp sĩ đi trong hầm ngục, chém quái, có thanh máu,
cầu thang xuống tầng hầm sâu hơn, màn hình bắt đầu và âm thanh hiệu ứng.

![Menu](docs/screenshots/start-menu.png)
![Chiến đấu](docs/screenshots/combat.png)

## Chạy game

**Bằng editor:** mở Godot 4.8 **.NET/Mono** → Import → chọn `project.godot` → bấm **F5**.

**Bằng dòng lệnh:**

```
& "C:\Users\PC\Desktop\Godot_v4.8-stable_mono_win64\Godot_v4.8-stable_mono_win64\Godot_v4.8-stable_mono_win64.exe" --path "<đường-dẫn-tới-thư-mục-này>"
```

(Đường dẫn trên chỉ là ví dụ — trỏ tới file `Godot_v4.8-stable_mono_win64.exe` trên máy bạn.)

## Điều khiển

| Phím | Tác dụng |
|---|---|
| `W` `A` `S` `D` hoặc mũi tên | Đi 4 hướng (đi chéo không nhanh hơn) |
| `Space` hoặc chuột trái | Chém theo hướng đang quay (hồi chiêu 0.35s) |
| Bước vào cầu thang | Xuống hầm / lên lại tầng 1 |

## Có gì trong game

- **Màn hình bắt đầu**: nút "BẮT ĐẦU CHƠI" (và "Thoát"), bấm bằng chuột hoặc Enter/Space.
- **2 tầng**: `Tầng 1 — sảnh dungeon` (6 quái) và `Tầng hầm — nơi nhiều quái` (10 quái, tối hơn).
  Cầu thang đổi tầng có hiệu ứng mờ dần.
- **5 loại quái** (dùng sprite trong pack Kenney Tiny Dungeon):

  | Loại | Tile | Máu | Tốc độ | Sát thương khi chạm |
  |---|---|---|---|---|
  | slime_green | `tile_0108` | 50 | 30 | 8 |
  | slime_red | `tile_0115` | 75 | 36 | 10 |
  | slime_blue | `tile_0116` | 75 | 32 | 10 |
  | ghost (ma) | `tile_0121` | 60 | 44 | 12 |
  | skeleton | `tile_0109` | 100 | 24 | 15 |

- **Quái biết nghĩ**: đi lang thang quanh chỗ đứng; người chơi lại gần (<95px) thì đuổi theo;
  chạm vào gây sát thương (0.7s một lần); chết thì biến mất và hồi sinh sau 8 giây.
- **Chém**: vệt chém hình cung hiện theo hướng quay, sát thương 25, trúng tất cả quái trong vùng.
  Quái trúng đòn bị nháy trắng và bị đẩy lùi.
- **Thanh máu theo camera**: HUD cố định trên màn hình (góc trên trái) — thanh máu người chơi
  100 máu, số quái đã hạ, tên tầng, dòng hướng dẫn. Mỗi con quái có thanh máu nhỏ ngay trên đầu.
  Hết máu → hiện "BẠN ĐÃ GỤC", hồi sinh sau 2 giây tại chỗ xuất phát.
- **Âm thanh hiệu ứng**: bước chân, chém (`knifeSlice`), trúng đòn, quái chết, người chơi bị thương,
  bấm nút, tiếng cầu thang — tất cả từ pack CC0 của Kenney.

## Cấu trúc

```
project.godot          # scene chính (StartMenu), autoload, input WASD/mũi tên + attack
scenes/
├── StartMenu.tscn     # màn hình bắt đầu
├── Main.tscn          # Tầng 1: nền, 4 tường, 6 quái, cầu thang xuống, player, camera, HUD
├── Level2.tscn        # Tầng hầm: nền tối, 10 quái, cầu thang lên, player, camera, HUD
├── Player.tscn        # CharacterBody2D + Sprite2D 16x16 + collision 10x8 ở chân
├── Monster.tscn       # CharacterBody2D + sprite đổi theo loại + thanh máu
├── Slash.tscn         # Area2D vệt chém (hitbox hình tròn 13px cách 22px về phía trước)
├── Stairs.tscn        # Area2D cầu thang (đổi scene khi người chơi bước vào)
└── HUD.tscn           # CanvasLayer: thanh máu, tên tầng, hướng dẫn, màn hình game over
scripts/
├── GameState.gd       # autoload: máu người chơi, số quái đã hạ, chuyển scene + fade
├── Sfx.gd             # autoload: pool 12 AudioStreamPlayer, Sfx.play("slash")...
├── Player.gd          # di chuyển, chém, bất tử 0.8s sau khi trúng đòn, chết/hồi sinh
├── Monster.gd         # AI lang thang/đuổi theo, gây sát thương, chết/hồi sinh
├── Slash.gd           # vệt chém + gây sát thương
├── Stairs.gd          # cầu thang xuống/lên
├── HealthBar.gd       # thanh máu vẽ bằng code (dùng cho cả HUD và quái)
├── HUD.gd             # HUD theo camera
└── StartMenu.gd       # nút bắt đầu
assets/
├── tiny_dungeon/      # Kenney Tiny Dungeon (CC0) - 132 tile 16x16
├── audio/sfx/         # 10 file âm thanh Kenney (CC0)
└── generated/         # ảnh sinh từ tile: map_room.png, map_cellar.png, stairs_*.png, slash.png
docs/screenshots/      # ảnh chụp khi kiểm thử
```

## Asset & bản quyền

- **Kenney Tiny Dungeon** (CC0) — https://kenney.nl/assets/tiny-dungeon
- **Kenney RPG Audio / Interface Sounds / Impact Sounds** (CC0) — https://kenney.nl/assets
- CC0 nghĩa là miễn phí cả cho mục đích thương mại, không cần ghi nguồn (nhưng nên ghi).

Các ảnh trong `assets/generated/` do tôi sinh ra từ chính các tile của pack (sàn đá `tile_0018`,
tường gạch `tile_0012`) bằng cách ghép ảnh, nên chỉ dùng asset của Kenney.

## Ghi chú kỹ thuật

- Cửa sổ 1152x648, map 960x640 (60x40 ô 16px), camera zoom **4x**, giới hạn camera 0..960 / 0..640.
- Nền map là **ảnh ghép sẵn** (không dùng `texture_repeat`) vì renderer **GL Compatibility**
  lặp texture không ổn định — cách này chạy chắc chắn trên mọi máy.
- `rendering/textures/canvas_textures/default_texture_filter = 0` (Nearest) + `texture_filter = 1`
  trên sprite để pixel sắc nét ở 4x.
- Va chạm: tường là `StaticBody2D`; quái và người chơi là `CharacterBody2D` (motion_mode Floating).
  Quái nằm trong group `monsters`, người chơi trong group `player` (vệt chém chỉ gây sát thương cho
  group `monsters`).
- Vị trí xuất hiện sau khi đổi tầng lấy từ các `Marker2D` trong node `Spawns` (`SpawnStart`,
  `SpawnStairsUp`, `SpawnStairsDown`) qua `GameState.next_spawn`.

## Đã kiểm thử (chạy thật, không phải chỉ đọc code)

Chạy tự động toàn bộ luồng menu → bấm nút → chơi → chém → xuống hầm, kết quả:

| Kiểm tra | Kết quả |
|---|---|
| Bấm nút "BẮT ĐẦU CHƠI" | chuyển sang `Main` ✓ |
| Di chuyển phải / lên 0.5s | 480 → 531.7 (dx=51.7), 320 → 268.3 (dy=-51.7) ✓ |
| Chém 1 nhát vào slime | 50 → 25 máu ✓ |
| Chém nhát thứ 2 | slime chết, ẩn sprite, `kills` 0 → 1 ✓ |
| Quái chạm người chơi | máu 100 → 92 ✓ |
| HUD | "MÁU 92 / 100", "Đã hạ được: 1 quái" ✓ |
| Bước vào cầu thang | chuyển sang `Level2`, xuất hiện đúng marker (146,146) ✓ |
| Quái trong hầm | 10 con; chém bộ xương: 100 → 75 máu ✓ |
| Ma (Ghost) | tự di chuyển khi lang thang ✓ |
| Âm thanh | 8 loại, 10 file nạp thành công, pool 12 player ✓ |
| Log khi chạy | không có error/warning ✓ |

## Hạn chế đã biết

- Nhân vật và quái chỉ có **1 frame tĩnh** (pack Kenney Tiny Dungeon không có animation 4 hướng),
  nên chỉ lật ngang khi đi trái/phải và nhún nhẹ khi bước — chưa có animation chạy/chém thật.
- Map là ảnh tĩnh, chưa dùng `TileMapLayer` nên sửa map phải sinh lại ảnh trong `assets/generated/`.
