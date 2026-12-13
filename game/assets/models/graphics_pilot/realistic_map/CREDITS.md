# Nguồn asset — `game/assets/models/graphics_pilot/realistic_map/`

Đồ hoạ thật theo kế hoạch T-248 (D-166). Mỗi đợt một thư mục con.

## `wave1/` — T-250: bàn trực tầng 4 (A01), cầu thang thoát hiểm và cửa (A07), cầu thang chính (A06)

| File | Là gì | Dựng bằng | Tác giả | Giấy phép |
|---|---|---|---|---|
| `duty_desk.glb` | Bàn trực gỗ một hộc tủ; ngăn kéo giữa `KeyDrawer` là node riêng chạy trên ray thép | `art_source/graphics_upgrade/realistic_map/wave1/build_duty_desk.py` (Blender 5.2.2) | Dự án (Claude, lane B; T-250) | Như dự án |
| `duty_key.glb` | Chìa khoá cầu thang thoát hiểm (đồng), vòng thép, thẻ nhựa đỏ | như trên | như trên | Như dự án |
| `duty_desk_items.glb` | Sổ trực mở và bút, sổ cũ, hộp mực và con dấu, ca men, ống bút, giấy rời | như trên | như trên | Như dự án |
| `desk_phone.glb` | Điện thoại bàn phím bấm cũ, dây xoắn | như trên | như trên | Như dự án |
| `wall_clock.glb` | Đồng hồ treo tường, dừng lúc 4 giờ (manh mối chương 3); ba kim là node riêng | như trên | như trên | Như dự án |
| `pa_speaker.glb` | Loa nén treo tường trên giá | như trên | như trên | Như dự án |
| `notice_board.glb` | Bảng bần khung nhôm, giấy ghim | như trên | như trên | Như dự án |
| `main_stairs.glb`, `fire_stairs.glb` | Hai cầu thang: bậc bê tông ốp đá mài, chiếu nghỉ, tường trát sơn hai màu, chân tường đá mài, tay vịn tường, lan can giếng thang, tầng trên bị chặn (đoạn thang gãy, đống đổ), cầu thang thoát hiểm sập đoạn tầng 2 → 1, vết nứt tường | `build_stairs.py` | như trên | Như dự án |
| `fire_door_frame.glb`, `fire_door_leaf.glb`, `fire_door_leaf_b.glb`, `fire_door_lock.glb`, `fire_door_handle.glb` | Cửa thoát hiểm hai cánh thép sơn xanh, khung, ổ khoá và tay gạt tách riêng | `build_fire_door.py` | như trên | Như dự án |
| `materials/*.tres` | Vật liệu Godot dùng chung cho các glb trên (`make_wave1_materials.py`) | | như trên | Như dự án |

**Không dùng Tripo, không tạo ảnh bằng AI** cho đợt này. AI (Claude) viết script dựng hình và vẽ texture bằng code.

### Texture dùng lại (đã có trong game, CC0 Poly Haven)
Không chép thêm bản nào; vật liệu trỏ thẳng vào file sẵn có:
- [Wood Table Worn](https://polyhaven.com/a/wood_table_worn) (Dimitrios Savva, Rico Cilliers): bàn trực, tay vịn gỗ. Nguồn ghi ở `art_source/graphics_upgrade/room407_corner/CREDITS.md`.
- [Green Metal Rust](https://polyhaven.com/a/green_metal_rust) (Rob Tuytel): cánh và khung cửa thoát hiểm, song lan can.
- [Painted Plaster Wall](https://polyhaven.com/a/painted_plaster_wall) (Amal Kumar; bản nhuộm kem của T-213): tường, trần cầu thang.
- [Plastered Wall 04](https://polyhaven.com/a/plastered_wall_04) (Rob Tuytel): bê tông vỡ.
- [Peeling Painted Wall](https://polyhaven.com/a/peeling_painted_wall) (Dimitrios Savva; bản sơn lại kem của T-222): lớp sơn bong trên tường cầu thang (shader vỏ phòng 407).
- Nhôm và đá ngưỡng tự vẽ của T-222 (`room407_shell/make_shell_textures.py`): khung bảng tin, ngưỡng cửa thoát hiểm.

### Texture tự vẽ (CC0, `make_wave1_textures.py`, numpy + Pillow)
`game/assets/textures/graphics_pilot/realistic_map/wave1/`: mặt đồng hồ (số vẽ bằng font Be Vietnam Pro, OFL, có trong game), bần, giấy thông báo, bìa và trang sổ trực, sơn xám loa, đá mài, bản đồ bẩn tường và bậc cầu thang, vết nứt. Chữ trên giấy chỉ có hai tiêu đề "LỊCH TRỰC", "THÔNG BÁO"; phần còn lại là nét giả chữ.

### Đồ phòng 407 dùng lại (Tripo, D-084)
`room407_batch2/desk_lamp.glb` (đèn bàn) và `room407_batch1/stool.glb` (ghế nhựa) đặt ở bàn trực; giấy phép và hồ sơ giữ như credits gốc (`art_source/graphics_upgrade/tripo/room407_batch1/CREDITS.md`, `room407_batch2/`). Không tạo mẫu Tripo mới.

## `wave2/` — T-253: tầng 3 → 1 nhà B (A08–A10), bình cứu hoả tầng 2 và hộp báo cháy tầng 1 (A11)

| File | Là gì | Dựng bằng | Tác giả | Giấy phép |
|---|---|---|---|---|
| `floor1_hall.glb`, `floor2_hall.glb`, `floor3_hall.glb` | Hành lang mỗi tầng: tường trát hai màu, chân tường đá mài, sàn đá mài có nẹp phân ô, trần trát, dầm; lan can song thép tay vịn gỗ (tầng 2–3), tường thấp sảnh (tầng 1), máng đèn hai bóng tuýp | `art_source/graphics_upgrade/realistic_map/wave2/build_hall.py` (Blender 5.2.2) | Dự án (Claude, lane B; T-253) | Như dự án |
| `floor1_rooms.glb`, `floor2_rooms.glb`, `floor3_rooms.glb` | Bên trong các phòng nhìn được qua cửa: tường, sàn, trần; giường tầng khung thép nhẹ và tủ thép hai cánh trong hộp va chạm PS1 | như trên | như trên | Như dự án |
| `door_surround.glb`, `room_door_leaf.glb`, `room_plate.glb` | Khung cửa phòng (ốp quanh lỗ cửa 0,9 × 2,1 m của bộ `wall_door`), cánh thép sơn xanh bốn ô có tay gạt, biển số nhôm (số in bằng Label3D) | như trên | như trên | Như dự án |
| `manager_window.glb`, `manager_room.glb`, `knife.glb` | Cửa sổ phòng quản lý (khung thép, kính vỡ, cánh treo ngoài, cánh rơi), bậc lên xuống bậu khớp dốc va chạm; hộp chìa, lịch, giấy trên bàn; dao găm vào mặt bàn | `build_floor1.py` | như trên | Như dự án |
| `main_door_frame.glb`, `main_door_leaf.glb`, `main_door_leaf_b.glb`, `main_door_chain.glb` | Cửa chính sảnh: hai cánh kính khung thép xanh, ô kính trên, trụ trát hai bên; xích quấn hai vòng quanh tay nắm, khoá móc | `build_floor1.py` | như trên | Như dự án |
| `extinguisher.glb`, `extinguisher_bracket.glb` | Bình bột ABC 4 kg (cần bóp và điểm cầm là node riêng), giá treo tường riêng, bảng tiêu lệnh chữa cháy | `build_fire_kit.py` | như trên | Như dự án |
| `fire_alarm.glb` | Nút báo cháy tầng 1 (nút nhấn là node riêng), đèn, ống luồn dây; để core gắn thay hộp đỏ đang dựng lúc chạy | `build_fire_kit.py` | như trên | Như dự án |
| `materials/*.tres` | Vật liệu W2* của đợt này (`make_wave2_materials.py`); vật liệu W1* là của đợt 1, dùng lại, không chép | | như trên | Như dự án |

**Không dùng Tripo, không tạo ảnh bằng AI** cho đợt này. AI (Claude) viết script dựng hình và vẽ texture bằng code.

### Texture dùng lại (đã có trong game, CC0 Poly Haven)
Như đợt 1 (Painted Plaster Wall, Peeling Painted Wall, Green Metal Rust, Wood Table Worn, Plastered Wall 04, nhôm và đá ngưỡng của T-222, đá mài và sơn xám của đợt 1). Thêm:
- [Rough Linen](https://polyhaven.com/a/rough_linen) (colormass, Rico Cilliers) và [Tatami Mat](https://polyhaven.com/a/tatami_mat) (Charlotte Baglioni) của nệm phòng 407 (`room407_furnished/bunk_mattress_*`; nguồn ghi ở `art_source/graphics_upgrade/room407_furnished/CREDITS.md`): nệm, gối, chiếu cuộn các phòng.

### Texture tự vẽ (CC0, `make_wave2_textures.py`, numpy + Pillow)
`game/assets/textures/graphics_pilot/realistic_map/wave2/`: bản đồ bẩn tường, sàn, trần hành lang ba tầng (vẽ theo vị trí thật: vết tay bên mỗi cửa, vệt nước, mốc, lối mòn), nhãn bình cứu hoả ("BÌNH CHỮA CHÁY", "BỘT ABC 4 kg"), mặt đồng hồ áp suất, mặt hộp báo cháy ("BÁO CHÁY", "NHẤN MẠNH"), bảng tiêu lệnh ("TIÊU LỆNH CHỮA CHÁY" và bốn đầu mục). Chữ vẽ bằng font Be Vietnam Pro (OFL, có trong game); phần còn lại là nét giả chữ.

### Đồ dùng lại
- Phòng 203: đồ phòng 407 (Tripo, D-084) `room407_batch2/bunk_frame.glb`, `pillow.glb`, `blanket_messy.glb`, `blanket_folded.glb`, `desk.glb`, `books.glb`, `notebook.glb`; `room407_batch1/stool.glb`, `bucket.glb`, `slippers.glb`; nệm Blender `room407_furnished/bunk_mattress.glb`. Giấy phép và hồ sơ như credits gốc (`art_source/graphics_upgrade/tripo/room407_batch1/CREDITS.md`, `room407_batch2/`). Không tạo mẫu Tripo mới.
- Phòng quản lý: bàn `wave1/duty_desk.glb`; sảnh: bảng tin `wave1/notice_board.glb` (đợt 1).

### `wave2/` — T-281, đồ nhà B khi bật `--look=1`

Lane B của dự án dựng tám mô hình bằng Blender 5.2.2. Codex (GPT 6.3 Astra) viết [script dựng](../../../../../art_source/graphics_upgrade/map_look/t281/build_props.py) và vật liệu, dùng lại bộ dựng của T-250 và T-253. Giấy phép của phần tự dựng theo dự án. Không dùng Tripo, không dùng ảnh AI làm texture.

| File | Nguồn vật liệu |
|---|---|
| `room203_locker_look.glb`, `manager_cabinet_look.glb`, `lobby_key_box_look.glb` | `W2LockerLook` và `W2OfficeSteelLook` dùng sơn `paint_grey_*` của T-250 và `room407_shell/noise.png` của T-222, tự vẽ bằng code. Shader vỏ phòng 407, kính W2 của T-253. |
| `lobby_board_look.glb`, `lobby_table_look.glb` | Khung và bàn `W2LobbyWoodLook` dùng [Wood Table Worn](https://polyhaven.com/a/wood_table_worn) của Dimitrios Savva và Rico Cilliers. Nền bảng `W2BoardLinenLook` dùng [Rough Linen](https://polyhaven.com/a/rough_linen) của colormass và Rico Cilliers. Cả hai từ Poly Haven, CC0, dùng lại texture phòng 407. |
| `lobby_clock_look.glb`, `manager_notices_look.glb`, giấy trên bảng, bàn và tủ | `W2DialLook` và `W2FormsLook` dùng `clock_dial.png` và `notices.png` tự vẽ của W1, T-250. Phòng quản lý dùng chung mô hình đồng hồ và hộp chìa với sảnh. |
| `lobby_thermos_look.glb` | Thân và nắp phích `W2FlaskLook` dùng `aluminium_color.jpg` tự vẽ bằng code của T-222 (Claude Opus 5.5, CC0). |

Các vật liệu W1 còn lại dùng lại trực tiếp từ đợt 1. [Nguồn texture W1](../../../textures/graphics_pilot/realistic_map/wave1/CREDITS.md) và [nguồn texture phòng 407](../../../../../art_source/graphics_upgrade/room407_shell/CREDITS.md) giữ nguyên. Không thêm ảnh texture.

## `wave3/` — T-259: vườn hoa trước nhà B (A12), dải nối nhà B → vườn (A16), bản nhẹ của vườn nhìn từ tầng 4 ở chương 1–2 (A05)

Nguồn từng file, texture và ảnh tham chiếu: [`wave3/CREDITS.md`](wave3/CREDITS.md). Dựng bằng script Blender, texture vẽ bằng code; không Tripo, không ảnh AI (D-166, D-175).

## `wave4/` — T-261: sân vận động (A13), dải nối vườn → sân (A16)

Nguồn từng file và texture: [`wave4/CREDITS.md`](wave4/CREDITS.md). Dựng bằng script Blender, texture vẽ bằng code; không Tripo, không ảnh AI (D-166, D-176, D-178).

## `wave5/` — T-262: cổng trường, chốt bảo vệ, tường rào nam, sân cổng (A14), dải A16 đoạn cổng

Cổng, chốt bảo vệ, tường rào nam cả `Fence/S`, dải A16 đoạn cổng theo D-180. Nguồn từng file và texture: [`wave5/CREDITS.md`](wave5/CREDITS.md). Dựng bằng script Blender, texture vẽ bằng code; không Tripo, không ảnh AI (D-166, D-176, D-180).

## `wave6/` — T-263: nhà ăn, bếp, kho (A15) và dải A16 quanh nhà ăn (D-181)

Phương án chủ dự án chọn (T1, F1, Q1 bảng gỗ, C2, K1, M2, TV bản tin không chữ) và phần lượt 2: phía đông sảnh, kho, mặt
ngoài và mái, xe đạp, dải A16 (sân trước lát gạch, hè và rãnh, sân sau, cỏ), 18 đồ rải thay chỗ PS1. Nguồn từng file và
texture: [`wave6/CREDITS.md`](wave6/CREDITS.md). Dựng bằng script Blender, texture vẽ bằng code; không Tripo, không ảnh AI
(D-166).

## `wave7/` — T-264: nhà nền, mặt ngoài nhà B, mặt đất, đường, cây, đèn, hàng rào (D-182; ba lượt)

Nhà A kiểu A2, giảng đường, nhà thể chất (tường vàng, phòng giả sau mọi ô cửa, ba bóng người), mặt ngoài nhà B, nhà A bản
nhẹ chương 1–2 (lượt 2); mặt đất, đường nhựa, vỉa, sân trước lát block, hàng rào B40, ba loài cây, đèn thép cần vươn, đồ rải
phần còn lại hộp A16 (lượt 3). Nguồn từng file và texture:
[`wave7/CREDITS.md`](wave7/CREDITS.md). Dựng bằng script Blender, texture vẽ bằng code; không Tripo, không ảnh AI (D-166).
## `wave9/` — T-266: phòng 407 ở chương 4 (vạt giường, chỗ tìm giả, cửa bị phá) và phòng bệnh của đoạn kết

Lượt 2 (D-187, trong game): vạt V2b ba giường (`slat_bed1/2/4.glb`), cửa chớp thông gió và nắp trần H1 có khớp quay
(`vent.glb`, `hatch.glb`, ở phòng 407 cả bốn chương), vết nứt, cánh vỡ và tay xác của cửa 407 (`door_cracks`, `door_broken`,
`zombie_hand`), phòng bệnh (vỏ, giường inox có khung kẹp thẻ, Trung T1, hai bạn dưới chăn, chăn gấp của kết một mình, rèm Y1
có bóng hai người, cây truyền). Dựng bằng script Blender (`wave9/build_wave9.py`, dùng hàm của `build_wave9_pilot.py`, nơi
dựng lại được các hình mẫu lượt 1 đã xoá khỏi game: V1/V2, H2, chớp/nắp mở sẵn, cửa Y2, T2, nệm cuộn), texture vẽ bằng code
([`../../../textures/graphics_pilot/realistic_map/wave9/CREDITS.md`](../../../textures/graphics_pilot/realistic_map/wave9/CREDITS.md));
không Tripo mới, không ảnh AI (D-166). `door_broken.glb` là cánh cửa phòng có sẵn của game (`room407_shell/doors/door_room.glb`,
Tripo gói trả phí theo D-084) cắt lỗ và giảm lưới trong Blender, dùng lại ba map của nó qua vật liệu `W9DoorRoom`.

## `wave10/` — T-267: năm phòng trường quay CCTV, đồ nhỏ phòng 407 (A30)

Lượt 2 (D-188), dựng bằng script Blender trong `art_source/graphics_upgrade/realistic_map/wave10/`, không Tripo mới, không
ảnh AI, không nguồn ngoài mới (D-166):
- `cctv_room.glb` (`build_wave10.py`): vỏ phòng, tường sau W2 (cửa ban công và cửa sổ đóng), khung cửa, bảng số xanh sau chữ,
  bóng đèn ngủ. `cctv_hall.glb`: hành lang tầng 1–3 nhà B (H1), lan can sắt hoặc lan can xây, máng đèn, trời tối ngoài lan can.
  Vật liệu của đợt 1–2 (nguồn ở `wave1/`, `wave2/` và CREDITS của chúng); tường, sàn, trần hành lang dùng vật liệu riêng `CW*`
  (cùng scan thạch cao của phòng 407, terrazzo của đợt 1) trên ba mask nhỏ vẽ bằng numpy
  ([`../../../textures/graphics_pilot/realistic_map/wave10/CREDITS.md`](../../../textures/graphics_pilot/realistic_map/wave10/CREDITS.md)).
- `cctv_net_upper_open.glb` (`build_wave10_net.py`): mùng tầng trên vén một bên, chạy chính script Blender dựng mùng phòng
  407 (`art_source/graphics_upgrade/room407_furnished/build_nets.py`, D-095: Blender, mô phỏng vải); vật liệu `CWNetWeave`,
  `CWNetHem` dùng lại texture lưới mùng của phòng 407.
- `a30/*.obj` (`build_wave10_a30.py`): hình mới cho sổ Đạt, ô hợp âm, ổ điện Khoa, giấy vo trong thùng rác, nút tắm; giữ vật
  liệu và texture có sẵn của từng scene (`ch1_models/*.png`, 128 px), nút tắm dùng `A30Plastic` (màu trơn).
- Đồ trong năm phòng là đồ có sẵn của phòng 407 (Tripo gói trả phí theo D-084, Blender theo D-095), đặt lúc chạy bằng
  `game/scenes/levels/cctv/cctv_room_real.gd`; nguồn ở CREDITS của các thư mục `room407_*`.

Lượt 1 (hình mẫu) có thêm `cctv_light_set.glb` (giường, tủ thép nhẹ, phương án D1); lượt 2 đã bỏ vì D-188 chọn D2.

## T-275 (R4, đồ hoạ theo ảnh GPT)

- `wave7/tree_phuong_look.glb`: cây phượng tán thưa, có tầng, chỉ dùng khi bật `--look=1`. Dựng bằng script Blender `art_source/graphics_upgrade/map_look/r4/build_r4_trees.py` (không extension, không tải về).
- `textures/.../wave7/leaf_phuong_look.png`: bộ lá phượng vẽ bằng code (`art_source/graphics_upgrade/map_look/r4/make_r4_textures.py`, numpy + Pillow), không ảnh AI, không tải về.

## T-288 · Lớp vữa và các mép vỡ khi bật MapLook

- Lane B (Codex), 14/12/2026. Mã nguồn tự viết tại [map_look/t288](../../../../../art_source/graphics_upgrade/map_look/t288/), không dùng ảnh GPT làm texture, không lấy thêm tài nguyên bên ngoài.
- `wave1/stair_breaks_look.glb` do Blender 5.2.2 chạy `build_breaks.py`. Bốn mesh tại hai cầu thang, 4.104 tam giác, dùng lại bê tông W1RubbleLook của R3. Bụi trên nền là một mặt phẳng 2 tam giác do GDScript dựng.
- `game/assets/textures/graphics_pilot/realistic_map/wave1/plaster_loss_look.png` do `make_plaster.py` tính bằng NumPy, OpenCV và Pillow, 1024 × 1024. Ba kênh là độ bong, hạt vữa và bụi. Phông ban công dùng lại ảnh vữa, nhiễu của T-222.
- `game/assets/textures/graphics_pilot/realistic_map/wave7/road_wear_look.png`, 1024 × 1024, do lane B (Codex) tự tạo từ đường gãy, hình chữ nhật biến dạng và nhiễu bằng `make_road.py` (NumPy, OpenCV, Pillow). Dùng lại màu và normal vỏ cây W7, nhiễu T-222 và các bề mặt lát gốc, không thêm hình cây hay nguồn ngoài.
- Nhóm 4 không thêm texture. Thân ki-ốt dùng lại màu W7Palette, normal `fixtures_green_metal_rust_normal.jpg` và nhiễu T-222. Quầy dùng hai ảnh nhôm W6Stainless. Cửa thư viện dùng W5DoorPaint và W1Wood. Giấy kẻ dòng do GDScript và shader `notebook_pages_look.gdshader` dựng tại chỗ, 16 tờ, 32 tam giác. Không dùng Tripo.
