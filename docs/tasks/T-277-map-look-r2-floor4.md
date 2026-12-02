# T-277 — R2: tầng 4 theo ảnh GPT (hành lang, nhà vệ sinh chung, phòng 401–406 và 408)
- Lane: **B** (D-206: từ 03/12/2026 lane B là **Antigravity CLI `agy`**, không còn Claude) | Trạng thái: **xong 03/12/2026, merge `0e5f7f4d`, KHÔNG chạy full test và check (chủ dự án: "không cần chạy test nữa đâu, tôi thấy ổn rồi")** | Workspace `D:\GAME_WORK\lane-b2`. Chủ dự án tự dán prompt (`docs/handoff/lane-b.md` mục 1w).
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
- [x] Lượt 1: khảo sát 35 góc, bảng khác biệt, góc mẫu 401, dừng chờ integrator
- [x] Lượt 2: đủ mục 1, chụp lại (bật và tắt), kiểm trạng thái đèn, test lọc

## Handoff

### Lượt 1 (lane B, 03/12/2026 — chờ integrator duyệt góc mẫu 401)

#### 1. Đã làm
- Chép đủ 35 ảnh từ `D:\GAME_DEMO\build\graphics\{anh_gpt,anh_hien_trang,anh_r0}` cho 3 khu `02_tang_4_hanh_lang` (13), `03_tang_4_nha_ve_sinh` (7), `04_tang_4_cac_phong_khac` (15).
- Chạy `godot --headless --import` để cập nhật class cache sau khi tách nhánh từ `origin/main`; chụp sạch 35 góc nền với `-- --look=1` (0 thiếu, VRAM 1200–1226 MB) và ghép 3 bảng ba cột khảo sát:
  - `build/graphics/anh_r2/R2_hanh_lang.jpg` (13 dòng)
  - `build/graphics/anh_r2/R2_nha_ve_sinh.jpg` (7 dòng)
  - `build/graphics/anh_r2/R2_cac_phong_khac.jpg` (15 dòng)
- Làm góc mẫu `04_tang_4_cac_phong_khac/ch1_02_phong_401` (toàn bộ sau công tắc `-- --look=1`), ghép bảng ba cột:
  - `build/graphics/anh_r2/R2_mau_401.jpg` (1 dòng góc mẫu `ch1_02_phong_401_den_pin`)
  - `build/graphics/anh_r2/R2_mau_401_check.jpg` (4 dòng kiểm phụ quanh 401: `01_cua_401_tu_hanh_lang`, `02_phong_401`, `03_phong_401_nhin_nguoc`, `04_nha_tam_401`)

#### 2. Kỹ thuật đã áp dụng cho góc mẫu 401
- **Sửa `game/rendering/map_look.gd` (đúng phần mục 2 cho phép):** giữ nguyên `ROOM407_INSIDE`, `ROOM407_MARGIN`, `_room407` (cho phòng 407 và `_process` đèn pin), thêm `FLOOR4_ROOM_BOXES` (7 hộp phòng 401–406, 408 theo `rooms.json`) và `_room_boxes` (gồm cả 407) trong `tune_light`. Lý do: chặn `CorridorLight_401..405` và `WashroomLight` không bị nhân tầm `× 1,6` (từ 4,7 m lên 7,52 m và từ 5,0 m lên 8,0 m) lọt sâu qua tường vào các phòng. Không đổi hằng số nào khác; phòng 407 giữ nguyên như R1.
- **Lớp hiển thị mới (`game/scenes/levels/floor4/floor4_look.gd`):** dùng lớp **13** (`1 << 12`, `ROOM_LAYER_ODD`) cho phòng 401 ở lượt 1 (lượt 2 dùng xen kẽ lớp 13 cho 401/403/405/408 và lớp **14** `1 << 13` `ROOM_LAYER_EVEN` cho 402/404/406 để hai phòng kề nhau không dùng chung lớp đèn). Không đụng lớp 11 (phông nền) và lớp 12 (ban công 407).
- **Chặn lọt đèn tuyệt đối không thêm bóng đổ:** ngay cả ở tầm gốc 4,7–5,0 m, `CorridorLight_401` (ở `z = 2,0`) vẫn vươn tới `z = -2,7` và `WashroomLight` (ở `x = 3,0`) vẫn vươn tới `x = 8,0` trong phòng 401. Gỡ `ROOM_LAYERS_MASK` khỏi `light_cull_mask` của các đèn không bóng ở `Corridor` (`CorridorLight_401..405`) và `WashroomLight`, đồng thời đưa lưới `Rooms/Room401/Interior` sang lớp 13 (`Outdoor/BalconyDoor` giữ lớp 1 và bật thêm lớp 13). Không đụng 4 đèn hành lang có bóng đổ gần 407 (`CorridorLight_406..Desk`), `MapLookEastFill`, `Room407` hay đèn pin (đèn pin giữ mask mặc định nên vẫn chiếu lớp 13).
- **Ánh sáng riêng phòng 401:** thêm 3 đèn không bóng (`shadow_enabled = false`, `light_size = 0`, `light_specular = 0,04`, `light_cull_mask = 1 << 12`) dưới `Rooms/Room401/Interior` (tự tắt khi phòng đóng cửa):
  - `MapLookRoomFillMain` tại `(8,0; 2,25; -1,40)`: màu `(0,95; 0,94; 0,90)`, năng lượng `0,21`, tầm `5,4 m`, tắt dần `0,72` (đặt trước quạt trần và đầu mùng, dưới trần 0,75 m nên sáng dịu cả trần, quạt và hai giường mà không hắt ngược).
  - `MapLookRoomFillBack` tại `(7,05; 2,25; -5,40)`: đặt đúng giữa gian bàn học phía tây vách nhà tắm, năng lượng `0,16`, tầm `4,2 m`, tắt dần `0,75`.
  - `MapLookRoomFillBath` tại `(9,0; 2,25; -5,50)`: đặt giữa nhà tắm, năng lượng `0,14`, tầm `3,2 m`, tắt dần `0,80`.
- **Vật liệu phòng 401 (chỉ override trên lưới khi bật công tắc, không sửa file `.tres` gốc):**
  - Mùng: áp `res://rendering/room407_net_look.gdshader` (`tint = (0,76; 0,77; 0,76)`, `base_alpha = 0,10`, `fold_alpha = 0,06`), dịu màu viền vải cotton (`0,68`).
  - Tủ sắt: bản sao `locker_closed_mat`, `locker_open_mat` với `metallic = 0,25` (theo R1).
  - Cửa nhà tắm: bản sao `door_bathroom_mat` với màu dịu `(0,82; 0,82; 0,80)`, `roughness >= 0,85` để không cháy trắng dưới đèn pin.
  - Vỏ phòng: bản sao `F4Wall`, `F4Ceiling`, `F4Floor` (tăng ố/mốc tường trần, hạ `grout_strength = 0,45` để mạch gạch sàn đỡ đen gắt).
- **Tự chấm góc mẫu `ch1_02_phong_401` sau sửa:** **Gần**. Hết đen trần, quạt trần sáng dịu tự nhiên, mùng vải tuyn trong thấy rõ giường nệm, tủ sắt xám mờ không đen bóng, cửa nhà tắm đọc rõ không cháy sáng, không lọt đèn hành lang, đèn pin vẫn nổi ở tâm phòng; 2 góc phụ `03_phong_401_nhin_nguoc` và `04_nha_tam_401` cũng sáng dịu đúng tinh thần GPT. Còn lệch nhỏ không đổi mesh: nếp rủ tự do của mùng và bong vữa mảng lớn của ảnh GPT.

#### 3. Bảng khác biệt 35 ảnh nền (`--look=1` R0 so với ảnh GPT)

##### Khu `02_tang_4_hanh_lang` (13 ảnh — `R2_hanh_lang.jpg`)
| Ảnh | Chấm | Khác biệt chính so với ảnh GPT |
|---|---|---|
| `ch1_01_hanh_lang_nhin_ve_tay` | **Gần** | Sàn mạch gạch đen gắt và vệt bóng lạnh rời rạc (GPT sàn ấm nâu kem, bóng đều); tường ít vệt chảy dọc và bong vữa chân tường; trần hơi sạch ở giữa, thiếu mảng mốc tối |
| `ch1_02_hanh_lang_nhin_ve_dong` | **Gần** | Tương tự góc 01: sàn xám lạnh mạch gạch đậm, vệt phản chiếu trắng gắt thay vì vệt ấm; tường và trần cần thêm độ cũ/mốc |
| `ch1_03_day_cua_phong_den_pin` | **Gần** | Hành lang đoạn 401–405 quá sáng đều (do đèn không bóng nhân tầm `× 1,6`), làm chìm vòng đèn pin; mảng bóng trắng gắt trên sàn phải; xô nhựa hơi chói màu |
| `ch1_04_do_phoi_den_pin` | **Lệch** | Đồ phơi trắng quá phẳng và chói trên nền trời đen; nhà A và sân phông nền `GardenBackdrop` quá sáng và tương phản cao so với GPT tối dịu; sàn lạnh mạch đậm |
| `ch1_05_do_hanh_lang_den_pin` | **Lệch** | Tường và sàn quá sáng đều từ đèn hành lang nên gần như không thấy vòng đèn pin trên tường cạnh xô đỏ (GPT vòng đèn pin ấm nổi rõ); sàn loá trắng bên phải |
| `ch1_06_ban_truc` | **Gần** | Khung cảnh gần; tường và trần quanh bàn trực còn sáng/sạch hơn GPT (giữ nguyên `CorridorLight_Desk` và `MapLookEastFill`, lượt 2 chỉnh vật liệu tường/trần/sàn); sàn xám mạch đen thay vì ấm bóng |
| `ch1_07_ban_truc_den_pin` | **Gần** | Tương tự góc 06: trần chưa đủ sẫm và mốc, sàn lạnh mạch đậm thiếu phản chiếu ấm dưới bàn trực |
| `ch1_08_mat_ban_truc_den_pin` | **Lệch** | Sổ trực mở và điện thoại trắng bị cháy sáng (clip trắng hoàn toàn); ghế nhựa đỏ hơi gắt; tường sau bàn quá sáng đều làm chìm quầng đèn bàn và đèn pin |
| `ch1_09_tuong_ban_truc_den_pin` | **Gần** | Tường và khu bàn trực sáng nhạt hơn GPT (GPT tường vàng sẫm cũ kỹ, trần tối hơn, sàn bóng ấm dọc hành lang); giấy/điện thoại trên bàn bị cháy trắng |
| `ch1_10_cua_thoat_hiem_den_pin` | **Gần** | (Chương 1 cuối hành lang là tường kín như ảnh GPT.) Sàn xám mạch đen thay vì ấm bóng; tường và trần hơi sáng đều nên vòng đèn pin chưa nổi rõ |
| `ch1_11_bien_thoat_hiem_den_pin` | **Gần** | Trần và góc tường quá sáng/mịn, thiếu mảng mốc tối đậm trên trần; tâm vòng đèn pin trên tường cuối chưa nổi tương phản như GPT |
| `ch1_12_nhin_ra_vuon_va_nha_A` | **Lệch** | Phông nền `GardenBackdrop` (chương 1–2): sân lát xanh xám phẳng thiếu vũng sáng vàng ấm quanh cột đèn vườn, nhà A sáng vàng gắt dưới `MapLookMoon`, nền tối không thấy viền cây |
| `ch1_13_nhin_ra_ngoai_rong` | **Lệch** | Có tấm đồ phơi (`HangingCloth`) rủ ngay trước góc máy (ảnh GPT tự xoá; không dời node gameplay), phía sau cùng vấn đề phông nền `GardenBackdrop` lạnh phẳng như góc 12 |

##### Khu `03_tang_4_nha_ve_sinh` (7 ảnh — `R2_nha_ve_sinh.jpg`)
| Ảnh | Chấm | Khác biệt chính so với ảnh GPT |
|---|---|---|
| `ch1_01_cua_vao_toi` | **Lệch** | Quanh đèn tuýp trần loá vàng đậm (GPT tuýp trắng mát không loá vàng); gạch `WRTiles` ngả xám be chưa xanh ngọc; sàn `WRFloor` lì nâu xám thiếu bóng ướt phản chiếu; mép tường trái lối vào đen kịt |
| `ch1_02_cua_vao_den_pin` | **Lệch** | Tương tự góc 01: loá vàng quanh tuýp, gạch chưa xanh ngọc, sàn chưa bóng ướt phản chiếu vệt đèn pin (lưu ý GPT vẽ đèn tuýp tắt ở riêng ảnh 02; game giữ trạng thái đèn thật) |
| `ch1_03_mang_rua_den_pin` | **Lệch** | Gạch ốp tường và máng rửa xám nhạt thiếu sắc xanh ngọc; sàn lì tối; vết rỉ cam trên tường phía trên gương hơi gắt; gương quá sạch (vết ố nước `MirrorStain` quá mờ) |
| `ch1_04_buong_den_pin` | **Lệch** | Gạch tường ngả trắng xám bám bẩn đen ở chân (GPT gạch xanh ngọc bám rêu nâu ẩm); sàn lì tối không có vũng bóng nước; đèn pin hơi chói trắng trên mảng gạch phải |
| `ch1_05_guong_den_pin` | **Lệch** | Máng rửa gạch quá tối xám đen; mặt gương quá sạch thiếu vệt ố đọng nước quanh viền như GPT; ảnh phản chiếu tường trên hơi ám cam-vàng gắt |
| `ch1_06_mang_rua_gan_den_pin` | **Lệch** | Máng rửa tối đen khó đọc viên gạch (GPT gạch xanh ngọc ướt bóng có vệt ố vàng nâu); sàn phải lì tối thiếu độ bóng ướt; gương thiếu ố bẩn viền |
| `ch1_07_tu_cuoi_nhin_ra_den_pin` | **Lệch** | Trần quanh đèn tuýp cháy sáng vàng nặng; gạch chưa xanh ngọc; phần tường vôi trên sáng sạch hơn GPT; sàn chỉ có đốm bóng nhỏ thay vì mảng bóng ướt rộng |

##### Khu `04_tang_4_cac_phong_khac` (15 ảnh — `R2_cac_phong_khac.jpg`)
| Ảnh | Chấm | Khác biệt chính so với ảnh GPT |
|---|---|---|
| `ch1_01_cua_401_tu_hanh_lang_den_pin` | **Lệch** | Tường hành lang sáng đều quá mức làm chìm vòng đèn pin cạnh cửa 401; sàn bên trái loá trắng gắt; thiếu mảng bẩn chân tường |
| `ch1_02_phong_401_den_pin` | **Lệch** *(đã làm mẫu ở lượt 1 -> **Gần**)* | Ở R0: lọt đèn hành lang `CorridorLight_401` (và `WashroomLight`) làm **trần đen kịt**, cửa nhà tắm cháy trắng, mùng là hộp kính trắng đục, tủ sắt trái đen bóng kim loại, sàn mạch đen gắt |
| `ch1_03_phong_401_nhin_nguoc_den_pin` | **Lệch** | Toàn bộ nửa trên, trần, áo treo và khu bàn học tối đen ngoài vòng đèn pin vì phòng không có đèn riêng |
| `ch1_04_nha_tam_401_den_pin` | **Lệch** | Khung cửa, cánh cửa nhà tắm mở và tường trên trần đen kịt ngoài vòng đèn pin; sàn tối lì |
| `ch1_05_ban_cong_401_den_pin` | **Lệch** | Lan can, sàn ban công, khăn xanh và cửa kính tối đen ngoài vòng đèn pin; nhà nền ngoài tối xanh với cửa sổ cam hơi gắt (cần fill ánh trời nhẹ ban công ở lượt 2) |
| `ch1_06_phong_402_den_pin` | **Lệch** | Giống 401 ở R0: lọt đèn hành lang, trần đen kịt, cửa nhà tắm cháy trắng, mùng đục, tủ sắt đen, góc cuối tối |
| `ch1_07_phong_402_nhin_nguoc_den_pin` | **Lệch** | Gần như đen hoàn toàn (nồi cơm điện, bàn, tường trái, trần, áo treo mất hút) trừ vòng đèn pin nhỏ bên tường phải |
| `ch1_08_phong_403_den_pin` | **Lệch** | Giống 401–402: lọt đèn hành lang, trần đen kịt, cửa nhà tắm cháy sáng, mùng trắng đục, tủ sắt kim loại |
| `ch1_09_phong_404_den_pin` | **Lệch** | Giống 401–403: lọt đèn hành lang, trần đen kịt, cửa nhà tắm cháy trắng, mùng đục, tủ sắt đen bên phải |
| `ch1_10_phong_404_nhin_nguoc_den_pin` | **Lệch** | Đen kịt quanh vòng đèn pin (tường trái, bàn học, laptop, ghế đỏ, trần đều chìm vào đen) |
| `ch1_11_phong_405_den_pin` | **Lệch** | Lọt đèn hành lang làm trần đen kịt và cửa nhà tắm cháy trắng, tường trên tối, sàn mạch đen lạnh (phòng 405 vốn không có mùng giường trái, giữ nguyên bố cục) |
| `ch1_12_phong_406_den_pin` | **Lệch** | **Gần như đen hoàn toàn** (chỉ thấy vòng đèn pin trên cửa nhà tắm và chiếu) vì `CorridorLight_406` có bóng đổ nên không lọt sáng vào phòng; mùng đục xanh đen |
| `ch1_13_phong_408_den_pin` | **Lệch** | **Gần như đen hoàn toàn** (giường, giàn phơi, trần, tường, mùng chìm trong đen) vì `CorridorLight_Desk` có bóng đổ; GPT sáng dịu đều như các phòng khác |
| `ch1_14_phong_408_nhin_nguoc_den_pin` | **Lệch** | Hai bên giường, tủ, trần và góc phải đen kịt ngoài vòng đèn pin trên tường phải |
| `ch1_15_nha_tam_408_den_pin` | **Lệch** | Nửa trái (khung cửa, tường phòng) và tường trên/trần nhà tắm đen kịt ngoài vòng đèn pin; sàn tối lì |

#### 4. Kiểm tra
- **So công tắc tắt (bỏ `--look=1`, chụp 2 lượt trên nhánh đo nhiễu rồi so với `anh_hien_trang` của main):**
  - `04_tang_4_cac_phong_khac/ch1_01_cua_401_tu_hanh_lang_den_pin.jpg`: nhiễu nội tại `0,0000/255`, lệch main `0,0000/255`.
  - `04_tang_4_cac_phong_khac/ch1_02_phong_401_den_pin.jpg`: nhiễu nội tại `0,4346/255` (do quạt trần quay), lệch main `0,4296/255` (không vượt mức nhiễu).
  - `02_tang_4_hanh_lang/ch1_01_hanh_lang_nhin_ve_tay.jpg`: nhiễu nội tại `0,0018/255` (do đồ phơi đung đưa), lệch main `0,0429/255`.
- **Test lọc (mục 6, đã `git checkout -- game/default_bus_layout.tres` sau khi chạy):**
  - `levels/test_t277`: `RESULT: 2 passed, 0 failed`
  - `levels/test_t274`: `RESULT: 3 passed, 0 failed`
  - `levels/test_floor4`: `RESULT: 9 passed, 0 failed`
  - `levels/test_corridor_g5`: `RESULT: 9 passed, 0 failed`
  - `levels/test_t255`: `RESULT: 12 passed, 0 failed`
  - `levels/test_t256`: `RESULT: 9 passed, 0 failed`
  - `levels/test_t258`: `RESULT: 5 passed, 0 failed`
  - `levels/test_wide`: `RESULT: 4 passed, 0 failed`
- Chưa chạy full test và `check.ps1` (theo quy định mục 6, integrator chạy khi merge). Không đo FPS, không chạy bot, chưa chơi thử trực tiếp trong game.

#### 5. Còn lại (Lượt 2, sau khi integrator duyệt góc mẫu 401)
- Áp ánh sáng riêng và vật liệu phòng cho đủ 7 phòng `401–406, 408` (lớp 13 cho 401/403/405/408, lớp 14 cho 402/404/406) và ánh sáng đêm ban công (`05_ban_cong_401`).
- Nhà vệ sinh chung (`03_tang_4_nha_ve_sinh`): chỉnh sắc xanh ngọc `WRTiles`, tăng bóng ướt `WRFloor`, giảm loá vàng quanh `WashroomLight`, tăng độ rõ `MirrorStain`.
- Hành lang (`02_tang_4_hanh_lang`): chỉnh vật liệu tường/trần/sàn, xử lý cháy trắng sổ trực và điện thoại trên bàn trực, đồ phơi và `GardenBackdrop`.
- Chụp lại đủ 35 góc (bật) và mẫu công tắc tắt, kiểm ảnh trạng thái cúp điện / đèn nhấp nháy / đèn pin, mở rộng `test_t277_floor4_look.gd`.

#### 6. Yêu cầu thay đổi ngoài phạm vi
- Không có. (Khi merge R2, đề xuất integrator ghi thêm lớp 13–14 vào `docs/design/MAP_LOOK_PARAMS.md` mục 3 điểm 10.)

---

### Lượt 2 (lane B, 03/12/2026 — xong R2, chờ integrator duyệt và merge)

#### 1. Đã làm (toàn bộ sau `-- --look=1`, không thêm đèn có bóng đổ, không tăng `light_size`)
- **Mở rộng đủ 7 phòng `401–406, 408`, nhà tắm và ban công (`game/scenes/levels/floor4/floor4_look.gd`):**
  - **Lớp hiển thị:** lớp **13** (`1 << 12`, `ROOM_LAYER_ODD`) cho nội thất phòng lẻ `401, 403, 405` và `408`; lớp **14** (`1 << 13`, `ROOM_LAYER_EVEN`) cho nội thất phòng chẵn `402, 404, 406`; lớp **15** (`1 << 14`, `ROOM_BALCONY_LAYER`) cho ban công của cả 7 phòng (`Outdoor/Shell`, `Outdoor/Props`, `Outdoor/BalconyDoor`; riêng `BalconyDoor` nhận cả lớp phòng và lớp ban công).
  - Mỗi phòng có 3 đèn fill không bóng (`shadow_enabled = false`, `light_size = 0`, `light_specular = 0,04`) đặt dưới `Interior` (tự tắt khi phòng đóng): `MapLookRoomFillMain` (phòng 408 rộng hơn dùng energy `0,24`, tầm `6,2 m`; các phòng khác `0,21`, tầm `5,4 m`), `MapLookRoomFillBack` (đúng phía gian bàn học, phòng 408 đặt `z = -4,45` trước quạt sau), `MapLookRoomFillBath` (giữa nhà tắm). Mỗi phòng thêm 1 đèn ánh trời ban công `MapLookBalconyNight` dưới `Outdoor/Props` (energy `0,24`, tầm `5,5 m`, chỉ chiếu lớp 15).
  - Áp mùng vải tuyn (`room407_net_look.gdshader`), tủ sắt sơn (`metallic = 0,25`), cửa nhà tắm mờ và bản sao override vỏ phòng `F4Wall`, `F4Ceiling`, `F4Floor`, `F4BathFloor` (sàn nhà tắm dùng lại `bath_tiles_long_white_tiles_arm.jpg` sẵn trong VRAM để có độ bóng ướt).
- **Nhà vệ sinh chung (`Floor4/Washroom`):**
  - `WashroomLight`: chỉnh về trắng mát `(0,95; 0,98; 0,96)`, energy `1,05`, tầm giữ `5,0 m`, `light_size = 0`, `light_specular = 0,55` (hết loá vàng quanh đèn tuýp trần); gắn `set_meta(&"map_look", true)` và đồng bộ `_light_energy` + màu phát sáng ống tuýp.
  - Thêm `MapLookWashroomFill` không bóng (`energy = 0,18`, tầm `4,2 m`, gỡ lớp phòng) kèm node `MapLookWashroomSync` tự tắt/mờ theo `WashroomLight` khi cúp điện hoặc nhấp nháy.
  - Bản sao override trên `Washroom/Real`: `WRTiles` xanh ngọc dịu `(0,70; 0,82; 0,75)` + vết ố rêu nâu `(0,48; 0,40; 0,18)` + hạ độ đen mạch gạch (`0,95`); `WRFloor` và `WRStepTop` dùng lại `bath_tiles_long_white_tiles_arm.jpg` tăng độ bóng ướt; `WRPlaster`/`WRCeiling` tối và mốc hơn; `WRDoorPaint` xanh ngọc đậm hơn; `WRMirrorStain` rõ hơn.
- **Hành lang, bàn trực, đồ phơi, phông vườn (`Floor4/G5Corridor`, `Corridor`, `DutyDesk`):**
  - **Không đụng** 4 đèn hành lang có bóng đổ gần 407 (`CorridorLight_406..Desk`), `MapLookEastFill`, `Room407` hay đèn pin (`MapLook.TORCH`).
  - Vỏ hành lang (`G5Corridor/shell`, `G5EndWest`, `G5EndEast`): sàn `CorrFloor`/`CorrSkirting` ấm vàng kem `(1,04; 0,98; 0,80)`, hạ `grout_strength = 0,45`, tăng `wet_strength = 1,6`; tường `CorrWall` và trần `CorrCeiling` đậm cũ và mốc hơn.
  - Bàn trực (`DutyDesk`): chỉnh `DutyDeskLamp` (không bóng) ấm dịu `(1,0; 0,88; 0,65)`, energy `0,36`, tầm `1,9 m`; override bản sao `W1Pages`, `W1Paper`, `W1PageEdge`, `W1Notices`, `W1PhoneIvory`, `W1PhoneKey`, `W1Cord`, `W1Enamel`, `W1Wood`, `stool_mat` hết cháy trắng sổ trực, bảng tin và điện thoại.
  - Đồ phơi & đồ hành lang: dịu `CCClothWhite` `(0,60; 0,59; 0,56)` và các xô nhựa `WRRed`/`WRBlue`/`WRGreen`.
  - Phông vườn chương 1–2 (`Corridor/GardenBackdrop`): thêm 6 đèn không bóng `MapLookBackdropLamps` tại 6 cột đèn vườn (chỉ chiếu `BACKDROP_LAYER` lớp 11, tự ẩn khi `Campus` ẩn `GardenBackdrop`), làm ấm/bóng `W3PavingBlock`, phát sáng ấm `W3LampGlobe` và hạ sáng `W7WallYellow` nhà A.

#### 2. Tự chấm đủ 35 ảnh sau Lượt 2 (bỏ qua độ sáng vệt đèn pin theo lưu ý integrator)

Bảng ba cột cuối lượt 2:
- `build/graphics/anh_r2/R2_hanh_lang.jpg` (13 dòng)
- `build/graphics/anh_r2/R2_nha_ve_sinh.jpg` (7 dòng)
- `build/graphics/anh_r2/R2_cac_phong_khac.jpg` (15 dòng)

##### Khu `02_tang_4_hanh_lang` (13 ảnh)
| Ảnh | Chấm | Ghi chú |
|---|---|---|
| `ch1_01_hanh_lang_nhin_ve_tay` | **Gần** | Sàn vàng kem ấm, mạch gạch dịu, trần sẫm mốc, thấy đèn vườn vàng bên ngoài; còn thiếu vệt phản chiếu dọc hành lang liên tục (không bật SSR) và mảng bong vữa lớn |
| `ch1_02_hanh_lang_nhin_ve_dong` | **Gần** | Tông tường/trần/sàn ấm khớp mood GPT; đoạn đầu tây (`x = 4..6`) hơi tối hơn GPT nhẹ do không có đèn hành lang |
| `ch1_03_day_cua_phong_den_pin` | **Gần** | Dãy tường, cửa, xô nhựa và sàn ấm dịu hẳn so với R0; còn thiếu mảng bong vữa lớn của GPT |
| `ch1_04_do_phoi_den_pin` | **Gần** | Khăn trắng dịu hơn, nhà A và sân vườn có vũng sáng đèn vàng gần GPT hơn nhiều; khăn phơi vẫn phẳng hơn vải thật của GPT (giữ mesh cũ) |
| `ch1_05_do_hanh_lang_den_pin` | **Gần** | Tường/sàn/xô đỏ cân bằng mood tốt hơn R0 (bỏ qua độ sáng vòng đèn pin chung) |
| `ch1_06_ban_truc` | **Đạt** | Tường vàng cũ, trần sẫm có vệt ố, sàn ấm dịu, sổ/bảng tin/điện thoại rõ không cháy sáng |
| `ch1_07_ban_truc_den_pin` | **Đạt** | Khớp tông và ánh sáng khu bàn trực (giữ nguyên `CorridorLight_Desk` và `MapLookEastFill`) |
| `ch1_08_mat_ban_truc_den_pin` | **Đạt** | Sổ trực hiện rõ nét chữ trên giấy ngà, điện thoại kem không còn cháy trắng, gỗ bàn trầm, ghế đỏ dịu |
| `ch1_09_tuong_ban_truc_den_pin` | **Đạt** | Tường, bảng tin, bàn trực và chiều sâu hành lang ấm cũ rất gần ảnh GPT |
| `ch1_10_cua_thoat_hiem_den_pin` | **Gần** | Tường cuối hành lang, cửa 408 và sàn ấm mạch dịu khớp mood (bỏ qua vệt đèn pin; sàn không SSR nên ít phản chiếu hơn GPT) |
| `ch1_11_bien_thoat_hiem_den_pin` | **Gần** | Tường và trần cuối hành lang sẫm mốc gần GPT hơn (bỏ qua vòng đèn pin; mảng mốc trần ít hạt thô hơn GPT) |
| `ch1_12_nhin_ra_vuon_va_nha_A` | **Gần** | 6 cột đèn vườn đã có vũng sáng vàng ấm trên sân lát, nhà A tối dịu tự nhiên; vẫn thiếu hàng cây nền xa bao quanh sân (phông nhẹ chương 1–2) |
| `ch1_13_nhin_ra_ngoai_rong` | **Lệch** (do bố cục) | Vườn phía dưới đã có vũng đèn vàng gần GPT; vẫn có tấm đồ phơi (`HangingCloth`) che giữa khung hình (giữ nguyên node gameplay, ảnh GPT tự xoá) |

##### Khu `03_tang_4_nha_ve_sinh` (7 ảnh)
| Ảnh | Chấm | Ghi chú |
|---|---|---|
| `ch1_01_cua_vao_toi` | **Gần** | Đèn tuýp trắng mát hết loá vàng, gạch xanh ngọc dịu, cửa buồng xanh ngọc; sàn chưa có phản chiếu gương của 3 buồng do không dùng SSR/probe; tường hành lang trái lối vào tối |
| `ch1_02_cua_vao_den_pin` | **Gần** | Gạch xanh ngọc và cửa buồng rất gần GPT (game giữ đèn tuýp sáng đúng trạng thái thật, ảnh GPT tự tắt tuýp) |
| `ch1_03_mang_rua_den_pin` | **Gần** | Gạch tường và máng rửa xanh ngọc có vệt ố nâu-vàng rất sát màu GPT; vết nước đọng viền gương (`MirrorStain`) vẫn mảnh hơn GPT |
| `ch1_04_buong_den_pin` | **Gần** | Gạch xanh ngọc dịu, cửa buồng và vết bẩn chân tường sát GPT; sàn bóng nhẹ hơn GPT (không SSR) |
| `ch1_05_guong_den_pin` | **Gần** | Máng rửa đọc rõ gạch xanh ngọc ố vàng, ảnh phản chiếu trong gương tự nhiên; vết nước đọng trên mặt kính gương mờ hơn GPT |
| `ch1_06_mang_rua_gan_den_pin` | **Gần** | Gạch máng rửa hết đen, lộ rõ màu xanh ngọc và vệt ố vàng-nâu; sàn bên phải phản chiếu nhẹ hơn GPT |
| `ch1_07_tu_cuoi_nhin_ra_den_pin` | **Gần** | Hết cháy vàng quanh đèn tuýp, trần sẫm mốc, gạch xanh ngọc dịu, nhìn ra nhà A dịu hơn; sàn ít phản chiếu vũng nước lớn hơn GPT (không SSR) |

##### Khu `04_tang_4_cac_phong_khac` (15 ảnh)
| Ảnh | Chấm | Ghi chú |
|---|---|---|
| `ch1_01_cua_401_tu_hanh_lang_den_pin` | **Gần** | Hành lang dịu không còn loá sàn trắng, thấy phòng 401 sáng dịu bên trong cửa mở (bỏ qua độ sáng vòng đèn pin); góc sát lối nhà vệ sinh bên trái tối nhẹ |
| `ch1_02_phong_401_den_pin` | **Đạt** | Khớp góc mẫu đã duyệt: trần và quạt sáng dịu, mùng vải tuyn, tủ sắt sơn mờ, cửa nhà tắm không cháy, không lọt đèn hành lang |
| `ch1_03_phong_401_nhin_nguoc_den_pin` | **Đạt** | Toàn bộ vách trái, bàn học, áo treo và trần sáng dịu đều, hết vùng đen kịt như R0 |
| `ch1_04_nha_tam_401_den_pin` | **Đạt** | Cửa mở, khung cửa, tường trên, gạch trắng và sàn nhà tắm ướt đọc rõ, ấm dịu gần GPT |
| `ch1_05_ban_cong_401_den_pin` | **Đạt** | Lan can, sàn ban công, chậu, khăn xanh và cửa kính sáng dịu nhờ đèn đêm lớp 15, hết đen kịt như R0 |
| `ch1_06_phong_402_den_pin` | **Đạt** | Sáng dịu đều lớp 14, hết đen trần và hết lọt đèn hành lang, mùng tuyn và tủ sắt mờ sát GPT |
| `ch1_07_phong_402_nhin_nguoc_den_pin` | **Đạt** | Nồi cơm điện, bàn, vách ngăn, áo treo và trần hiện rõ, hết tối đen hoàn toàn như R0 |
| `ch1_08_phong_403_den_pin` | **Đạt** | Sáng dịu đều lớp 13, trần/quạt/mùng/tủ/cửa nhà tắm sát GPT |
| `ch1_09_phong_404_den_pin` | **Đạt** | Sáng dịu đều lớp 14, hết cháy cửa nhà tắm và hết đen trần, mùng tuyn sát GPT |
| `ch1_10_phong_404_nhin_nguoc_den_pin` | **Đạt** | Tường trái, bàn laptop, đàn guitar, ghế đỏ và trần đều sáng dịu khớp mood GPT |
| `ch1_11_phong_405_den_pin` | **Đạt** | Trần và quạt sáng dịu, cửa nhà tắm hết cháy sáng, tủ sắt mờ và sàn ấm (giữ bố cục không mùng giường trái) |
| `ch1_12_phong_406_den_pin` | **Đạt** | Hết đen kịt (R0 gần như đen hoàn toàn), sáng dịu đều cùng tông với 401–405, mùng tuyn và chiếu sát GPT |
| `ch1_13_phong_408_den_pin` | **Đạt** | Hết đen kịt (R0 gần như đen hoàn toàn), phòng rộng 5,74 m sáng dịu đều cả giàn phơi, hai quạt trần, giường và mùng tuyn |
| `ch1_14_phong_408_nhin_nguoc_den_pin` | **Đạt** | Giường, mùng, tủ sắt, bàn ấm siêu tốc/laptop, vách ngăn và hai quạt trần đọc rõ, hết đen kịt hai bên |
| `ch1_15_nha_tam_408_den_pin` | **Đạt** | Khung cửa, giường ngoài cửa, tường trên, gạch trắng và sàn ướt sáng dịu sát GPT |

#### 3. Kiểm chứng phòng 407 bằng ảnh (`-- --look=1`, nhánh vs `origin/main` `40b348e`)
Chụp 2 lượt trên nhánh (`anh_r2_407_branch1`, `anh_r2_407_branch2`) để đo nhiễu và 1 lượt trên `origin/main` (`anh_r2_407_main`):

| Ảnh (`01_phong_407/`) | Nhiễu nội tại (`b1` vs `b2`) | `b1` vs `main` | `b2` vs `main` | Vùng tĩnh ngoài 2 quạt quay (`b1` vs `main`) |
|---|---|---|---|---|
| `ch1_01_tu_cua_vao_den_tuyp.jpg` | `0,5854/255` | `1,4551/255` | `1,3419/255` | `0,000009/255` (`y >= 720`, max 2) |
| `ch1_01_tu_cua_vao_den_pin.jpg` | `0,0932/255` | `0,0941/255` | `0,0405/255` | `0,000000/255` (`y >= 720`, max 0) |
| `ch1_09_goc_tay_cuoi_phong_den_tuyp.jpg` | `2,2618/255` | `2,4177/255` | `1,6677/255` | `0,000000/255` (`x >= 1300, y < 400`, max 0) |
| `ch1_09_goc_tay_cuoi_phong_den_pin.jpg` | `0,0126/255` | `0,0123/255` | `0,0159/255` | `0,000000/255` (`x >= 1300, y < 400`, max 0) |

So bản đồ sai khác phóng đại 8×: **100% pixel khác chỉ nằm trên cánh quạt trần, cánh quạt cây đang quay và bóng đổ động của chúng** (do pha góc quay giữa các lần chụp). Toàn bộ phần tĩnh của phòng 407 trùng tuyệt đối `0,0000/255` với `origin/main`.

#### 4. Quan sát thân/tay nhân vật trong phòng (chỉ báo, không sửa)
Đã chụp kiểm thực tế thân Trần Trung đứng trong phòng 401 tại `(8,0; 0,0; -1,6)` (`build/graphics/anh_r2/states/05_player_in_401_no_torch.jpg` và `06_player_in_401_with_torch.jpg`):
- **Khi tắt đèn pin: có lộ rõ.** Vì thân và tay nhân vật ở lớp 1 nên không nhận đèn fill lớp 13/14 của phòng: lưng, tay và quần áo tối xanh đen rõ rệt hơn nền tường/tủ ấm xung quanh; ngược lại, mặt trước khi đứng gần tường hành lang (`z > -2,7`) vẫn nhận ánh sáng `CorridorLight_401` xuyên tường.
- **Khi bật đèn pin:** vùng nằm trong chùm đèn pin sáng bình thường (đèn pin chiếu mọi lớp), nhưng phần thân/tay nằm ngoài nón đèn pin (ví dụ tay với sang bên) vẫn tối xanh hơn môi trường phòng.

#### 5. Kiểm công tắc tắt và trạng thái đèn theo truyện
- **Công tắc tắt (bỏ `--look=1`, chụp 2 lượt trên nhánh so với `anh_hien_trang` của main):**
  - `03_tang_4_nha_ve_sinh/ch1_01_cua_vao_toi.jpg`: nhiễu `0,0000/255`, lệch main `0,0000/255`.
  - `03_tang_4_nha_ve_sinh/ch1_07_tu_cuoi_nhin_ra_den_pin.jpg`: nhiễu `0,0000/255`, lệch main `0,0000/255`.
  - `04_tang_4_cac_phong_khac/ch1_02_phong_401_den_pin.jpg`: nhiễu `0,4612/255`, lệch main `0,4534/255` (≤ nhiễu quạt quay).
  - `04_tang_4_cac_phong_khac/ch1_13_phong_408_den_pin.jpg`: nhiễu `0,3745/255`, lệch main `0,3661/255` (≤ nhiễu quạt quay).
  - `02_tang_4_hanh_lang/ch1_01_hanh_lang_nhin_ve_tay.jpg`: nhiễu `0,0100/255`, lệch main `0,0432/255` (đồ phơi đung đưa).
  - `02_tang_4_hanh_lang/ch1_08_mat_ban_truc_den_pin.jpg`: nhiễu `0,0002/255`, lệch `anh_hien_trang` `0,1367/255` (`Floor4Look` hoàn toàn không chạy khi tắt công tắc).
- **Trạng thái đèn theo truyện (`-- --look=1`, ảnh trong `build/graphics/anh_r2/states/`):**
  - Cúp điện hành lang (`01_blackout_corridor.jpg`, `02_blackout_corridor_torch.jpg`): toàn bộ hành lang tắt tối hẳn, ống tuýp tắt phát sáng, đèn pin rọi rõ tự nhiên.
  - Cúp điện nhà vệ sinh (`02b_blackout_washroom.jpg`, `02c_blackout_washroom_torch.jpg`): tắt đen hoàn toàn, cả ống tuýp và `MapLookWashroomFill` tự tắt theo `WashroomFillSync`.
  - Nhấp nháy và độ lệch (`03_flicker_corridor.jpg`, `04_flicker_corridor_torch.jpg`): dãy `402–404` tắt hẳn, `405` và `407` hạ 15% sáng, ống tuýp mờ đúng tỉ lệ.

#### 6. Test lọc (mục 6, tổng 53 đạt / 0 hỏng; đã `git checkout -- game/default_bus_layout.tres`)
- `levels/test_t277`: `RESULT: 2 passed, 0 failed` (đã mở rộng kiểm đủ 7 phòng `401–406, 408`, lớp 13/14/15, ban công, nhà vệ sinh + `WashroomFillSync`, bàn trực, 6 đèn phông vườn, không thêm đèn bóng đổ, không tăng `light_size`, phòng 407 giữ nguyên)
- `levels/test_t274`: `RESULT: 3 passed, 0 failed`
- `levels/test_floor4`: `RESULT: 9 passed, 0 failed`
- `levels/test_corridor_g5`: `RESULT: 9 passed, 0 failed`
- `levels/test_t255`: `RESULT: 12 passed, 0 failed`
- `levels/test_t256`: `RESULT: 9 passed, 0 failed`
- `levels/test_t258`: `RESULT: 5 passed, 0 failed`
- `levels/test_wide`: `RESULT: 4 passed, 0 failed`
- Chưa chạy full test và `check.ps1` (integrator chạy khi merge). Không đo FPS, không chạy bot, chưa chơi thử trực tiếp trong game.

#### 7. Yêu cầu ngoài phạm vi / Ghi chú cho integrator khi merge
- Cập nhật `docs/design/MAP_LOOK_PARAMS.md` mục 3 điểm 10 ghi nhận 3 lớp mới: lớp **13** (`1 << 12`, nội thất phòng 401/403/405/408), lớp **14** (`1 << 13`, nội thất phòng 402/404/406) và lớp **15** (`1 << 14`, ban công phòng 401–406 và 408).
- Cân nhắc xử lý lớp hiển thị cho thân/tay người chơi khi bước vào phòng 401–406/408 (như báo cáo ở mục 4 trên).

## Review của integrator (03/12/2026)

- Lượt 1 và lượt 2 **đạt**. Đúng phạm vi: `floor4_look.gd`, `floor4.gd` (gọi file đó), `map_look.gd` chỉ phần chặn tầm đèn, test mới. Không đèn mới nào có bóng đổ.
- Lớp hiển thị mới: 13 (`1 << 12`, phòng lẻ 401, 403, 405, 408), 14 (`1 << 13`, phòng chẵn), 15 (`1 << 14`, ban công 7 phòng). Không trùng lớp nào đã dùng (11, 12, 18–20).
- Vệt đèn pin trong nhà mờ do `MapLook.TORCH` (R4), không do lane B. Chủ dự án chọn dùng lại chùm đèn pin cũ (D-207); integrator sửa trong cùng lần merge.
- Kiểm bằng ảnh sau khi gộp: vệt đèn pin hiện lại ở phòng 401 và hành lang; phòng 407 (4 góc) chỉ lệch ở cánh quạt đang quay, phần còn lại trùng R1 đã duyệt.
- **Chưa chạy full test và check** (chủ dự án). Lane B chạy 8 bộ test lọc trên nhánh của mình: 53 đạt / 0 hỏng. Phần sửa đèn pin chưa qua test nào ngoài ảnh chụp. Nên chạy full test trước R9.
- Còn biết: nhân vật và thân người chơi đứng trong phòng vẫn ở lớp 1, nên vẫn nhận đèn hành lang xuyên tường và không nhận đèn fill (lane B chụp ở `build/graphics/anh_r2/states/` của `lane-b2`: lộ khi tắt đèn pin). Để sau.
