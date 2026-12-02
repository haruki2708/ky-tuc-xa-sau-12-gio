# T-277 — R2: tầng 4 theo ảnh GPT (hành lang, nhà vệ sinh chung, phòng 401–406 và 408)
- Lane: **B** (D-206: từ 03/12/2026 lane B là **Antigravity CLI `agy`**, không còn Claude) | Trạng thái: **lượt 1 xong, integrator duyệt đạt 03/12** (commit `3493033a`, `277f554d`); lượt 2: `lane-b.md` mục 1x | Workspace `D:\GAME_WORK\lane-b2`. Chủ dự án tự dán prompt (`docs/handoff/lane-b.md` mục 1w).
- **Model:** `gemini-4-neon-xhigh`. Lượt sửa máy móc (đổi số, chụp lại) hoặc khi hết hạn mức: `gemini-4-neon-high`.
- Nhánh: `lane-b/T-277-map-look-r2-floor4` từ `origin/main`.
- Quyết định nền:
  - **D-200:** 208 ảnh GPT là đích.
  - **D-202:** thông số chung đã duyệt ở [`MAP_LOOK_PARAMS.md`](../design/MAP_LOOK_PARAMS.md). **Đọc hết trước khi làm.**
  - **D-203:** integrator duyệt từng lượt theo ảnh GPT, chủ dự án không phải chọn phương án.
  - **D-205:** R1 (phòng 407) xong, merge `157c608a`. **Xem nó làm mẫu**: `game/scenes/levels/room407/room407_look.gd`, thẻ [T-274](T-274-map-look-r1-room407.md).
  - Không đo FPS (D-179, D-202). Không bot. Không tạo mẫu Tripo mới. Không dùng ảnh AI làm texture.

## 1. Đích

35 ảnh, chương 1:
- `build/graphics/anh_gpt/02_tang_4_hanh_lang/` (13 ảnh),
- `03_tang_4_nha_ve_sinh/` (7),
- `04_tang_4_cac_phong_khac/` (15).

Cùng tên trong `anh_hien_trang/` (game hiện nay) và `anh_r0/` (đồ hoạ mới R0) để so.

Việc đã biết (integrator ghi từ ảnh R0, lane B kiểm lại ở bước 1):
1. **Phòng 401–405 sáng chỉ vì đèn hành lang lọt qua tường.** `MapLook.tune_light` kéo tầm đèn không bóng lên 1,6 lần và chỉ chặn ở phòng 407 (`ROOM407_INSIDE`). Phòng 406 và 408 gần như đen (đèn hành lang gần chúng có bóng đổ nên không lọt).
2. Mỗi phòng cần ánh sáng riêng giống ảnh GPT (đèn không bóng, tầm ngắn, nằm trong phòng), và đèn hành lang không được lọt vào.
3. Nhà vệ sinh chung: gạch chưa xanh ngọc như ảnh; quanh đèn tuýp còn hơi loá.
4. Hành lang: so tường, sàn, bàn trực, đồ phơi, cửa thoát hiểm với ảnh.

## 2. Luật

- **Mọi thay đổi nằm sau công tắc `-- --look=1`** (`MapLook.is_on()`). Tắt công tắc thì tầng 4 phải như main.
- Làm theo mẫu R1: gom code vào một file mới, ví dụ `game/scenes/levels/floor4/floor4_look.gd`, chỉ gọi khi `MapLook.is_on()`. Script của tầng 4 chỉ thêm vài dòng gọi file đó.
- **Không đụng:**
  - phòng 407 (R1 xong) và mọi thứ dưới `Room407`;
  - 4 đèn hành lang có bóng đổ gần phòng 407 (D-104) và đèn bù `MapLookEastFill` (D-202, cách sửa A);
  - đèn pin (D-133, `MapLook.TORCH`).
- **Không thêm đèn có bóng đổ, không tăng `light_size`** (luật 1 của bảng thông số).
- **Lớp hiển thị đã dùng:** lớp 11 (`1 << 10`, trăng chiếu phông nền chương 1–2) và lớp 12 (`1 << 11`, ban công phòng 407). Cần lớp riêng thì dùng lớp 13 trở lên, ghi vào Handoff.
- Tầng 4 ở chương 3–4 ("Dawn" lọt vào trong nhà) là việc của R3, **không làm ở đây**.
- Dùng lại vật liệu, mesh đã có. Texture mới từ 512 px trở lên phải nén VRAM (chép khối `[params]` từ file `.import` cạnh đó).

### `map_look.gd` (file chung của integrator)

Chỉ được sửa đúng một chỗ: **phần chặn tầm đèn trong `tune_light`** (`ROOM407_INSIDE`, `ROOM407_MARGIN`, `_room407`). Được đổi nó thành một danh sách hộp phòng (407 và các phòng 401–406, 408) để đèn hành lang không lọt vào phòng nào. **Phòng 407 phải giữ đúng như hiện nay.** Không đổi hằng số nào khác. Ghi rõ trong Handoff đã sửa gì và vì sao.

## 3. Được phép sửa

- `game/scenes/levels/floor4/` (script, scene của tầng 4), trừ `room_407.tscn`.
- Vật liệu, mesh, texture của tầng 4 trong `game/assets/models/graphics_pilot/floor4_*`, `game/assets/textures/graphics_pilot/floor4_*`.
- `game/rendering/map_look.gd`: chỉ phần nêu ở mục 2.
- Test mới `game/tests/levels/test_t277_*.gd`.
- `art_source/graphics_upgrade/map_look/r2/`.

Không sửa: director, UI, âm thanh, luật chơi, lời thoại, `game/scenes/main/`, `project.godot`, `room407_shell.gdshader`, `night_sky.gdshader`, `game/scenes/levels/room407/`, các khu khác.

## 4. Cách chụp và so ảnh (PowerShell, từ gốc `D:\GAME_WORK\lane-b2`)

Ảnh không nằm trong git. Chép từ bản của integrator trước:
```
foreach ($d in 'anh_gpt','anh_hien_trang','anh_r0') { foreach ($a in '02_tang_4_hanh_lang','03_tang_4_nha_ve_sinh','04_tang_4_cac_phong_khac') {
  New-Item -ItemType Directory -Force "build\graphics\$d" | Out-Null
  Copy-Item -Recurse -Force "D:\GAME_DEMO\build\graphics\$d\$a" "build\graphics\$d\" } }
```
Chụp (theo luật Lượt Godot, file khoá `D:\GAME_WORK\GODOT_DANG_CHAY.txt`):
```
New-Item -ItemType Directory -Force game\_probe_tmp | Out-Null
Copy-Item art_source\graphics_upgrade\realistic_map\atlas\capture_atlas.gd, art_source\graphics_upgrade\realistic_map\atlas\capture_atlas.tscn game\_probe_tmp\
& D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --path game res://_probe_tmp/capture_atlas.tscn -- --chapter=1 --only=02_tang_4_hanh_lang,03_tang_4_nha_ve_sinh,04_tang_4_cac_phong_khac --out=anh_r2 --look=1
Remove-Item -Recurse -Force game\_probe_tmp
```
- Bỏ `--look=1` và đổi `--out` để chụp với công tắc tắt.
- `--only` nhận tên khu hoặc mã góc (ví dụ `06_ban_truc`), cách nhau dấu phẩy.
- Ghép bảng ba cột *trước | sau | GPT*: `python -I art_source/graphics_upgrade/map_look/compare.py anh_r2 build/graphics/anh_r2/R2_hanh_lang.jpg 02_tang_4 --width=640`.
- Script chạy từ dòng lệnh phải `preload("res://rendering/map_look.gd")`; tên lớp `MapLook` chưa có khi chưa mở editor.

**So công tắc tắt:** chụp cùng góc trên `origin/main` và trên nhánh của bạn, công tắc tắt. Góc có quạt quay hoặc đèn nhấp nháy thì hai lần chụp **cùng một code** cũng lệch (R1 đo được tới 1,15/255). Vì vậy: chụp hai lần trên nhánh của bạn để biết mức nhiễu, rồi so với main. Lệch main không quá mức nhiễu là đạt.

## 5. Các bước

**Lượt 1 (rồi dừng):**
1. Khảo sát: chụp 35 góc với `--look=1`, ghép bảng ba cột, ghi bảng khác biệt từng ảnh (đạt, gần, lệch và lý do).
2. Làm mẫu một góc: `04_tang_4_cac_phong_khac/ch1_02_phong_401` (ánh sáng riêng của phòng, đèn hành lang không lọt vào).
3. **Dừng**, báo integrator kèm bảng ba cột của góc mẫu. Integrator duyệt theo ảnh GPT (D-203).

**Lượt 2:**
4. Làm đủ mục 1, điểm 1–4.
5. Chụp lại 35 góc (bật) và vài góc (tắt) theo mục 4. Ghép `build/graphics/anh_r2/R2_*.jpg`, tự chấm từng ảnh.
6. Kiểm bằng ảnh: hành lang khi cúp điện, đèn nhấp nháy, đèn pin.
7. Chạy test lọc (mục 6).

## 6. Test

- `test_t277_*`: công tắc tắt thì tầng 4 không đổi; bật thì có ánh sáng riêng từng phòng, không thêm đèn có bóng đổ, đèn hành lang không lọt vào phòng, phòng 407 như trước.
- Test cũ chạm tầng 4: `levels/test_floor4`, `levels/test_corridor_g5`, `levels/test_t255`, `levels/test_t256`, `levels/test_t258`, `levels/test_t274`, `levels/test_wide`.
- Lệnh: `pwsh tools/test.ps1 -Filter <tên>`. Mỗi bộ lọc chạy trực tiếp, dưới 10 phút. Xong thì `git checkout -- game/default_bus_layout.tres` (test luôn làm đổi file này).
- **Không chạy full test và check**: integrator chạy khi merge.

## 7. Những điều đã biết trên máy này

- Máy ít RAM. Lỗi `Parameter "mem" is null`, `got 0 bytes`, `Failed decoding WebP image` khi nạp texture là **thiếu bộ nhớ**, không phải lỗi code. Còn dưới khoảng 2,5 GB RAM trống hoặc gặp các lỗi này thì dừng, báo lại; không chạy lặp.
- Chờ file khoá Godot quá 10 phút thì commit, push, báo lại; không ngồi chờ mãi.
- Không tắt tiến trình Godot của người khác.

## Checklist
- [ ] Lượt 1: khảo sát 35 góc, bảng khác biệt, góc mẫu 401, dừng chờ integrator
- [ ] Lượt 2: đủ mục 1, chụp lại (bật và tắt), kiểm trạng thái đèn, test lọc

## Handoff
(lane B điền)
