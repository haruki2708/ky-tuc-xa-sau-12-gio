# T-281 — Đồ vật nhà B theo ảnh GPT: tủ sắt phòng 203, đồ sảnh và phòng quản lý
- Lane: **B** (Codex, GPT 6.3 Astra, effort xhigh; D-211) | Trạng thái: **giao 12/12/2026** | Nhánh: `lane-b/T-281-building-b-props-look`.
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

### Khảo sát trước khi dựng (lane B, 12/12/2026)

Đầu phiên `lane-b2` chỉ có ảnh GPT, hiện trạng khu 02–04. Đã dùng `capture_atlas` chụp lại khu 08 và 09 ở `f56ef1d` trước khi sửa, mỗi lượt 20 ảnh, 0 thiếu, tắt công tắc vào `anh_hien_trang`, bật vào `anh_r3`. Danh sách dựa trên mục “Còn lệch” của T-278 và hai bộ ảnh vừa chụp.

| Góc | Hiện trạng và R3 | Đồ thiếu và vị trí đề xuất trong hệ toạ độ nhà B |
|---|---|---|
| 08/04, 05 | Giường bên trái, bàn cuối phòng, tường bên phải trống | Tủ sắt áp tường đông, quay về giường. Tránh cả hai vùng dẫn đường và trục cứu Minh Nhật x = 13,75. |
| 09/01, 02 | Hai bảng cũ nằm sâu bên trong gian 104, tường hành lang trống | Bảng tin ngang giữa 103 và 104, đồng hồ phía trên, giữ biển số và ô cửa. |
| 09/03, 07 | Hộp chìa cũ trong phòng 101, ngoài cửa có hộp báo cháy bên trái | Hộp chìa treo bên phải cửa 101, tránh báo cháy và trục ra vào. |
| 09/08, 09 | Có bàn chính, lịch và hộp chìa. Góc sau bàn trống. | Tủ và bàn nhỏ dọc tường tây sau bàn chính, tránh bậc cửa sổ và tầm nhìn ra lối khom. |

### Đã dựng và gắn

Nhánh `lane-b/T-281-building-b-props-look` từ `origin/main` `f56ef1d`. Commit `e9f8702` dựng hình, `86da012` gắn và kiểm. Tất cả nằm dưới `BuildingB/MapLookProps`, chỉ nạp từ `game/scenes/levels/campus/building_b_look.gd` khi `MapLook` bật. Giữ nguyên hai scene, va chạm, vùng dẫn đường, điểm tương tác, đèn, âm thanh và luật chơi.

| File trong `game/assets/models/graphics_pilot/realistic_map/wave2/` | Vị trí sau khi xem ảnh kiểm | Tam giác Godot |
|---|---|---:|
| `room203_locker_look.glb` | Tủ sắt hai cánh có khe gió, sát tường đông. Mép gần nhất x = 15,87 và z = −2,476, ngoài dải đi vào phòng và lối giữa giường với bàn. | 2.152 |
| `lobby_clock_look.glb` | Đồng hồ dừng ở 4 giờ như bàn trực và `STORY.md`, tâm cao 2,40 m, x = 17,10. | 1.516 |
| `lobby_board_look.glb` | Bảng bần ghim giấy dưới đồng hồ, tận dụng ảnh giấy W1, không thêm chữ. | 850 |
| `lobby_key_box_look.glb` | Hộp gỗ mặt kính, móc và thẻ không số, ở x = 4,03. Mép trước z = 0,191. | 5.790 |
| `manager_cabinet_look.glb` | Tủ hồ sơ sát tường tây, tâm z = −5,77, ngoài lối đi vòng sau bàn chính. | 2.196 |
| `manager_side_table_look.glb` | Lượt đầu tủ che bàn ở góc 08. Đã chuyển bàn sang tường cuối phòng, x = 0,92…1,76, trước mép trái ô cửa sổ x = 2 và cách xa bậc x = 3,1…4,9. | 1.136 |
| **Tổng** | **Mỗi món dưới 15.000, cả bộ dưới 50.000.** | **13.640** |

Chạy lại từ gốc repo bằng `blender -b --python-exit-code 1 -P art_source/graphics_upgrade/map_look/t281/build_props.py` (Blender 5.2.2), sau đó để Godot nhập. Sáu GLB qua LFS, kèm `.import`. Vật liệu `materials/W2LockerLook.tres` dùng sơn W1 đúng tỷ lệ 0,5 m, shader vỏ phòng 407 với `look_tint`, `look_chips`, `look_bare`, `look_dry`. Dùng lại texture đã có, nguồn ở `realistic_map/CREDITS.md` của thư mục mô hình. Không dùng ảnh AI làm texture, không dùng Tripo.

### Kiểm ảnh

**Blocked: chưa đối chiếu được với ảnh GPT.** Trong `build/graphics/anh_gpt/` của lane B thiếu `08_tang_2` và `09_tang_1_sanh`, kể cả biến thể `_gpt_b`. Đã báo chủ dự án. Vị trí nêu trên là đề xuất kỹ thuật theo cảnh thật và nhận xét R3 của integrator. Cần đưa hai bộ ảnh vào lane B để so trực tiếp, kiểm riêng biến thể và chốt mức khớp đích. Không có yêu cầu sửa code ngoài lane B.

Đã chạy lệnh chụp chương 3 của card bằng Godot 4.7.2 với khoá Lượt Godot. Kết quả `RESULT: atlas chapter 3, 20 images, 0 missing` tính các ảnh game. Đã dọn file tạm trong `game/_probe_tmp/`. Ảnh lưu cục bộ tại `build/graphics/anh_t281/`, không commit.

- `T281.jpg` do `compare.py` tạo theo lệnh của card, 20 hàng, cột GPT đang trống. Chạy lại lệnh ghép khi có ảnh đích.
- `T281_game.jpg` có ba cột tắt công tắc, R3 trước khi thêm đồ và T-281. `T281_detail.jpg` ghép bốn ảnh cận, bản 1080p ở `build/graphics/anh_t281_detail/details/`.
- Tắt công tắc, so 20 góc với `f56ef1d` và giữa hai lượt chụp cùng nhánh. 13 góc trùng tuyệt đối ở cả hai lượt. Bảy góc còn lại lệch trung bình tuyệt đối từng kênh tối đa 0,016583/255 so với bản gốc và không vượt độ lệch giữa hai lượt ở từng góc (cao nhất 0,019458/255). Chi tiết ở `build/t281/noise.txt`.

**Tự chấm riêng phần đồ vật so với R3 và độ thông thoáng trong ảnh game**. Chưa chấm độ giống ảnh GPT.

| Góc | Mức | Quan sát |
|---|---|---|
| 08/01 | Đạt | Nhìn từ tây, hành lang tầng 2 thông suốt. |
| 08/02 | Đạt | Nhìn từ đông, không thấy tủ xuyên vách. |
| 08/03 | Đạt | Biển 203, lỗ cửa và giường nhìn từ ngoài giữ nguyên. |
| 08/04 | Đạt | Thấy cả tủ bên phải, lối giữa phòng còn rộng. |
| 08/05 | Gần đạt | Hướng ngược thấy hai cánh tủ, mép trái khuất một phần ngoài khung. Trục cửa trống. |
| 08/06 | Đạt | Giường và đồ cạnh giường như cũ. |
| 08/07 | Đạt | Cửa 207 mở như cũ, đồ mới ngoài góc nhìn. |
| 09/01 | Gần đạt | Nhìn về tây thấy rõ đồng hồ, bảng tin ở sát mép phải, mất một phần khung. |
| 09/02 | Gần đạt | Nhìn về đông thấy đồng hồ và giấy ghim, cạnh trái bảng ngoài khung hình. |
| 09/03 | Đạt | Từ chân cầu thang nhận ra hộp chìa cạnh 101, không đè biển. |
| 09/04 | Đạt | Hộp báo cháy vẫn rõ, ở phía đối diện hộp chìa qua cửa 101. |
| 09/05 | Đạt | Hai cánh cửa chính và tầm nhìn ra sân giữ nguyên. |
| 09/06 | Đạt | Góc tay nắm và xích không bị che. |
| 09/07 | Đạt | Thấy rõ hộp chìa bên phải, cửa phòng quản lý thông. |
| 09/08 | Đạt | Tủ và bàn nhỏ tách nhau, không che bậc lên cửa sổ. |
| 09/09 | Gần đạt | Đồ trên bàn chính rõ, bàn nhỏ phía sau tối ở rìa chùm đèn. |
| 09/10 | Đạt | Góc bàn nhỏ chỉ vào mép trái ảnh, bậu và bậc thông. |
| 09/11 | Đạt | Từ sân nhìn vào thấy trọn ô cửa và lối khom. |
| 09/12 | Đạt | Cửa 102 và hốc tường như R3. |
| 09/13 | Đạt | Trong hốc không có đồ mới xuyên qua vách. |

### Test trước bàn giao

`game/tests/levels/test_t281_building_b_props.gd` chạy qua `MapLook` với scene nhà B thật. Khi tắt, không có nhóm đồ hay GLB mới. Khi bật, kiểm đủ sáu mẫu, đúng file, có vật liệu ngoài, lưới hiển thị, chỉ chứa node hình ảnh, không có `CollisionObject3D`, kiểm hộp bao của lưới sau biến đổi, độ sát tường hoặc sàn và ngân sách tam giác.

Đã chạy lần lượt `pwsh tools/test.ps1 -Filter <bộ lọc>` dưới khoá Godot ngày 12/12, tổng 52 đạt, 0 hỏng. Log cục bộ ở `build/t281/`.

| Bộ lọc | Dòng kết quả |
|---|---|
| `levels/test_t278` | `RESULT: 4 passed, 0 failed` |
| `levels/test_t281` | `RESULT: 2 passed, 0 failed` |
| `levels/test_t253` | `RESULT: 9 passed, 0 failed` |
| `core/test_chapter3` | `RESULT: 22 passed, 0 failed` |
| `core/test_chapter4` | `RESULT: 15 passed, 0 failed` |

Đã nhả khoá sau mỗi lượt. Full test và check dành cho integrator khi merge theo card. Chưa chơi thử bằng tay, không chạy bot, không đo FPS. Hai log cũ của wave6 giữ nguyên ngoài Git.
