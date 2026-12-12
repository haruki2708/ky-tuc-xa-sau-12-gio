# T-282 — R8: phòng bệnh đoạn kết và năm phòng trường quay CCTV theo ảnh GPT
- Lane: **B** (Codex, GPT 6.3 Astra, effort xhigh; D-213) | Trạng thái: **xong 12/12/2026, merge `52b07da3`; full test 1150 đạt / 0 hỏng, check 0 lỗi** | Nhánh: `lane-b/T-282-map-look-r8-hospital-cctv`.
- Quyết định nền: D-200 (208 ảnh GPT là đích), D-203 (đồ hoạ mới sau `--look=1`), D-167 (ánh sáng phòng bệnh chương 4, chủ dự án đã duyệt), D-207 (đèn pin trong nhà dùng chùm điện thoại), D-208/D-213 (R8 giao lane B).
- **Đọc trước:**
  - [`MAP_REALISM_PLAN.md`](../design/MAP_REALISM_PLAN.md) (đợt R8);
  - [`MAP_LOOK_PARAMS.md`](../design/MAP_LOOK_PARAMS.md) (bắt buộc, gồm mục 1 "file dùng chung" và mục 3 "luật cho R1–R8");
  - cách các đợt trước làm: [T-278](T-278-map-look-r3-building-b.md) (R3), [T-279](T-279-map-look-r6-canteen.md) (R6), [T-280](T-280-map-look-r7-library.md) (R7);
  - đồ hoạ gốc của hai khu: [T-266](T-266-realistic-graphics-wave9-room407-hospital.md) (phòng bệnh), [T-267](T-267-realistic-graphics-wave10-cctv-room407.md) (năm phòng CCTV).
- **Đích:** 17 ảnh GPT, integrator đã chép vào `D:\GAME_WORK\lane-b2\build\graphics\`, cùng ảnh hiện trạng ở `anh_hien_trang`:
  - `anh_gpt/19_cctv/` (11 ảnh, chụp ở chương 1);
  - `anh_gpt/20_benh_vien/` (6 ảnh, chương 4, đoạn kết).

## Việc

Đưa hai khu về gần ảnh GPT bằng ánh sáng và bề mặt, như R3, R6, R7. Mọi thay đổi chỉ có khi bật `--look=1`.

1. **Phòng bệnh** (`HospitalRoom`, chương 4):
   - Phòng đang nằm trong `MapLook.KEEP_UNDER` nên đồ hoạ mới chưa đụng tới: "Phòng bệnh chưa đụng tới" (`MAP_LOOK_PARAMS.md` dòng R8).
   - So với ảnh GPT rồi chỉnh ánh sáng, vật liệu (`look_*`) cho khớp.
   - **Giữ cảm giác ánh sáng D-167** đã duyệt: phòng bệnh dùng ánh sáng riêng, tắt nắng và bầu trời khuôn viên.
   - Không đổi đoạn kết: camera, khung ngước 11°, rèm có bóng hai y tá, thẻ tên đọc được ở kết thật.
2. **Năm phòng trường quay CCTV** (phòng 102, 306, 209, 106, 310 và hành lang):
   - Hiện "hành lang trường quay CCTV tối hơn ảnh GPT".
   - Trường quay được nạp ở cả bốn chương và vẽ qua màn hình camera, nên kiểm cả hình trên màn hình CCTV trong game, không chỉ ảnh chụp.
3. **Không thêm đồ vật mới**, trừ khi ảnh GPT có đồ rõ ràng mà cảnh thiếu. Khi đó làm như T-281: Blender, chỉ để nhìn, sau công tắc, có ghi vào Handoff.

## Luật

- **Sau công tắc:** tắt `--look=1` thì cảnh giữ nguyên. Đổi thông số bằng uniform `look_*` (gate theo `look_age`/`look_wet`), hoặc bằng code chỉ chạy khi `MapLook.is_on()`.
- **File dùng chung** ở `MAP_LOOK_PARAMS.md` mục 1, như `room407_shell.gdshader` và các hằng chung trong `map_look.gd`: không đổi giá trị đã duyệt của khu khác. Thêm hằng hay hộp mới cho khu của mình thì được. Phải sửa thứ dùng chung thì ghi "Yêu cầu thay đổi".
- **Không đổi gameplay:** va chạm, navmesh, anchor, đèn theo truyện, âm thanh, luật chơi, camera đoạn kết đều giữ nguyên.
- **Đèn pin trong nhà** theo D-207: chùm điện thoại, màu ấm.
- **Lượt Godot** (AGENTS.md mục 4): khoá `D:\GAME_WORK\GODOT_DANG_CHAY.txt` tạo bằng CreateNew, xoá khoá của mình khi xong kể cả khi lỗi.
- **Không đo FPS**, không chạy bot.

## Kiểm tra trước khi bàn giao

1. **Ảnh:** chép `art_source/graphics_upgrade/realistic_map/atlas/capture_atlas.gd` và `.tscn` vào `game/_probe_tmp/` (không commit), rồi chụp:
   - `godot --path game res://_probe_tmp/capture_atlas.tscn -- --chapter=1 --only=19_cctv --look=1 --out=anh_r8`
   - `godot --path game res://_probe_tmp/capture_atlas.tscn -- --chapter=4 --only=20_benh_vien --look=1 --out=anh_r8`

   Dựng bảng ba cột: `python -I art_source/graphics_upgrade/map_look/compare.py anh_r8 build/graphics/anh_r8/R8.jpg`. Tự chấm từng góc: đạt, gần đạt, lệch, và lý do.
2. **Tắt công tắc:** chụp lại hai khu không có `--look=1`, so với `anh_hien_trang`. Lệch chỉ được ở mức nhiễu; ghi số đo vào Handoff.
3. **Test mới** `game/tests/levels/test_t282_hospital_cctv_look.gd`:
   - tắt công tắc thì không đổi gì;
   - bật thì đúng thông số;
   - các giá trị chỉ nằm ở uniform `look_*`.
4. **Test liên quan:** `pwsh tools/test.ps1 -Filter` cho `levels/test_t266`, `levels/test_t267`, `levels/test_t27`, `levels/test_t28`, `core/test_chapter4`, `levels/test_cctv`. Full test và check do integrator chạy khi merge.
5. Viết mục **Handoff** (đã làm, file, ảnh, test, còn lệch). Commit, push nhánh, báo lại ngắn gọn bằng tiếng Việt.

## Handoff

### R8, lane B, 12/12/2026

Nhánh `lane-b/T-282-map-look-r8-hospital-cctv` từ `52d166c` (D-213). Bật R8 bằng `--look=1`. Hai cảnh đều kiểm tra `MapLook.is_on()` trước khi chỉnh ánh sáng và vật liệu. Không sửa shader chung, hằng số hay hộp `INTERIORS` của các khu trước. Không thêm đồ, texture, đèn hay lớp hiển thị. Giữ nguyên va chạm, đường đi, các marker, đèn theo truyện, âm thanh và camera.

**Trường quay CCTV** (`0bd4a6d`)

- `game/scenes/levels/cctv/cctv_set.tscn` gắn `cctv_look.gd` vào gốc trường quay. Khi các phòng đã dựng xong, script chỉnh đèn tại chỗ và đánh dấu `map_look` để lượt chỉnh đèn chung không nhân tầm lần nữa. Bốn phòng 102, 306, 209 và 106 đặt cách nhau 6 m. Đèn phòng có tầm 5,3 m, năng lượng 0,96. Tuýp trước mỗi cửa có tầm 5 m, năng lượng 1,03, màu ấm, riêng 310 ngả xanh như ảnh. Giữ đèn bàn phòng 106. Tuýp của hành lang 405–407 có tầm 7,4 m, năng lượng 1,48. Không thêm bóng đổ.
- Bốn vật liệu `wave10/materials/CWHall*.tres` dùng `look_*` cho tường, chân tường xanh tróc sơn, trần và sàn mài bóng mờ (`look_dry` 0,46). Hành lang 405–407 dùng shader vỏ phòng 407 trên texture gốc, chỉ gắn vào bề mặt của `Corridor/RealSet`. Vật liệu gốc CV, W1, W2 và đồ dùng chung với 407 vẫn giữ nguyên.
- Tăng độ tương phản số phòng phía trong cửa để dễ đọc trên điện thoại. Giữ số, vị trí, camera và góc nhìn. Dùng shader mùng R1 trên đúng lớp lưới đã có, không thay trạng thái vén. Phòng 310 vẫn không có mùng. Dùng bản sao vật liệu tại trường quay để giảm độ chói của mặt bàn, khung giường, gối và chăn.
- Đo độ sáng trung bình trên ảnh 8 bit (thang 0–255, kênh L của Pillow) trước R8 khi bật `--look=1`, sau R8 và trên ảnh GPT. Hành lang 405–407 lần lượt 24,8 / 52,9 / 58,4. Năm hành lang trước cửa lấy trung bình 52,2 / 61,4 / 64,2. Năm phòng 115,4 / 98,4 / 94,6. Xem `build/t282/luma.txt`.

**Phòng bệnh** (`bd78d06`, `bfaef03`)

- Phòng vẫn nằm trong `MapLook.KEEP_UNDER`. Khi bật R8, `game/scenes/levels/hospital/hospital_room.gd` tạo bản sao `Environment` trước khi director gắn nó vào `Camera_Wake`. Giữ ánh sáng nền 0,22, một đèn trần tầm 8 m không đổ bóng. Hạ năng lượng đèn từ 0,75 xuống 0,62, làm dịu phản sáng, bật SSAO bán kính 0,65 m, độ bão hoà 0,85 và tương phản 1,04. Giữ nắng và bầu trời khuôn viên tắt theo D-167. Không đổi đèn pin D-207.
- Bốn file `wave9/materials/W9Ward*.tres` chỉnh bằng `look_*`. Làm rõ trần, nâng sáng chân tường xanh và sàn, giữ sàn bóng nhẹ (`look_dry` 0,52). Cả hai thư mục vật liệu nằm dưới `game/assets/models/graphics_pilot/realistic_map/`. Tổng cộng tám file vật liệu chỉ thêm 21 dòng `shader_parameter/look_*`.
- Vật liệu riêng trên các bề mặt trong phòng làm rõ nếp rèm khi nhìn từ phía sau, giảm chói khung trần và làm sáng tay vịn trong điều kiện không có trời để phản chiếu. Chăn trên người bệnh chuyển về trắng ngà. Hai chăn xếp ở giường trống giữ màu xanh. Không đổi cách hiện bệnh nhân, thẻ, hai bóng y tá, góc ngước 11° hay FOV 78°.
- Trung bình sáu góc phòng bệnh trước R8 khi bật công tắc, sau R8 và GPT lần lượt 146,5 / 145,5 / 143,0. Hai khung tỉnh dậy đạt 151,6 và 147,5 so với 154,9 và 149,3. Các góc nhìn ngang ở kết cả ba còn sáng hơn ảnh mẫu khoảng 8–9 mức.

### Đối chiếu 17 góc

Ảnh lưu cục bộ dưới `build/graphics/anh_r8/`, không commit. Đã chạy hai lệnh chụp chương 1 và 4 của card với Godot 4.7.2. Kết quả `RESULT: atlas chapter 1, 11 images, 0 missing` và `RESULT: atlas chapter 4, 6 images, 0 missing`.

- `R8.jpg` gồm 17 hàng hiện trạng, R8 và GPT. Dựng bằng `python -I art_source/graphics_upgrade/map_look/compare.py anh_r8 build/graphics/anh_r8/R8.jpg`.
- `R8_phone.jpg` ghép vùng hiển thị thực của tab Camera chương 2 sau bộ lọc đen trắng. Đã chụp cả màn hình điện thoại trong cảnh thật bằng script tạm, director không tự chạy. Kiểm tra TextureRect đang hiển thị đúng texture của từng SubViewport 320 × 240. Phân biệt được giường, người và lối vào. Biển số bên trong đọc được, các số nhỏ ngoài hành lang vẫn khó đọc ở 320 × 240. Không sửa UI.
- `R8_phone_all.jpg` ghép bốn chương từ trái qua phải. Kiểm đủ **38/38** lượt hiển thị, lần lượt 9, 11, 9 và 9. Các ô trống ứng với hai góc 310 chỉ có ở chương 2. Cùng một góc, chương 3 và 4 sáng hơn chương 1 và 2. Ảnh toàn màn hình nằm trong thư mục `phone/` của `anh_r8_phone1`, `anh_r8_phone`, `anh_r8_phone3` và `anh_r8_phone4` dưới `build/graphics/`.
- `R8_cards.jpg` ghép ba thẻ ở kết thật. Hàng trên chụp tại độ sáng 1,0, hàng dưới 1,45 (thiết lập đang dùng khi chụp atlas). Đọc được Khương Ngọc Ngư, Trần Trung và Lý Minh Nhật ở cả hai mức. Không ghi thay đổi vào cài đặt.

| Khu và góc | Mức | So với ảnh GPT |
|---|---|---|
| 19 · Corridor | Gần đạt | Ba cửa và vũng sáng giữa hành lang đã rõ. Vệt phản chiếu trên sàn yếu, chân tường sạch hơn. |
| 19 · 102 | Đạt | Số phòng, mùng vén, áo và dép giữa hai giường rõ. Viền mùng phía trước đậm hơn. |
| 19 · Hall 102 | Gần đạt | Ánh đèn tập trung quanh biển và sàn trước cửa. Mép dầm gần máy và phần tường trái tối hơn. |
| 19 · 106 | Gần đạt | Thấy rõ đèn bàn và người áo vàng. Vùng vàng trên bàn và sát giường rộng hơn do giữ đèn gốc. |
| 19 · Hall 106 | Đạt | Đúng tông ấm, cửa và nền sàn tách được trên điện thoại. |
| 19 · 209 | Đạt | Mùng vén để lộ người trên giường, hàng sách còn ở mép bàn. Chân tường tối hơn một chút. |
| 19 · Hall 209 | Đạt | Dầm, biển và cửa rõ, sàn bóng mờ. Mép ngoài lan can tối hơn. |
| 19 · 306 | Đạt | Tủ, mùng và người áo sáng rõ, giữ quyển vở xanh trên bàn. Vữa ít bong hơn. |
| 19 · Hall 306 | Đạt | Quầng tuýp trên biển và chân tường xanh gần ảnh. Vệt chảy bên trái nhẹ hơn. |
| 19 · 310 | Gần đạt | Giữ trọn ba người và khoảng trống giữa hai giường. Tủ ngả xanh hơn và bóng đèn sáng gắt hơn. |
| 19 · Hall 310 | Gần đạt | Ánh tuýp ngả xanh, số phòng rõ trong ảnh lớn. Dầm sát máy tối hơn. |
| 20 · Cả ba 01 | Đạt | Rèm xanh, hai bóng y tá và ba thẻ rõ trong khung ngước. Tường trái không có vệt nắng vì giữ D-167. |
| 20 · Cả ba 02 | Gần đạt | Phía sau rèm đã có nếp, tuýp và khu vực truyền dịch rõ. Chân tường ít bong, thiếu dép cạnh giường. |
| 20 · Cả ba 03 | Gần đạt | Chăn sáng và tay vịn tách khỏi tường xanh. Ô cửa sổ vẫn trắng, không thấy cây bên ngoài. |
| 20 · Một mình 01 | Đạt | Chỉ còn thẻ giữa, hai chăn xếp màu xanh và hai bóng sau rèm. Rèm đậm hơn mẫu. |
| 20 · Một mình 02 | Đạt | Giường trống, chăn gấp và sàn phản sáng dưới đèn rõ. Nếp rèm đều hơn mẫu. |
| 20 · Một mình 03 | Gần đạt | Thấy rõ chăn gấp sát chân giường và bệnh nhân ở giữa. Sàn ít phản chiếu, chăn ít nếp, cửa sổ sáng phẳng. |

Tự chấm **9 đạt, 8 gần đạt, 0 lệch**. Giữ bố trí giường và số bệnh nhân của từng kết theo T-266 kể cả khi một ảnh GPT thể hiện khác. Không dựng thêm chai nước, dép hay cảnh ngoài cửa sổ. Các chi tiết này không nhất quán giữa các góc và R8 tập trung vào ánh sáng, bề mặt.

### Kiểm tra

- Chụp hai khu trước khi sửa tại `52d166c` vào `anh_r8_main` (tắt) và `anh_r8_base` (bật). Chạy lại hai lệnh chụp trên bản cuối, bỏ `--look=1`, lần lượt ghi vào `anh_r8_off1` và `anh_r8_off2`. Tất cả nằm dưới `build/graphics/`.
- Với từng ảnh, tính trung bình trị tuyệt đối của chênh lệch trên ba kênh RGB và mọi điểm ảnh. Cả hai lượt tắt so với `anh_hien_trang`, với `anh_r8_main` và với nhau đều có sai số lớn nhất **0,00000000/255**. 17/17 file JPEG trùng SHA-256 ở cả bốn bộ. Số đo từng góc ở `build/t282/off_diff.txt`.
- `game/tests/levels/test_t282_hospital_cctv_look.gd` có bốn bài kiểm tra. Kiểm cảnh gốc khi tắt, tầm đèn và vật liệu riêng khi bật, cảnh kết thật qua director chương 4, các uniform của tám vật liệu. Đã dọn script chụp trong `game/_probe_tmp/`.
- Chạy từng nhóm bằng `pwsh tools/test.ps1 -Filter`, log cục bộ dưới `build/t282/`.

| Bộ lọc | Kết quả |
|---|---|
| `levels/test_t282` | `RESULT: 4 passed, 0 failed` |
| `levels/test_t266` | `RESULT: 15 passed, 0 failed` |
| `levels/test_t267` | `RESULT: 8 passed, 0 failed` |
| `levels/test_t27` | `RESULT: 13 passed, 0 failed` |
| `levels/test_t28` | `RESULT: 8 passed, 0 failed` |
| `core/test_chapter4` | `RESULT: 15 passed, 0 failed` |
| `levels/test_cctv` | `RESULT: 5 passed, 0 failed` |
| `core/test_hospital_light` | `RESULT: 1 passed, 0 failed` |

Sáu nhóm trong card đạt **64/64**, đã tính bốn bài T-282 trong `levels/test_t28`. Chạy thêm D-167 đạt 1/1. Không đo FPS, không chạy bot. Integrator chạy full test và check khi merge.

### Còn lại

Không bị chặn, không có yêu cầu thay đổi ngoài phạm vi. Chờ chủ dự án duyệt bảng R8, màn hình CCTV và ảnh cận thẻ tên, nhất là độ sáng hành lang và màu rèm. Các ảnh và log lưu trong thư mục `build/` của lane B.

## Review (integrator, 12/12/2026)
- **Đạt.** Phòng bệnh sát ảnh GPT: rèm xanh có bóng hai y tá, tường xanh ngọc, sàn gạch, ánh sáng dịu; vẫn giữ ánh sáng riêng của D-167. CCTV (phòng 102, hành lang) đúng độ tối, mảng vữa bong và chân tường xanh như ảnh GPT. Còn lệch nhỏ đã ghi ở Handoff (sàn ít phản chiếu, cửa sổ phòng bệnh trắng hơn): chấp nhận.
- Phạm vi sạch: `hospital_room.gd` và `cctv_look.gd` chỉ chạy khi `MapLook.is_on()`; vật liệu chỉ thêm uniform `look_*`. Tắt công tắc: 17/17 ảnh trùng hiện trạng (lane B đo).
- Full test trên nhánh gộp (`levels/test_t267` chạy riêng): 1150 đạt / 0 hỏng; check 0 lỗi (`build/integrator/T282_full.log`).
- Chờ chủ dự án xem hình khi tiện: độ sáng hành lang CCTV, màu rèm (`lane-b2/build/graphics/anh_r8/R8.jpg`).
