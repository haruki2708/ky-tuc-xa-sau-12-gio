# T-283 — R9: khép đợt đồ hoạ theo ảnh GPT
- Lane: **B** (Codex, GPT 6.3 Astra, effort xhigh; D-214) | Trạng thái: **giao 12/12/2026** | Nhánh: `lane-b/T-283-map-look-r9-close`.
- Quyết định nền: D-200 (208 ảnh GPT là đích), D-203 (đồ hoạ mới sau `--look=1` cho tới R9), D-176 (chủ dự án chơi thử một lượt khi xong toàn bộ đồ hoạ), D-179/D-202 (FPS), D-214 (R9 giao lane B).
- **Đọc trước:**
  - [`MAP_REALISM_PLAN.md`](../design/MAP_REALISM_PLAN.md) (dòng R9 và mục 5);
  - [`MAP_LOOK_PARAMS.md`](../design/MAP_LOOK_PARAMS.md);
  - card các đợt R0–R8: [T-273](T-273-map-look-foundation.md), T-274, T-275, T-276, T-277, T-278, T-279, T-280, T-282, và đồ vật [T-281](T-281-building-b-props-look.md);
  - báo cáo FPS R0: [`tools/reports/T-273-look-fps.md`](../../tools/reports/T-273-look-fps.md).
- **Ảnh:** đủ 212 ảnh GPT và 218 ảnh hiện trạng, integrator đã chép vào `D:\GAME_WORK\lane-b2\build\graphics\anh_gpt` và `anh_hien_trang`.

## Việc

1. **Chụp lại toàn map với đồ hoạ mới.** Chép `capture_atlas.gd` và `.tscn` vào `game/_probe_tmp/` (không commit), rồi chạy mỗi chương một lượt Godot:
   ```
   godot --path game res://_probe_tmp/capture_atlas.tscn -- --chapter=1|3|4 --look=1 --out=anh_r9
   ```
   Dựng bảng ba cột cho từng khu bằng `art_source/graphics_upgrade/map_look/compare.py` (ví dụ `build/graphics/anh_r9/R9_<khu>.jpg`). Tự chấm từng khu (đạt, gần đạt, lệch), đặc biệt **các chỗ nối giữa các đợt** (cửa nhà B, cửa nhà ăn, cửa thư viện, hành lang tầng 4 ở chương 4). Sửa nhỏ nếu thấy lệch rõ, trong phạm vi lane B và sau công tắc.
2. **Bật đồ hoạ mới làm mặc định.** Hiện `MapLook.is_on()` chỉ bật khi có `--look=1`. Đổi thành:
   - mặc định **bật**;
   - `--look=0` để tắt, phục vụ so sánh và test cũ.

   Cập nhật test nào đang ngầm coi mặc định là tắt. Không đổi kết quả của test nào khác. Ghi rõ trong Handoff các test đã sửa và lý do.
3. **FPS: chỉ đo khi chủ dự án đã cho phép** (chủ dự án trả lời integrator, integrator sẽ báo). Chưa được phép thì bỏ bước này, ghi "chưa đo" trong Handoff. Khi được phép thì dùng `art_source/graphics_upgrade/map_look/fps*.gd` như R0, đo bốn chương ở các góc nặng đã biết, bật và tắt đồ hoạ mới, chạy ở nền trước, giữ khoá Godot. Viết `tools/reports/T-283-look-fps.md`. Ngưỡng: trung bình ≥ 60 FPS ở 1080p.
4. **Danh sách điểm cần xem cho lượt chơi thử cuối** (D-176): mục "Chơi thử" trong Handoff. Ghi các chỗ chuyển sáng tối khi đi qua cửa, các góc tự chấm "lệch", các đồ mới của T-281, phòng bệnh ở đoạn kết.

## Luật

- Chỉ sửa trong phạm vi lane B. `MAP_LOOK_PARAMS.md` mục 1 là file dùng chung: không đổi giá trị đã duyệt; cần đổi thì ghi "Yêu cầu thay đổi".
- Không đổi gameplay: va chạm, navmesh, anchor, đèn theo truyện, âm thanh, luật chơi.
- Luật **Lượt Godot** (khoá `D:\GAME_WORK\GODOT_DANG_CHAY.txt`, tạo bằng CreateNew, xoá khoá của mình khi xong kể cả khi lỗi). Chụp toàn map và đo FPS là việc nặng: chạy từng chương, ở nền trước.
- Không chạy bot. Không export, không đóng gói (integrator làm).

## Kiểm tra trước khi bàn giao

- Test liên quan:
  - `levels/test_t27`, `levels/test_t28`;
  - test nào bị bước 2 ảnh hưởng;
  - `core/test_chapter3`, `core/test_chapter4`;
  - `smoke`.
- Full test, check, đóng gói bản chơi: integrator làm khi merge.
- Viết mục **Handoff**:
  - đã làm;
  - bảng tự chấm từng khu;
  - test đã sửa;
  - FPS, hoặc "chưa đo";
  - danh sách cho lượt chơi thử.

  Commit, push nhánh, báo lại ngắn gọn bằng tiếng Việt.

## Handoff
(lane B điền)
