# T-274 — R1: phòng 407 theo ảnh GPT (chương 1–4)
- Lane: **integrator** (chủ dự án 01/12: "bạn làm giúp tôi việc của lane b", rồi "làm R1"; thẻ viết cho lane B) | Trạng thái: **xong 01/12/2026, merge `157c608a`; full test 1117 đạt / 0 hỏng, check 0 lỗi** | Model: Mythos 5.2 high, phần cuối Opus 5.5.
- Nhánh: `integrator/T-274-map-look-r1-room407`. Làm một mạch (không dừng sau góc mẫu như thẻ viết cho lane B).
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
- [x] Khảo sát 24 góc, bảng ba cột
- [x] Ánh sáng phòng, mùng, tường và trần, tủ sắt, nhà tắm, ban công, đồ bừa chương 4
- [x] Chụp lại 24 góc (bật), 10 góc (tắt) so với main
- [x] Test mới `test_t274_*`, test lọc, full test, check

## Handoff (integrator, 01/12/2026)

Mọi thay đổi nằm sau `-- --look=1`. Code mới gom trong `game/scenes/levels/room407/room407_look.gd`; `room407.gd` chỉ gọi nó khi `MapLook.is_on()`.

| Việc | Cách làm | Ở đâu |
|---|---|---|
| **Ánh sáng khi đèn tuýp bật** | Đèn tuýp trắng ấm (1; 0,96; 0,86) thay ánh xanh lá, tắt dần 0,8, phản chiếu 0,06 (hết vệt chói trên sàn). Thêm "ánh sáng hắt" của tường: sáng nền trong phòng (0,96; 0,90; 0,76) mạnh 0,3, tắt sương; **đi theo mức sáng của đèn tuýp**, nên đèn nhấp nháy, cúp điện, đèn chết theo truyện kéo nó theo | `TUBE_LIGHT`, `TUBE_BOUNCE`, `room407.gd` `_blend_room_lighting` |
| **Phòng tối** (đèn tuýp tắt) | Giữ nguyên như đã duyệt: D-113 (gần như đen), đèn pin D-133 và R0 | `environment()` trả về `ROOM_ENVIRONMENT` khi đèn tắt |
| **Nhà tắm** | Bóng đèn nhà tắm sáng 0,5 khi đèn tuýp bật (0,06 khi tắt như cũ) | `BATH_LIT` |
| **Ban công** | Mọi thứ ngoài ban công (vỏ, quần áo phơi, vòi) chuyển sang lớp hiển thị riêng (lớp 12). Ba đèn không bóng chỉ chiếu lớp này: ánh trời (luôn sáng, 0,26) và hai đèn hắt từ phòng ở hai đầu (0,9 khi đèn tuýp bật, tắt theo đèn tuýp). Dãy nhà phía sau tự sáng mờ (0,04–0,08), không bị sương nuốt | `balcony_lights()`, `outside_glow()` |
| **Mùng** | Shader mới: vải tuyn gần trong suốt khi nhìn thẳng, trắng hơn ở chỗ nhìn xiên, nếp gấp dọc có lồi thật 1,2 cm. Thay vật liệu "tấm kính mờ" của glTF; viền vải giữ nguyên | `game/rendering/room407_net_look.gdshader`, `nets()` |
| **Tủ sắt** | Bản quét để kim loại 100% nên chỉ phản chiếu trời tối, thành đen. Đặt 0,25 (sắt sơn) | `painted_steel()` |
| **Tường, trần** | Vật liệu vỏ phòng cũ hơn: bong sơn 1,5, ố 2,0, bẩn 2,0, mốc 1,6 (tường); tường ngoài ban công thêm `look_weather` | `SHELL`, `shell()` |
| **Chương 4** | Bảy món bừa trên sàn (hai đống quần áo, chăn, hai áo, khăn, sách), dùng lại mô hình sẵn có; chỉ hình, không va chạm, không đèn; tránh chỗ chương 4 ném chăn nệm (`slat_visual.gd` `LANDING`), chiếu, cánh cửa, ba chỗ tìm | `CH4_MESS`, `ch4_mess()`; `map_look.gd` gọi khi cảnh có `Chapter4Director` |

`map_look.gd`: chỉ thêm 3 dòng gọi `ch4_mess` cho chương 4. `KEEP_UNDER` giữ `Room407`: đèn của phòng vẫn không bị phần đèn chung của R0 đụng tới, phòng tự đặt giá trị riêng.

Không thêm đèn có bóng đổ, không tăng `light_size`, không đổi đèn pin.

### Tắt công tắc

Chụp 10 góc (8 góc chương 1, 2 góc chương 4) trên main và trên nhánh này, cùng công tắc tắt. 3 góc trùng hoàn toàn. 7 góc lệch 0,04–0,98/255, đều ở vùng có quạt trần đang quay; chụp hai lần cùng code nhánh này thì cùng các góc đó lệch 0,03–1,15/255. Tức là lệch do quạt quay, không do R1. Luật "dưới 0,1/255" của thẻ chỉ đo được ở góc không có quạt.

### So với ảnh GPT (integrator tự chấm)

| Góc | Chấm | Ghi chú |
|---|---|---|
| ch1 01–10, đèn tuýp | **Gần** | Phòng sáng đều, tường vàng kem, trần sáng, góc không đen; mùng trắng thấy được giường bên trong; tủ xám. Còn lệch: ảnh GPT bong vữa thành mảng lớn hơn, sàn bóng ướt hơn; mùng còn hơi mờ, có vệt dọc |
| ch1 01–10, đèn pin | Giữ như đã duyệt | Ảnh GPT không có bản đèn pin cho các góc này |
| ch1 11–12 nhà tắm, đèn pin | **Gần** | Ảnh GPT có mốc đen ở phần tường trên |
| ch1 13 ban công, đèn tuýp | **Gần** | Ban công sáng, quần áo phơi thấy rõ. Ảnh GPT có thêm một đèn tuýp trên trần ban công (game không có đèn này; không thêm vì đổi bố cục) |
| ch1 14 nhìn ra ngoài | **Lệch** | Dãy nhà phía sau còn tối hơn ảnh GPT nhiều; ảnh GPT thấy rõ ban công, cửa sổ sáng |
| ch1 15 mặt sau nhà B | **Lệch** | Tường ngoài ban công ngả xám; ảnh GPT vàng có rêu xanh |
| ch1 16 cửa 407 từ hành lang | Không đổi | Thuộc hành lang (R2) |
| ch4 01–07 | **Gần**, thiếu đồ bừa | Có quần áo, chăn, sách trên sàn. Ảnh GPT bừa hơn nhiều: nệm, giấy khắp sàn, vạt giường đã lật (ảnh GPT vẽ phòng sau khi tìm; ảnh game chụp trước) |
| ch4 08 cửa tây nhà ăn | Không đổi | Không thuộc phòng 407 (R6) |

Bảng ba cột: `build/graphics/anh_r1/R1_phong_407_ch1.jpg` (25 dòng), `R1_phong_407_ch4.jpg` (8 dòng).

### Chưa làm

- Dãy nhà và tường ngoài nhìn từ ban công (ch1 14, 15).
- Bong vữa thành mảng lớn như ảnh GPT (cần texture mới).
- Đồ bừa chương 4 nhiều hơn (giấy rải sàn).

### Kiểm tra

- Test mới `levels/test_t274` 3/3: tắt công tắc thì phòng như cũ; bật thì cùng các đèn có bóng đổ, ba đèn ban công không bóng, chỉ chiếu lớp ban công; mùng, tủ, vỏ phòng; mức sáng đèn tuýp kéo theo nhà tắm và ban công; đồ bừa chương 4 không va chạm, tránh chỗ ném chăn nệm, chiếu, cánh cửa.
- Full test 1117 đạt / 0 hỏng (69 nhóm, log `build/integrator/T274_p*.log`). Truyện chương 1, chương 2 lần đầu báo lỗi cấp bộ nhớ khi nạp texture (máy đang mở Blender), chạy lại khi đủ bộ nhớ thì sạch.
- Check 0 lỗi (`build/integrator/T274_check.log`).
- Đèn tuýp trong game: công tắc chỉ bật hiển thị, độ sáng chỉ khác 0 khi đèn nhấp nháy theo truyện (bằng `flicker_energy` 2,6). Ảnh chụp đặt đúng mức đó, nên ánh sáng hắt, nhà tắm, ban công trong ảnh bằng trong game.
- Chưa đo FPS (D-179, D-202). Chưa chơi thử trong game.
