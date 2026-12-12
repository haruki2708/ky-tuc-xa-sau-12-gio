# T-282 — R8: phòng bệnh đoạn kết và năm phòng trường quay CCTV theo ảnh GPT
- Lane: **B** (Codex, GPT 6.3 Astra, effort xhigh; D-213) | Trạng thái: **giao 12/12/2026** | Nhánh: `lane-b/T-282-map-look-r8-hospital-cctv`.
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
(lane B điền)
