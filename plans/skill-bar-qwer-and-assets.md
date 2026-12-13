# Kế hoạch (Claude): hoàn thiện game 2D — Asset Store + Skill Bar QWER

> Nguồn: claude.ai (Sonnet 5.5), chat "Kế hoạch thanh kỹ năng QWER cho game Godot".
> Executor: OpenCode. Đã đối chiếu thực tế repo trước khi thực thi.

## 1) Goal
Thêm sprite + VFX miễn phí (ghi license) vào game, thêm Skill Bar QWER ở góc dưới-phải HUD (icon + cooldown, data-driven) tích hợp với Player, Slash, Monster, HUD. Sau đó: Level3 + Boss + Victory; pause/music/save; animation.

## Quy ước
- Mọi lệnh chạy từ `D:/gameda/buithanhdat-main`. `GODOT` = `D:/Godot_v4.8-stable_win64_console.exe`.
- Kiểm lỗi sau mỗi bước: `GODOT --headless --path . --quit-after 120 2>&1 | findstr /i "ERROR SCRIPT Parse"` → phải rỗng.
- Commit git sau mỗi bước.

## PHASE 0 — Chuẩn bị
- 0.1 Đọc `project.godot` [input], [rendering]; ghi lại phím move/attack, `default_texture_filter`.
- 0.2 Xử lý xung đột phím W (W là skill, không di chuyển). Chuyển di chuyển sang phím mũi tên (giữ được A/S/D nếu muốn). attack giữ nguyên (Space/chuột trái).
- 0.3 Thư mục: `assets/store/<pack>/`, `assets/frames/`, `assets/ui/skills/`, `assets/CREDITS.md`, `tools/`.

## PHASE 1 — Tải asset (ưu tiên 1)
- 1.1 Tìm trên Godot Asset Store (AssetLib editor hoặc https://store.godotengine.org). Từ khóa: pixel art character, dungeon 16x16, slash effect, hit effect, particles pixel. Chỉ nhận CC0/MIT/CC-BY.
- 1.2 Ứng viên (phải verify license thật):
  - Nhân vật/quái 16x16 có animation: 0x72 – DungeonTileset II (CC0) — hero, skelet, imp, big_demon (boss); chỉ trái/phải + flip_h.
  - VFX slash/impact: Kenney Particle Pack (CC0) — slash_*, spark_*, magic_*, fire_*.
  - Icon skill: dùng lại Kenney Tiny Dungeon (kiếm/giày/gậy/bình thuốc).
  - Mỗi pack: giải nén vào `assets/store/<pack>/` (giữ LICENSE), ghi `assets/CREDITS.md`, `GODOT --import`, import Nearest/Mipmaps off/Lossless.
- 1.3 `tools/build_frames.gd` sinh `SpriteFrames` (.tres) cho hero/skelet/ghost/big_demon.
- 1.4 Player: thêm AnimatedSprite2D `Anim` (+ `_update_anim()` run/idle/hit, flip_h).
- 1.5 Monster: thêm `Anim`, TYPES có khóa `frames`, run/idle, flash khi trúng.

## PHASE 2 — VFX tấn công
- 2.1 Slash: thay bằng AnimatedSprite2D `Fx` (slash frames), play + xoay theo `direction`, free khi xong; giữ logic damage.
- 2.2 `scenes/HitFx.tscn` + `scripts/HitFx.gd` (CPUParticles2D spark), Monster gọi khi take_damage.

## PHASE 3 — Skill Bar QWER (ưu tiên 2)
- 3.1 Input actions `skill_1..skill_4` = Q W E R trong `project.godot`.
- 3.2 `scripts/SkillDB.gd` (`class_name SkillDB`, `const SKILLS`): 
  | Slot | Phím | Tên | Effect | CD | Mô tả |
  |---|---|---|---|---|---|
  | 1 | Q | Xoáy Kiếm | spin | 4s | AoE ~40px, dmg 40, đẩy lùi |
  | 2 | W | Lướt Chém | dash | 5s | lướt 0.2s, bất tử, dmg 30 |
  | 3 | E | Hỏa Cầu | fireball | 6s | đạn speed 200, dmg 50, 1.5s |
  | 4 | R | Hồi Phục | heal | 15s | +40 HP + hiệu ứng |
- 3.3 Scene: `Fireball.tscn`+`Fireball.gd`, `SpinFx.tscn`+`SpinFx.gd`, `HealFx.tscn`, DashHitbox (Area2D con Player).
- 3.4 `GameState.gd`: `signal skill_used(slot,duration)`, `signal skills_reset`, `func heal(amount)`.
- 3.5 Player: `skill_cd`, `_process` giảm cd, `_try_skill(slot)`, đọc input skill_1..4, `_skill_spin/_dash/_fireball/_heal`, Sfx, reset khi respawn.
- 3.6 HUD: `SkillBar.tscn`, `SkillSlot.tscn`, `SkillBar.gd`, `SkillSlot.gd`; Control bottom-right → HBox 4 slot (icon + cooldown pie + key label + cd label); chèn vào `HUD.tscn` để Main & Level2 đều có.
- 3.7 Icon: `assets/ui/skills/skill_1..4.png` (hoặc AtlasTexture Tiny Dungeon).

## PHASE 4 — Kiểm thử
- 4.1 `tools/smoke_test.gd` (headless, giả lập QWER, assert cd>0, exit 0).
- 4.2 MCP: chạy Main.tscn, chụp screenshot (đứng, đánh, Q, E, R); sang Level2 kiểm SkillBar.

## PHASE 5 (sau) — Level3 + Boss + Victory
Level3.tscn (copy cấu trúc Level2), Boss.gd (HP 600, 2 phase, telegraph), StairsDown Level2→Level3, GameState.boss_defeated, Victory.tscn.

## PHASE 6 (sau) — Pause / Music / Save
Pause (Esc, PROCESS_MODE_ALWAYS), play_music + bus Music, save user://save.json + nút Tiếp tục.

## PHASE 7 (sau) — Animation
Animation chết/hồi sinh, screen shake, damage number, hiệu ứng cầu thang; cân bằng.

## 3) Rủi ro
- Xung đột phím W (bắt buộc đổi di chuyển).
- Danh sách asset store chưa verify license → executor phải kiểm tra.
- Kenney Particle Pack texture lớn → scale nhỏ.
- Cooldown reset khi đổi level (Player tạo mới) — có thể lưu vào GameState.
- Dùng CPUParticles2D (GL Compatibility) thay GPUParticles2D.

## 4) Done when
- `--import` và `--quit-after` không có ERROR/Parse.
- Smoke test exit 0.
- Q/W/E/R kích hoạt đúng 4 chiêu + cooldown pie + số giây; bấm lại khi đang hồi thì không kích hoạt.
- SkillBar 4 ô góc dưới-phải ở cả Main và Level2, không đè HUD.
- Nhân vật/quái có animation; Slash/HitFx dùng VFX mới.
- `assets/CREDITS.md` đủ license/nguồn; ≥3 screenshot.