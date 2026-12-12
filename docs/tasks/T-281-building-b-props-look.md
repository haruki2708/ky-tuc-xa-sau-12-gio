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
(lane B điền)
