# Animation nhân vật (pack Snoblin — CC0)

Thư mục này chứa các `SpriteFrames` sinh tự động từ sheet gốc của pack
**Top-Down Prototype Character** (Snoblin, CC0 1.0).

## Bố cục sheet gốc

`assets/sprites/prototype_character*.png` — **128×384 px**, gồm **12 hàng × 4 cột** ô **32×32**,
mỗi ô chứa sprite **16×16** đặt ở giữa (lệch vào `8,8`).

| Hàng | Nhóm | Số khung |
|---|---|---|
| 0–2 | Idle (đứng yên) | 2 |
| 3–5 | Walk (đi) | 4 |
| 6–8 | Hurt (trúng đòn, nhấp trắng) | 2 |
| 9–11 | Death (chết) | 3 |

Trong mỗi nhóm, 3 hàng theo thứ tự hướng: **0 = down (nhìn xuống)**, **1 = side (nhìn nghiêng,
lật hình khi đi sang trái)**, **2 = up (nhìn lên)**.

Sheet không có file mô tả bố cục, nên bố cục trên được suy ra bằng cách phân tích điểm ảnh
(mật độ pixel theo hàng/cột, độ lệch đối xứng để tìm hướng "nghiêng", và dò mắt để phân biệt
"xuống" với "lên").

## File có sẵn

| File | Dùng cho | Sheet gốc |
|---|---|---|
| `hero.tres` | Người chơi (`scenes/Player.tscn`) | `prototype_character_blue.png` |
| `grunt.tres` | Dự phòng cho quái/boss dạng người | `prototype_character_red.png` |

Mỗi file có 12 animation: `idle_down`, `idle_side`, `idle_up`, `walk_*`, `hurt_*`, `death_*`.
`death_*` không lặp; các nhóm khác lặp.

## Sinh lại

```powershell
<duong-dan-toi-godot>/Godot_v4.8-stable_win64.exe --headless --path . res://tools/build_char_anim.tscn
```

Script `tools/build_char_anim.gd` sẽ in báo cáo bố cục (số khung, độ lệch đối xứng) rồi ghi đè
`hero.tres` và `grunt.tres`. Muốn dùng bản màu gốc (không xanh/không đỏ), sửa bảng `SHEETS`
trong script thành `prototype_character.png`.
