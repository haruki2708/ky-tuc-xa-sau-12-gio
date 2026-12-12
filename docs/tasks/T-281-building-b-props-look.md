# T-281 — Đồ vật nhà B theo ảnh GPT: tủ sắt phòng 203, đồ sảnh và phòng quản lý
- Lane: **B** (Codex, GPT 6.3 Astra, effort xhigh; D-211) | Trạng thái: **xong 12/12/2026, merge `97d10aa2`; full test 1146 đạt / 0 hỏng, check 0 lỗi** | Nhánh: `lane-b/T-281-building-b-props-look`.
- Quyết định nền: D-200 (208 ảnh GPT là đích), D-203 (đồ hoạ mới sau công tắc `--look=1`), D-210 (đồ vật R3 hoãn sau R9), D-211 (lane B nhận việc này, không cần card thử).
- Đọc trước: [`MAP_REALISM_PLAN.md`](../design/MAP_REALISM_PLAN.md), [`MAP_LOOK_PARAMS.md`](../design/MAP_LOOK_PARAMS.md), [T-278](T-278-map-look-r3-building-b.md) (R3, bảng "Còn lệch" và mục "Chưa làm"), [T-253](T-253-realistic-graphics-wave2.md) (cách đợt 2 dựng tầng 2, sảnh, phòng quản lý).

## Việc

Ảnh GPT của R3 có một số đồ vật mà cảnh chưa có. Hãy dựng chúng bằng Blender (script chạy không giao diện) và đặt vào nhà B, **chỉ hiện khi bật `--look=1`**:

| Khu | Đồ vật | Ảnh GPT (`build/graphics/anh_gpt/`) |
|---|---|---|
| Phòng 203 (tầng 2) | Tủ sắt (tủ khoá/tủ quần áo sắt sơn) | `08_tang_2/ch3_04_phong_203_den_pin_gpt.png`, `ch3_05_phong_203_nhin_nguoc_den_pin_gpt.png` |
| Sảnh tầng 1 | Đồng hồ treo tường, bảng tin, hộp chìa khoá | `09_tang_1_sanh/ch3_01_…`, `ch3_02_…`, `ch3_03_…` (và `_gpt_b`) |
| Phòng quản lý | Tủ, bàn nhỏ, nếu ảnh GPT có mà cảnh chưa có | `09_tang_1_sanh/ch3_07_…`, `ch3_08_…`, `ch3_09_…` |

Bước 1: so từng ảnh GPT trên với ảnh hiện trạng cùng tên (`build/graphics/anh_hien_trang/<khu>/<tên>.jpg`) và ảnh R3 (`build/graphics/anh_r3/<khu>/`). Lập danh sách đồ còn thiếu, kèm vị trí đề xuất. **Chỉ làm đồ có trong ảnh GPT.**

## Luật

- **Chỉ để nhìn:** không khối va chạm, không đổi navmesh, anchor, vùng, đèn, âm thanh, luật chơi. Đặt sát tường hoặc góc, ngoài đường đi, ngoài chỗ của Minh Nhật và tuyến cứu ở phòng 203 (`Room203Door`), và không chắn cửa sổ phòng quản lý (lối khom ra).
- **Sau công tắc:** khi tắt `--look=1`, cảnh giữ nguyên từng điểm ảnh. Thêm đồ vật qua `game/scenes/levels/campus/building_b_look.gd` (hàm `apply`, đang thay ba đống đổ nát của R3), không sửa `campus.tscn` hay `building_b.tscn`.
- **Blender:** script ở `art_source/graphics_upgrade/map_look/t281/` (chạy `blender -b -P`). Xuất glb vào `game/assets/models/graphics_pilot/realistic_map/wave2/` với tên `*_look.glb`. Texture tự vẽ bằng code hoặc nguồn CC0 có ghi `CREDITS.md`. Không dùng ảnh AI làm texture. Texture lớn nén VRAM như T-257.
- **Vật liệu** theo các vật liệu `W1*`/`W2*` sẵn có. Nếu mặt sơn cũ, rỉ, bụi thì dùng `room407_shell.gdshader` với các uniform `look_*` như R3 (mọi thứ gate theo `look_age`/`look_wet`).
- **Ngân sách:** mỗi đồ ≤ 15.000 tam giác; tổng ≤ 50.000.
- Luật **Lượt Godot** (AGENTS.md mục 4, file khoá `D:\GAME_WORK\GODOT_DANG_CHAY.txt`): tạo khoá bằng CreateNew, có khoá của người khác thì chờ, xoá khoá của mình khi xong kể cả khi lỗi. Chờ khoá quá khoảng 10 phút thì commit, push và báo lại, không ngồi chờ.
- Chỉ làm trong `D:\GAME_WORK\lane-b2`.

## Kiểm tra trước khi bàn giao

1. **Ảnh:** chép `art_source/graphics_upgrade/realistic_map/atlas/capture_atlas.gd` và `.tscn` vào `game/_probe_tmp/` (không commit), rồi chụp:
   `godot --path game res://_probe_tmp/capture_atlas.tscn -- --chapter=3 --only=08_tang_2,09_tang_1_sanh --look=1 --out=anh_t281`
   Sau đó dựng bảng ba cột:
   `python -I art_source/graphics_upgrade/map_look/compare.py anh_t281 build/graphics/anh_t281/T281.jpg`
   Tự chấm từng góc: đạt, gần đạt, hay lệch, và lý do.
2. **Test mới** `game/tests/levels/test_t281_building_b_props.gd`:
   - tắt công tắc thì không có đồ mới;
   - bật thì có đủ đồ, đúng chỗ, không có `CollisionObject3D`, trong ngân sách.
3. **Test liên quan:** `pwsh tools/test.ps1 -Filter levels/test_t278`, `-Filter levels/test_t281`, `-Filter levels/test_t253`, `-Filter core/test_chapter3`, `-Filter core/test_chapter4`. Full test và check do integrator chạy khi merge.
4. Viết mục **Handoff** cuối card này (đã làm, file, số tam giác, ảnh, test, còn lệch). Commit, push nhánh, báo lại ngắn gọn bằng tiếng Việt.

## Handoff

### Lượt 2, ngày 12/12/2026

Nhánh `lane-b/T-281-building-b-props-look` từ `f56ef1d`. Commit `9101735` cập nhật mô hình, vị trí, vật liệu, nguồn và test sau review. Đã đối chiếu 20 góc ở khu 08 và 09 với ảnh hiện trạng, R3 và GPT, kể cả biến thể 09/03 `_gpt_b`.

| Góc | So với hiện trạng và R3 | Cách đặt trong nhà B |
|---|---|---|
| 08/04, 05 | Thiếu tủ bên phải giường khi nhìn từ cửa. | Đặt tủ sắt xanh lá sẫm bốn cánh sát tường đông như 08/04. Mép tủ x ≥ 15,875 và z ≤ −2,402, ngoài dải dẫn đường trước cửa (z ≥ −2,1), lối giữa phòng và tuyến cứu Minh Nhật (x = 13,75). |
| 09/01, 02 | Mảng tường hành lang giữa 103 và 104 trống. | Theo 09/01, thu bảng từ 1,56 × 0,94 m xuống 1,13 × 0,84 m, khung gỗ, nền vải sẫm. Hộp chìa kim loại ngay bên phải, tâm đồng hồ ở cao độ 2,24 m phía trên hộp. Bàn gỗ sâu 28,5 cm dưới bảng, phích bên trái, chồng giấy bên phải. Mép trước z = 0,383, cách mép vùng dẫn đường 11,7 cm. |
| 09/03, 07 | Ảnh chính cho thấy tường ngoài cửa 101 trống bên phải, hộp báo cháy bên trái. | Chuyển hộp chìa lượt đầu về cạnh bảng ở 09/01. Biến thể 09/03 `_gpt_b` có bố cục cửa và bảng khác, không đặt thêm bảng ở 101. |
| 09/08, 09 | Có bàn chính, khung trống và lối khom. 09/08 có thêm giấy, hộp chìa, đồng hồ và tủ ở tường trái. | Ghim ba tờ vào khung sẵn có, treo hộp chìa và đồng hồ dọc tường tây, kê tủ hồ sơ sau bàn. Tất cả ở x ≤ 0,644, cách xa cửa sổ (x ≥ 2) và bậc (x ≥ 3,1). Cả hai ảnh đều không có bàn phụ nên chuyển bàn nhỏ lượt đầu ra sảnh. Giữ nguyên bàn chính và đồ tương tác. |

### Mô hình và cách dựng

Chạy `blender -b --python-exit-code 1 -P art_source/graphics_upgrade/map_look/t281/build_props.py` bằng Blender 5.2.2 từ gốc repo, sau đó để Godot nhập. Tám GLB trong `game/assets/models/graphics_pilot/realistic_map/wave2/` qua Git LFS, kèm `.import`. Test đếm cả các bản dùng chung trong cảnh.

| File | Số vị trí | Tam giác mỗi vị trí | Tổng |
|---|---:|---:|---:|
| `room203_locker_look.glb` | 1 | 2.776 | 2.776 |
| `lobby_clock_look.glb` | 2 | 1.516 | 3.032 |
| `lobby_board_look.glb` | 1 | 922 | 922 |
| `lobby_key_box_look.glb` | 2 | 6.098 | 12.196 |
| `lobby_table_look.glb` | 1 | 1.170 | 1.170 |
| `lobby_thermos_look.glb` | 1 | 1.900 | 1.900 |
| `manager_cabinet_look.glb` | 1 | 2.426 | 2.426 |
| `manager_notices_look.glb` | 1 | 186 | 186 |
| **Tổng** | **10** | **Cao nhất 6.098/15.000** | **24.608/50.000** |

`game/scenes/levels/campus/building_b_look.gd` chỉ nạp các mẫu vào `BuildingB/MapLookProps` khi bật `--look=1`. Hai đồng hồ dừng ở 4 giờ theo đồng hồ bàn trực và `STORY.md`. Thẻ chìa để trống. Giữ nguyên hai scene, va chạm, dẫn đường, điểm tương tác, vùng, đèn, âm thanh và luật chơi.

Vật liệu riêng `wave2/materials/W2*Look.tres` dùng lại texture có sẵn. Sơn và gỗ dùng `room407_shell.gdshader` với các tham số `look_*`. Không sửa shader hay vật liệu chung. Nguồn và công cụ ghi trong `game/assets/models/graphics_pilot/realistic_map/CREDITS.md`. Không dùng ảnh AI làm texture, không thêm texture, không dùng Tripo.

### Đối chiếu ảnh

Godot 4.7.2 chụp lại theo lệnh của card, `RESULT: atlas chapter 3, 20 images, 0 missing`. Đã dọn file tạm trong `game/_probe_tmp/`. Ảnh cục bộ tại `build/graphics/anh_t281/`, không commit.

- `T281.jpg` có đủ 20 hàng, ba cột hiện trạng, T-281 và GPT. Dựng bằng `python -I art_source/graphics_upgrade/map_look/compare.py anh_t281 build/graphics/anh_t281/T281.jpg`.
- `T281_review.jpg` phóng lớn bốn góc 08/04, 08/05, 09/01 và 09/08. Đối chiếu riêng 09/03 với hai ảnh GPT tại `build/t281/variant.jpg`.
- `T281_game.jpg` so hiện trạng, R3 và T-281. `T281_detail.jpg` ghép bốn góc cận, bản gốc ở `build/graphics/anh_t281_detail/details/`.

**Tự chấm 13 đạt, 6 gần đạt, 1 lệch.** Chấm theo bố cục và đồ vật trong ảnh. Góc 09/02 chỉ kiểm tra lối đi từ chiều ngược theo yêu cầu. Phần lệch ở 09/06 đã có trong R3, ngoài phạm vi T-281.

| Góc | Mức | Quan sát so với ảnh GPT |
|---|---|---|
| 08/01 | Gần đạt | Hướng nhìn dọc lan can và dãy cửa đúng, cuối hành lang tối hơn, thiếu đồ nhỏ sát chân tường. |
| 08/02 | Gần đạt | Giữ khoảng trống trước 208 và dọc lan can, đèn và vệt sáng trên sàn yếu hơn. |
| 08/03 | Đạt | Qua cửa 203 nhìn thấy giường như ảnh, tủ khuất sau tường bên phải. |
| 08/04 | Đạt | Tủ bốn cánh xanh lá sẫm sát mép phải, đối diện giường. Vùng giữa mặt tủ có RGB trung bình khoảng 34/39/27, ảnh GPT 35/39/28. |
| 08/05 | Gần đạt | Cửa và lối ra thông. Tủ của 08/04 hiện ở mép trái, hông tủ sáng dưới đèn. Ảnh GPT chiều ngược bỏ mất tủ. |
| 08/06 | Đạt | Giường, dép, xô và bàn vẫn trong khung, tủ ở sau máy ảnh. |
| 08/07 | Đạt | Thấy cửa 207 mở ra hành lang, không có đồ mới lọt vào. |
| 09/01 | Đạt | Đủ khung gỗ, nền sẫm, giấy, hộp chìa kim loại và đồng hồ cao phía trên. Bàn, phích và chồng giấy sát tường. Phích tối hơn ảnh đích. |
| 09/02 | Đạt | Nhìn về phía đông, mép bảng, bàn và phích ở rìa trái, đường đi thông. Giữ bố cục 09/01 theo review. |
| 09/03 | Đạt | Từ cầu thang thấy tường cạnh cửa 101 trống như ảnh chính. Không nhân đôi cụm bảng theo biến thể. |
| 09/04 | Đạt | Hộp báo cháy ở giữa cầu thang và cửa phòng, không bị đồ mới che. |
| 09/05 | Gần đạt | Đủ hai cánh cửa chính và khoảng trống phía trước. Kính đục và phản sáng mạnh hơn ảnh đích. |
| 09/06 | Lệch | Ở góc cận, xích và khoá cửa chính khó thấy hơn nhiều so với ảnh GPT. Giữ nguyên cụm cửa của R3. |
| 09/07 | Đạt | Giữ biển 101, cửa, tường trống bên phải và tầm nhìn tới bậc trong phòng. |
| 09/08 | Gần đạt | Đúng thứ tự bảng, hộp chìa, đồng hồ và tủ trên tường trái. Tủ và mặt đồng hồ tối hơn, bàn chính ít đồ hơn ảnh đích. |
| 09/09 | Gần đạt | Mặt bàn chính và đồ tương tác rõ. Trong nền vẫn thấy tủ và hộp chìa theo 09/08 dù ảnh góc này để trống. |
| 09/10 | Đạt | Không còn bàn phụ ở rìa trái, trọn bậu và bậc lên cửa sổ. |
| 09/11 | Đạt | Từ ngoài nhìn qua ô mở tới cửa phòng, bậc và lối khom không bị chắn. |
| 09/12 | Đạt | Đúng vị trí cửa 102 và hốc tường, không bị bàn sảnh lấn vào. |
| 09/13 | Đạt | Đứng trong hốc nhìn ra vẫn thấy cạnh cửa và góc tường trống, không có lưới xuyên vách. |

### Kiểm tra trước khi bàn giao

`game/tests/levels/test_t281_building_b_props.gd` chạy qua `MapLook` với scene nhà B thật. Khi tắt, không có nhóm đồ hay GLB mới. Khi bật, kiểm đủ mười vị trí, đường dẫn của tám mẫu, vật liệu ngoài, khả năng hiển thị, hộp bao trong hệ toạ độ nhà B, độ sát tường, sàn hoặc mặt bàn, node thuần hình ảnh, không có `CollisionObject3D` và ngân sách tam giác.

Đã chụp lại hai lượt tắt công tắc vào `anh_t281_off3` và `anh_t281_off4`. So với `anh_hien_trang`, 10/20 góc trùng từng điểm ảnh ở cả hai lượt, 16/20 trùng ở ít nhất một lượt. Bốn góc còn lại là 08/02, 09/01, 09/05 và 09/06. Sai khác tuyệt đối trung bình lớn nhất trên từng ảnh là 0,019898/255 so với hiện trạng và 0,015905/255 giữa hai lượt. Ở 09/01, sai khác nằm phía sân bên trái (x = 255…591 trên ảnh rộng 1.920 px), ngoài vùng đặt đồ. Chưa xác nhận được 20/20 ảnh trùng tuyệt đối. Xem `build/t281/noise_base.txt` và `build/t281/boxes_base.txt`.

Đã chạy lại `pwsh tools/test.ps1 -Filter <bộ lọc>` dưới khoá Lượt Godot ngày 12/12. Tổng 52/52 đạt, log cục bộ trong `build/t281/`.

| Bộ lọc | Dòng kết quả |
|---|---|
| `levels/test_t281` | `RESULT: 2 passed, 0 failed` |
| `levels/test_t278` | `RESULT: 4 passed, 0 failed` |
| `levels/test_t253` | `RESULT: 9 passed, 0 failed` |
| `core/test_chapter3` | `RESULT: 22 passed, 0 failed` |
| `core/test_chapter4` | `RESULT: 15 passed, 0 failed` |

Đã nhả khoá và giữ nguyên hai log cũ của wave6 ngoài Git. Chưa chơi tay, không chạy bot hay đo FPS. Full test và check do integrator chạy khi merge theo card. Không có quyết định thiết kế chờ chủ dự án, không bị chặn.

## Review (integrator, 12/12/2026)
- Lượt 1 làm khi lane B chưa có ảnh GPT: `build/` không đi qua git, nên integrator chép ảnh GPT, ảnh hiện trạng và ảnh R3 của khu 08, 09 vào `lane-b2`. Từ nay card giao việc theo ảnh phải ghi rõ: integrator chép ảnh vào workspace của lane trước khi giao.
- Lượt 2 **đạt**. Sảnh (góc 09/01) và phòng quản lý (09/08) sát ảnh GPT: đồng hồ, bảng tin khung gỗ, hộp chìa khoá, bàn có phích, tủ sắt; cửa sổ phòng quản lý vẫn thông. Tủ phòng 203 đúng chỗ, đúng kiểu; màu dưới đèn pin hơi nhạt hơn ảnh GPT (chấp nhận).
- Khi tắt công tắc: ảnh lệch tối đa 0,02/255, ngang mức chênh giữa hai lần chụp cùng code (0,016/255, do đèn sân nhấp nháy); code mới chỉ chạy khi `--look=1`.
- Phạm vi sạch: chỉ glb `*_look`, `W2LockerLook`, script Blender, test, 21 dòng trong `building_b_look.gd`; tổng 24.608 tam giác.
- Full test trên nhánh gộp (`levels/test_t267` chạy riêng): 1146 đạt / 0 hỏng; check 0 lỗi (`build/integrator/T281_full.log`).
