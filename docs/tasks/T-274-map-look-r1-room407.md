# T-274 — R1: phòng 407 theo ảnh GPT (chương 1–4)
- Lane: B | Trạng thái: **chưa giao** (viết 29/11/2026, sau khi T-273 merge) | Agent: tài khoản Claude lane B, `D:\GAME_WORK\lane-b2`. Chủ dự án tự dán prompt (`lane-b.md` mục 1v).
- **Model (D-183):** lane B **Opus 5.5, effort xhigh**. Lượt nào bị trả sửa hai lần vì cùng một lỗi thì lượt sửa dùng **max**. Phần của integrator (review, full test + check, merge): Opus 5.5 hoặc Mythos 5.2 high.
- Nhánh: `lane-b/T-274-map-look-r1-room407` từ `origin/main` **sau khi T-273 merge** (main đã có `game/rendering/map_look.gd`).
- Quyết định nền:
  - **D-200:** 208 ảnh GPT là đích.
  - **D-202:** chủ dự án duyệt hình R0 và cách sửa A. Mọi thông số chung ở [`MAP_LOOK_PARAMS.md`](../design/MAP_LOOK_PARAMS.md); **đọc trước khi làm**.
  - **D-203:** integrator duyệt R1–R8 theo ảnh GPT, chủ dự án không phải chọn phương án; lane B làm trong nhà, integrator làm ngoài trời song song.
  - Không đo FPS (D-179, D-202). Không bot. Không tạo mẫu Tripo mới.

## 1. Đích

16 ảnh `build/graphics/anh_gpt/01_phong_407/` (chương 1) và 8 ảnh `18_phong_407_chuong_4/` (chương 4).
- Ảnh hiện trạng cùng góc máy: `build/graphics/anh_hien_trang/` cùng tên.
- Ảnh có đồ hoạ R0 (`--look=1`): `build/graphics/anh_r0/01_phong_407/`, `18_phong_407_chuong_4/`.

Bố cục, đồ đạc, vị trí trong ảnh GPT gần như trùng game. Phần khác (integrator so 29/11, lane B kiểm lại ở bước 1):

1. **Ánh sáng phòng.** Đèn tuýp bật thì ảnh GPT sáng đều hơn nhiều: tường vàng kem rõ, trần sáng, góc không đen. Game giữ ánh sáng riêng của phòng (D-113, D-133; `room407.gd` `ROOM_ENVIRONMENT`, `TUBE_LIGHT`, `NIGHT_LIGHTS`), và R0 để nguyên (`MapLook.KEEP_UNDER`).
2. **Mùng.** Game là hộp trong suốt ánh xanh như kính. Ảnh GPT là lưới trắng mỏng, thấy được ô lưới, rủ nhẹ.
3. **Tường, trần.** Ảnh GPT ố vàng, vệt chảy, bong sơn ở góc trần, rõ hơn lớp `look_age` của R0.
4. **Sàn.** Gạch kem bóng, có vệt đèn: lớp `look_wet` của R0 đã gần; kiểm lại dưới ánh sáng mới.
5. **Chương 4** (`18_…`): phòng bừa hơn: quần áo, giấy, nệm và chăn trên sàn. Giữ đúng các đồ cốt truyện của T-266 (vạt giường, ba chỗ tìm giả, cửa bị phá).
6. **Nhà tắm, ban công** (ảnh 10–15): gạch, ánh sáng đèn pin, khăn; so từng ảnh.

## 2. Luật riêng của đợt này

- **Mọi thay đổi nằm sau công tắc `--look=1`** (`MapLook.enabled`, đọc bằng `preload("res://rendering/map_look.gd")`). Tắt công tắc thì phòng phải như main: chụp lại vài góc với công tắc tắt và so ảnh, lệch trung bình dưới 0,1/255. Công tắc bật mặc định ở R9.
- Ánh sáng phòng khi bật công tắc:
  - được đổi `ROOM_ENVIRONMENT`, `TUBE_LIGHT`, `NIGHT_LIGHTS` (qua bộ giá trị riêng cho chế độ bật), được thêm đèn không bóng tầm ngắn;
  - **không thêm đèn có bóng đổ, không tăng `light_size`** (mục 3 điểm 1 của bảng thông số);
  - giữ cách đèn tuýp nhấp nháy, tắt khi cúp điện và các trạng thái đèn theo truyện của bốn chương;
  - **đèn pin giữ D-133**: chỉ được đổi theo `MapLook.TORCH`.
- Bỏ `Room407` khỏi `MapLook.KEEP_UNDER` chỉ khi phòng đã có bộ giá trị riêng; sửa `map_look.gd` thì ghi lý do trong Handoff.
- Đồ bừa chương 4: hình không va chạm, không chắn lối đi, chỗ đứng, điểm tương tác, đường tay (T-239, T-241, T-243). Chỉ có ở chương 4 và chỉ khi bật công tắc.
- Dùng lại vật liệu, mesh đã có trước. Texture mới từ 512 px trở lên phải nén VRAM.

## 3. Được phép sửa

- `game/scenes/levels/room407/` (script, scene của phòng), `game/data/room407/`.
- Vật liệu, mesh của phòng 407 và mùng trong `game/assets/models/graphics_pilot/` (phần của phòng 407).
- `game/scenes/levels/ch4/` phần `Room407` (đồ bừa chương 4).
- `game/rendering/map_look.gd`: chỉ phần `KEEP_UNDER` và hằng của phòng 407, ghi rõ trong Handoff.
- Test mới `game/tests/levels/test_t274_*.gd`; test cũ chỉ khi đổi hằng vân tay có bằng chứng.
- `art_source/graphics_upgrade/map_look/r1/` (script Blender, ảnh nguồn).

Không sửa: director, UI, âm thanh, luật, lời thoại, `game/scenes/main/`, `project.godot`, các khu khác, `room407_shell.gdshader`, `night_sky.gdshader`.

## 4. Các bước

**Lượt 1:**
1. Khảo sát: chụp 24 góc với công tắc bật, ghép bảng ba cột bằng `art_source/graphics_upgrade/map_look/compare.py`. Ghi bảng khác biệt từng ảnh.
2. Làm mẫu một góc (`ch1_01_tu_cua_vao_den_tuyp`): ánh sáng phòng và mùng.
3. Dừng, báo integrator kèm bảng ba cột của góc mẫu. Integrator duyệt theo ảnh GPT (D-203).

**Lượt 2:**
4. Làm đủ mục 1, điểm 1–6.
5. Chụp lại 24 góc (bật) và 4 góc (tắt, để so với main). Ghép `build/graphics/anh_r1/R1_phong_407.jpg`, tự chấm từng ảnh: đạt, gần, lệch và lý do.
6. Kiểm các trạng thái đèn theo truyện ở chương 1–4 bằng ảnh: cúp điện, đèn nhấp nháy, đèn pin.
7. Chạy test lọc (mục 5).

## 5. Test

- `test_t274_*`: công tắc tắt thì không đổi gì; công tắc bật thì phòng có bộ giá trị riêng, không thêm đèn có bóng đổ, đồ bừa chương 4 không có va chạm.
- Các test cũ chạm phòng 407: `levels/test_room` (70 test), `levels/test_t266`, `player/test_ch1`, `player/test_t239`, `player/test_t241`, `player/test_t243`, `core/test_chapter1`, `core/test_chapter4`.
- Mỗi bộ lọc chạy trực tiếp (không chạy nền), dưới 10 phút. Rồi `git checkout -- game/default_bus_layout.tres`.
- **Không chạy full test và check**: integrator chạy khi merge.

## Checklist
- [ ] Lượt 1: khảo sát, góc mẫu, dừng chờ integrator
- [ ] Lượt 2: đủ 24 góc, so công tắc tắt, trạng thái đèn theo truyện, test lọc

## Handoff
(lane B điền)
