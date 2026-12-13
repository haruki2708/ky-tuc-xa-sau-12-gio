# T-288 — Đánh bóng đồ hoạ: các chỗ còn lệch so với ảnh GPT sau R9
- Lane: **B** (Codex, GPT 6.3 Astra, effort xhigh; D-211, D-219) | Trạng thái: **xong 14/12/2026, merge vào main cùng T-287 (D-221); full test 1166 đạt / 0 hỏng, check 0 lỗi** | Nhánh: `lane-b/T-288-map-look-polish`.
- Quyết định nền:
  - D-200: 208 ảnh GPT là đích;
  - D-203, D-214: đồ hoạ mới nằm sau công tắc `MapLook`, nay **bật mặc định**, `--look=0` để tắt;
  - D-204: sân vận động giữ tối;
  - D-207, D-210: chùm đèn pin giữ nguyên;
  - D-215: không đo FPS;
  - **D-219**: chủ dự án chọn cả bốn nhóm dưới đây.
- **Không merge vào main trước khi chủ dự án gửi danh sách lỗi chơi thử bản `31467bd4` (D-219).** Lane chỉ push nhánh. Integrator review ngay, nhưng chỉ merge sau khi sửa xong các lỗi chủ dự án báo.
- **Đọc trước:**
  - [`MAP_REALISM_PLAN.md`](../design/MAP_REALISM_PLAN.md);
  - [`MAP_LOOK_PARAMS.md`](../design/MAP_LOOK_PARAMS.md);
  - bảng "Còn lệch" và mục "Chưa làm" của các card [T-274](T-274-map-look-r1-room407.md) (R1), [T-275](T-275-map-look-r4-outdoor.md) (R4), [T-276](T-276-map-look-r5-garden-stadium-gate.md) (R5), [T-278](T-278-map-look-r3-building-b.md) (R3), [T-279](T-279-map-look-r6-canteen.md) (R6), [T-280](T-280-map-look-r7-library.md) (R7);
  - card [T-281](T-281-building-b-props-look.md), về cách thêm đồ chỉ hiện khi bật công tắc và test của nó;
  - card [T-283](T-283-map-look-r9-close.md) (R9).
- **Ảnh** trong `D:\GAME_WORK\lane-b2\build\graphics\`:
  - `anh_gpt`: đích;
  - `anh_hien_trang`: trước đồ hoạ mới;
  - `anh_r9`: hiện nay, đồ hoạ mới;
  - `anh_r1`…`anh_r8`: bảng từng đợt. Integrator chép thêm `anh_r1`, `anh_r4`…`anh_r7` ngày 14/12.

## Việc

Làm lần lượt bốn nhóm, theo thứ tự dưới đây. **Xong nhóm nào thì commit và push nhóm đó**, để nếu phải dừng giữa chừng thì phần đã xong vẫn dùng được.

### Nhóm 1 — Ban công 407 nhìn ra (chương 1, ảnh `01_phong_407` góc 13–15)

- **Góc 14, nhìn ra ngoài:** dãy nhà phía sau tối hơn ảnh GPT nhiều. Ảnh GPT thấy rõ ban công và mặt nhà. Làm cho mặt nhà và ban công bên đó đọc được trong đêm. Cách làm: vật liệu `look_*`, ánh nền hay ánh trăng **không bóng đổ** chỉ tác động khu đó, hoặc cách rẻ khác.
  - **Không** làm cửa sổ sáng đèn: trường bỏ hoang, cửa sổ sáng đổi nghĩa truyện.
- **Góc 15, mặt sau nhà B** (tường ngoài quanh ban công): hiện ngả xám. Đổi sang vàng phong hoá có rêu xanh như ảnh GPT, cùng tông tường vàng của ba nhà (D-182 mục 3).
- Xem lại các góc ngoài trời nhìn nhà B mặt sau ở chương 3–4 (`11_nha_B_mat_ngoai`, `13_duong_cay_hang_rao`). Không góc nào được sáng lố so với R9.

### Nhóm 2 — Vữa bong lớn và chỗ sập

- **Mảng vữa bong lớn,** lộ lớp vữa thô hay gạch như ảnh GPT:
  - phòng 407, chương 1 và 4 (`01_phong_407`, `18_phong_407_chuong_4`);
  - cầu thang chính và cầu thang thoát hiểm nhà B (`05_cau_thang_chinh`, `06_cau_thang_thoat_hiem`).

  Texture mới, làm bằng decal hoặc lớp trong shader. Mảng vữa không được che công tắc, ổ cắm, tờ nội quy, chữ gợi ý hay vật người chơi cần nhìn.
- **Chỗ sập** (cầu thang nhà B, T-278): thêm mép tường và trần vỡ quanh đống, tấm sàn gãy, bụi và vụn rơi ra sàn.
  - Mesh mới **không có va chạm**, trừ khi nằm trọn trong khối va chạm cũ.
  - Không đổi lối đi, navmesh hay khối chặn của đống sập.

### Nhóm 3 — Ngoài trời

- **Đường** (`13_duong_cay_hang_rao`): vết nứt, mảng vá nhựa; vạch sơn mòn và bớt trắng gắt.
- **Sân lát ướt:**
  - khu quanh giảng đường và nhà thể chất (`12_nha_A_giang_duong_nha_the_chat`);
  - sân trước và sân sau nhà ăn (`16_nha_an` góc 01, 02).

  Ảnh GPT có mặt sân ướt, tối hơn, phản chiếu mặt nhà. **Chỉ đổi bề mặt của chỗ đang lát.** Không thay cỏ bằng bê tông, không đổi bố cục mặt đất. Không bật SSR. Ướt làm như R0 làm sàn ướt (màu, độ nhám, `look_*`).
- **Gạch lát vườn hoa** (`10_vuon_hoa`): nâu ấm hơn, ướt hơn.
- **Thân cây** (bàng, xà cừ, phượng): rêu và địa y như ảnh GPT. Không đổi hình cây; cây bằng lăng và hoa sứ cũng không đổi hình.
- Sân vận động: không thêm đèn nào, kể cả đèn bù (D-204).

### Nhóm 4 — Đồ lẻ

- **Thùng sắt đỏ** ở dải đất phía đông nhà ăn (`16_nha_an` góc 13): thêm vân kim loại và gỉ như ảnh GPT.
- **Quầy inox nhà ăn:** vật liệu `W6Stainless` chưa có thông số `look_*`. Thêm cho hợp ánh sáng R6.
- **Cánh cửa sau thư viện** (`17_thu_vien` góc 05): ảnh GPT thấy rõ cánh cửa xanh và khung cam được rọi, của ta còn tối. Chỉ sửa vật liệu (màu, độ nhám); không thêm đèn có bóng đổ.
- **Giấy rải sàn phòng 407 chương 4** (`18_phong_407_chuong_4`): thêm giấy, nhiều hơn hiện nay.
  - Mesh phẳng, không va chạm.
  - Tránh vùng quanh giường (vạt giường, nệm rơi của D-187), cửa ra vào, nắp trần, ô thông gió, các marker tay và chỗ đứng của cảnh truyện.

## Luật

- **Mọi thay đổi chỉ chạy khi `MapLook.is_on()`.** Với `--look=0`, hình cũ phải y nguyên.
- **Không đổi gameplay:** va chạm, navmesh, anchor, marker tay, đèn theo truyện, âm thanh, camera, luật chơi.
- **Đèn:**
  - không thêm đèn có bóng đổ;
  - đèn mới (nếu thật cần) không bóng, tầm ngắn, ghi lý do;
  - không thêm đèn nào ở sân vận động;
  - không đổi chùm đèn pin.
- **Đừng làm đổi dấu vân của `test_t267_a30`:**
  - test này băm mọi node trong cây của `floor4.tscn`, kể cả các cảnh con (`corridor.tscn`, phòng 407…), và năm cảnh trong `SCENES`: `ch1_models/dat_notebook.tscn`, `ch1v2/guitar_songbook.tscn`, `room407/khoa_outlet.tscn`, `ch1v2/trash_bin.tscn`, `room407/room407_anchors.tscn`;
  - không sửa file `.tscn` nào trong số đó, không thêm `@export` vào script gắn trên node của chúng;
  - thêm đồ cho phòng 407 hay tầng 4 thì thêm **lúc chạy** trong `room407_look.gd` hay `floor4_look.gd`;
  - nếu a30 vẫn hỏng thì dừng, báo trong Handoff. **Không** tự đổi md5.
- **Vật liệu dùng chung:**
  - trước khi đổi một vật liệu, tìm mọi chỗ dùng nó. Ví dụ `W1Terrazzo` dùng ở cả nhà B lẫn thư viện;
  - chỉ muốn đổi một khu thì dùng bản sao vật liệu tại chỗ khi bật công tắc, như T-283;
  - [`MAP_LOOK_PARAMS.md`](../design/MAP_LOOK_PARAMS.md) mục 1 là file chung: không đổi giá trị đã duyệt; cần đổi thì ghi "Yêu cầu thay đổi" trong Handoff.
- **Không tạo resource dùng chung rồi sửa tại chỗ lúc chạy:** `duplicate()` trước khi sửa. Lane C đang tìm một lỗi rò kiểu này (T-287).
- **Asset:**
  - chỉ CC0 hoặc CC-BY, hoặc tự tạo bằng script; ghi nguồn vào `CREDITS.md` (AGENTS.md);
  - texture mới tối đa 2048, nên dùng 1024, nén như asset hiện có;
  - ghi số tam giác và dung lượng texture thêm vào. Giữ nhẹ: máy chủ dự án ít RAM, và chủ dự án sẽ báo chỗ giật.
- **Luật Lượt Godot:**
  - khoá `D:\GAME_WORK\GODOT_DANG_CHAY.txt` tạo bằng CreateNew;
  - đang có khoá thì chờ, không xoá khoá của người khác;
  - xoá khoá của mình khi xong, kể cả khi lỗi;
  - chụp ảnh là việc nặng: chạy từng chương, ở nền trước.
- Chủ dự án sẽ chơi thử bản `31467bd4` vào lúc khác. Khi integrator bảo dừng thì:
  1. dừng ở chỗ an toàn;
  2. xoá khoá của mình;
  3. cập nhật Handoff;
  4. push nhánh.
- Không chạy bot, không đo FPS, không export, không đóng gói, không merge.

## Chụp và chấm

- **Chụp:** chép `art_source/graphics_upgrade/realistic_map/atlas/capture_atlas.gd` và `.tscn` vào `game/_probe_tmp/` (không commit), rồi chạy:
  ```
  godot --path game res://_probe_tmp/capture_atlas.tscn -- --chapter=1|3|4 --only=<khu hoặc góc>,... --out=anh_t288
  ```
  Đồ hoạ mới bật mặc định. Chụp thêm vài góc với `--look=0` để chứng minh hình cũ không đổi.
- **Bảng ba cột:** R9 | T-288 | GPT, cho mọi góc đã đụng. `art_source/graphics_upgrade/map_look/compare.py` đang lấy cột trước từ `anh_hien_trang`. Thêm tuỳ chọn `--before=<thư mục>`, giữ mặc định cũ, rồi dùng `--before=anh_r9`.
- **Tự chấm** từng góc đã đụng: đạt, gần đạt hay lệch, so với R9 và với ảnh GPT.

## Kiểm tra trước khi bàn giao

- **Test mới** `game/tests/levels/test_t288_*.gd` (thuộc phần `levels/test_t28` của `tools/test_parts.ps1`), theo kiểu `test_t281_building_b_props.gd`:
  - tắt công tắc thì không thêm gì;
  - bật thì đồ mới chỉ là hình (không va chạm, không nằm trên navmesh, không che marker tay);
  - tổng tam giác trong mức đã ghi.
- **Test liên quan:**
  - `levels/test_t27`, `levels/test_t28`;
  - `levels/test_t267`: a30 phải đạt mà không đổi md5;
  - test các khu đã đụng, ví dụ `levels/test_t264` (vỏ nhà, mặt đất), `levels/test_t263` (nhà ăn), `levels/test_t265` (thư viện), `levels/test_t266` (phòng 407 chương 4);
  - `core/test_chapter1`, `core/test_chapter3`, `core/test_chapter4`;
  - `smoke`.
- Full test và check do integrator chạy khi merge.
- **Handoff,** theo từng nhóm:
  - đã làm;
  - file;
  - texture và nguồn;
  - số tam giác, dung lượng texture thêm;
  - bảng tự chấm, đường dẫn bảng ảnh;
  - test và dòng `RESULT`;
  - phần "chờ chủ dự án xem";
  - yêu cầu thay đổi.

  Commit, push nhánh, báo lại ngắn gọn bằng tiếng Việt.

## Handoff

### Lane B · 14/12/2026

Nhánh `lane-b/T-288-map-look-polish` từ `a057c19e`. Lúc tiếp tục, `origin/main` có thêm `d970be90` chỉ cập nhật tài liệu. Không rebase. Đã push lần lượt bốn nhóm lên nhánh này.

**1 · Ban công · `9cc2bf20`.** Trong `room407_look.gd` chỉnh riêng mặt nhà và gờ bê tông của phông xa, giữ hai vật liệu cửa sổ như cũ, kể cả các ô đã có sẵn trong phông T-222. Tường ban công vàng, vệt ẩm xanh, bù sáng riêng vách chia quay lưng về đèn. Không thêm đèn, tam giác hay texture (0 B). `room407.gd` truyền vỏ phòng vào hàm tạo bản sao cục bộ. T-274 nay kiểm từng bề mặt tường và kiểm bản gốc trong bộ nhớ vẫn nguyên. T-288 dựng lần lượt phòng bật rồi tắt, kiểm vách, phông và kính. `map_look/compare.py` nhận `--before=anh_r9`, mặc định vẫn là `anh_hien_trang`. Sau khi xem ảnh, đã thêm `rendering/balcony_masonry_look.gdshader` trong commit nhóm 2 để các hốc ban công tối hơn mặt lan can.

**2 · Vữa và chỗ sập · `f8d6095d`.** `rendering/plaster_loss_look.gd` và shader cùng tên tạo lớp vữa chỉ trên đúng mặt tường, gắn vào bản sao vật liệu trong `room407_look.gd` và `campus/building_b_look.gd`. Không chiếu decal lên đồ vật. `art_source/graphics_upgrade/map_look/t288/make_plaster.py` tạo `wave1/plaster_loss_look.png` 1024² từ nhiễu có hạt giống cố định (2.845.629 B, nhập S3TC kèm mipmap 699.116 B). `build_breaks.py` chạy Blender 5.2.2 tạo `wave1/stair_breaks_look.glb` 421.964 B, dùng lại bê tông R3. Nguồn trong `game/assets/models/graphics_pilot/realistic_map/CREDITS.md`. Hai mép tầng trên 636 tam giác mỗi bên, tấm gãy và rìa đống dưới 1.440, vụn 1.392, bụi 2, tổng 4.106 tam giác mới. Vữa dùng thêm lượt vẽ trên lưới có sẵn. Khối chặn, bậc và đường đi giữ nguyên. Vụn và bụi sàn tầng 2 ở z < 0,32 m, x < 46,5 m. Test mới kiểm các giới hạn đó và hai trạng thái công tắc.

**3 · Ngoài trời · `39df1501`.** `campus/outdoor_look.gd`, `rest_real.gd`, `garden_real.gd`, `canteen_real.gd` và ba shader `road_wear_look`, `paving_look`, `bark_look`. Đường W7 có khe nứt và vá, vạch sơn mòn. `make_road.py` tạo mặt nạ 1024², `wave7/road_wear_look.png` 1.444.886 B (S3TC và mipmap 699.116 B), ghi nguồn cùng nhóm 2. Thêm 0 tam giác. Trộn lớp ướt theo nhiễu R0 trên gạch vườn, sân nhà ăn và phần z ≥ 80 m của W7Pavers để loại sân nhà A. Giữ cỏ, hình cây, đèn và SSR như cũ. Chỉ ba loại thân cây W7 nhận rêu và địa y. Dùng bản sao cục bộ, không ghi vào tài nguyên gốc. Kiểm thử tắt và bật với các GLB nền, kể cả cỏ.

**4 · Đồ lẻ · `6e7aeab2`.** Trong `campus/outdoor_look.gd` và `kiosk_look.gdshader` chỉ phủ gỉ lên ô (6,3) của W7Palette dưới Props_2_0, tức 24 đỉnh thân đỏ của ki-ốt đông. `campus/canteen_look.gd` và `counter_look.gdshader` dùng màu và độ nhám riêng cho inox ở Real/Counter. Bàn, khay rơi, bồn nước và phòng bệnh vẫn dùng W6Stainless gốc. `library/library_real.gd` chỉ đổi vật liệu cục bộ trên BackFrame và BackLeaf, giữ kính và phần cơ khí. `room407_look.gd` và `notebook_pages_look.gdshader` vẽ 16 tờ giấy kẻ dòng trống ở chương 4, gộp thành một lưới 32 tam giác, cách sàn 2–3,8 mm, không đổ bóng, không thêm va chạm. Texture thêm 0 B, nguồn dùng lại ghi trong CREDITS. Tổng hình học mới cả bốn nhóm là 4.138 tam giác. Test T-288 kiểm từng tờ so với vùng nệm rơi, chiếu, cửa, điểm xuất phát, các marker vạt giường và chỗ tìm.

Hai commit sau khi xem ảnh và kiểm tra vị trí

- `ba989dde` làm rõ gỉ và mép tróc trên thùng ở 13/06 và 16/13, bổ sung ba UID shader.
- `02fea1c2` cân lại màu cửa cho cả 17/04 và 17/05. Khi đối chiếu với lưới dẫn đường tạo lúc nạp phòng, hình chiếu của 15/16 tờ ở bản đầu giao lối đi. Đã xếp lại thành ba cụm cạnh bàn, ba lô và tủ lạnh. Đã kiểm cả 16 hình chiếu, không tờ nào giao 343 đa giác của ManagerNavigation. `game/tests/levels/test_t288_map_polish.gd` nay kiểm trực tiếp lưới của phòng thật và cả ba loài cây W7, gồm các mức chi tiết gần và xa.

Tổng hai texture 1024² là 4.290.515 B PNG, khoảng 1.398.232 B dữ liệu S3TC có mipmap. Không thêm đèn, không đổi chùm đèn pin, SSR, thông số chung của R0, cảnh `.tscn`, âm thanh, va chạm, lưới dẫn đường hoặc điểm tương tác.

### Ảnh và tự chấm

Tại lane B mở `D:\GAME_WORK\lane-b2\build\graphics\anh_t288\index.html` hoặc từng `T288_<khu>.jpg`. 10 bảng gồm 116 góc, trong đó 107 góc có ảnh GPT. Cột trái R9, giữa T-288, phải GPT. Ảnh chụp bằng `capture_atlas.tscn` từng chương ở 1920 × 1080, không truyền `--look` để kiểm chế độ mặc định. Dựng lại bảng bằng `python -I art_source/graphics_upgrade/map_look/compare.py anh_t288 build/graphics/anh_t288/T288_<khu>.jpg <khu>/ --before=anh_r9 --width=560`. Ảnh không vào Git.

Mức dưới đây chấm theo phạm vi từng nhóm. Các góc cùng nhận xét ghi chung một dòng. Riêng 9 bản đèn pin phụ ở khu 01 (01–06, 09, 10, 13) không có ảnh GPT, chấm **đạt** theo R9 về khả năng nhận ra đồ vật và giữ đúng chùm đèn, để trống cột GPT.

| Khu/góc | Mức | Đối chiếu R9 và GPT |
|---|---|---|
| 01/01, 02 | Gần đạt | Thêm mảng tróc trên cửa ban công và tường đầu giường. Ánh tuýp R1 vẫn sáng hơn đích. |
| 01/03, 04 | Gần đạt | Tường cạnh tủ và cửa phòng tắm có vữa lộ ra, giấy trên tủ vẫn rõ. Màu tường ấm hơn mẫu. |
| 01/05 | Đạt | Mảng vữa lớn phía trên dãy bàn và sát trần, thấy lối ra và tờ giấy ở cửa. |
| 01/06, 09 | Gần đạt | Thấy viền tróc trên cửa ban công và trên giá, mảng ố cũ sâu hơn mẫu. |
| 01/07, 08 | Gần đạt | Viền tường mới quanh phòng. Quạt, nắp trần và sàn như R9, sàn vẫn sáng hơn mẫu. |
| 01/10 | Đạt | Có vữa thô sát cửa nhà tắm, khung và thiết bị không bị phủ. |
| 01/11, 12 | Gần đạt | Thấy vết phía trên hàng gạch, vùng ngoài đèn pin còn tối hơn mẫu. |
| 01/13 | Gần đạt | Vách vàng, rêu chân lan can và tầng nhà đối diện hiện rõ. Ánh hắt vẫn vàng hơn mẫu. |
| 01/14 | Đạt | Phân biệt được tường, gờ, hốc ban công và quần áo phía đối diện. R9 gần như chỉ thấy các ô kính. Không bật đèn ô mới. |
| 01/15 | Gần đạt | Vách từ xám sang vàng ngả ô-liu, có các vệt xanh. Đỉnh vách có mảng mốc đậm hơn mẫu. |
| 01/16 | Đạt | Cửa, tờ nội quy, bảng số phòng giữ nguyên. |
| 05/01, 04 | Gần đạt | Mảng bong dọc chân tường, nhìn rõ tay vịn và lối xuống. Chiếu nghỉ vẫn tối hơn GPT. |
| 05/02, 03 | Gần đạt | Vữa lộ cả trên và dưới đường phân màu, phần xa đèn pin tối. |
| 05/05, 07 | Đạt | Vệt bong ở chân tường rõ hơn R9, hai mép bậc không bị lấn. |
| 05/06 | Gần đạt | Có vết tróc trên tường bên, gầm thang như R9, ít sáng hơn mẫu. |
| 05/08 | Gần đạt | Mép trần vỡ và vết trên tường phía sau rõ hơn, phần gãy phía phải dày hơn mẫu. |
| 06/01, 02, 03 | Đạt | Cửa đóng, ổ khoá và lối khi mở vẫn rõ. 02 trùng R9. Có vết ở tường xa khi mở cửa. |
| 06/04, 05, 06, 07 | Gần đạt | Đã có vữa lộ dọc chiếu nghỉ và nhịp thang, độ sáng bậc còn thấp hơn đích. |
| 06/08 | Gần đạt | Đã thấy mảng sàn lớn nằm xiên trên đống, mép vỡ và dải vụn trước đống. Bụi hẹp hơn GPT để không tràn ra vùng dẫn đường. |
| 06/09, 10 | Đạt | Có mảng bong bên cạnh vết nứt, bình và bảng. Vẫn thấy đường nứt liên tục và chữ trên bảng. |
| 10/01, 02 | Gần đạt | Gạch xám chuyển nâu, còn hơi đỏ so với đích. Thấy vùng ướt sát bồn và phía dưới cột đèn. |
| 10/03, 04 | Gần đạt | Gạch ấm lên quanh ghế và bồn hoa. Đốm sáng trước ghế nhỏ và yếu hơn mẫu. |
| 10/05 | Gần đạt | Thấy màu gạch dưới cột đèn, sáng cam hơn mẫu. |
| 10/06 | Lệch | Từ tầng 4 nhìn xuống chỉ rõ hai rìa sân. Tâm vườn vẫn tối hơn GPT nhiều. |
| 10/07, 08 | Gần đạt | Lối giữa các bồn nâu hơn, còn tối. Giữ hình bằng lăng, hoa sứ và đèn R5. |
| 11/01, 02 | Đạt | Đối chứng mặt trước nhà B. Vẫn phân biệt lan can, hiên và các tầng như R9. |
| 11/03, 04, 05 | Đạt | Gần và xa đều không sáng hơn R9 ở mặt sau. Chỉ thấy thay đổi nhỏ ở đường và cây. Chân tường sạch hơn GPT. |
| 12/01, 02 | Đạt | Đối chứng nhà A. Không làm ướt thêm sân nhà A, không làm sáng cửa sổ. |
| 12/03 | Gần đạt | Gạch vườn bên phải đổi nâu, vẫn giữ cỏ sát chân nhà A. |
| 12/04 | Gần đạt | Dải gạch chân giảng đường tối hơn R9. Phản sáng yếu khi nhìn thẳng từ xa. |
| 12/05, 06 | Lệch | Sân ướt chỉ ở dải đã lát sát nhà. GPT có cả vùng nền ướt phản chiếu rộng ở góc hai nhà, tại đó game là cỏ. |
| 12/07 | Gần đạt | Gạch trước cửa nhà thể chất sẫm đi, có vệt phản quang hẹp, sáng hơn mẫu ở giữa vệt. |
| 13/01, 02, 03 | Gần đạt | Có mảng vá và khe nứt, vạch giữa mòn rõ hơn R9. Viền bó vỉa vẫn sáng, vết nứt gần máy đậm hơn GPT. |
| 13/04, 05 | Gần đạt | Thân cây có vân rêu, ở xa vẫn tối hơn mẫu. Mặt sau nhà B giữ độ sáng cũ. |
| 13/06 | Gần đạt | Nhìn xa đã thấy gỉ chân thùng, gạch ướt. Vệt đèn trên sân yếu hơn GPT. |
| 13/07 | Đạt | Vạch ở nhánh đông mờ, mảng vá dưới cột đèn đọc được. |
| 13/08, 09, 10 | Gần đạt | Phần thân sát đất rõ lốm đốm ở 10, cây xa ở 08, 09 vẫn rất tối. Không bù đèn cho sân vận động. |
| 16/01, 02 | Gần đạt | Gạch tối hơn R9, ánh hắt phía máy bán hàng rõ. Không có bóng cả mặt nhà như GPT. |
| 16/03, 04 | Gần đạt | Nhận ra dải quầy ở xa. Bảng, bàn và vùng sáng đèn tuýp vẫn như R6. |
| 16/05 | Gần đạt | Mặt inox và mép quầy đã tách khỏi bóng đen, còn lạnh và ít phản quang hơn ảnh đích. |
| 16/06, 07, 08 | Đạt | Đối chứng bàn ăn, khay rơi và tường phía đông. Không đổi inox ngoài quầy. |
| 16/09, 10, 11 | Đạt | Đối chứng bếp và kho. Không làm sáng bếp hoặc đồ inox ở đây. |
| 16/12 | Gần đạt | Bê tông sân sau tối hơn R9, thấy vệt ẩm trên nền, tường vẫn sáng hơn đích. |
| 16/13 | Gần đạt | Thấy gỉ dọc đường ghép và mép dưới, gạch hắt sáng dưới quầy bên cạnh. Mặt thùng ít loé hơn GPT. |
| 16/14, 15 | Đạt | Nền lát xa tối hơn, vệt đất và cỏ giữ nguyên. |
| 17/01, 02, 03 | Đạt | Đối chứng ba mặt nhà. Không đổi ánh sáng và vật liệu ở các cửa khác. |
| 17/04 | Gần đạt | Từ ngoài nhìn vào, khung cam và cánh xanh hiện rõ hơn R9 nhưng tông xanh dưới đèn pin nhạt hơn mẫu. |
| 17/05 | Đạt | Đã thấy bề mặt xanh sẫm, viền cam và dấu mòn quanh ô kính, trước đây gần đen. Sàn và khoá vẫn ít hắt sáng hơn GPT. |
| 17/06, 07, 08, 09, 10, 11 | Đạt | Tầng một nhìn về phía cửa thấy viền màu rõ hơn ở 07, quầy và bản đồ vẫn như R9. |
| 17/12–18 | Đạt | Đối chứng hai tầng trên. Không đổi sàn, bàn, giá sách hay ánh đèn. |
| 17/19, 20 | Gần đạt | Dải đất bên hông giữ nguyên, đường qua giảng đường ở 20 đã sẫm hơn, thiếu ánh hắt dài như GPT. |
| 18/01, 02 | Gần đạt | Nhìn từ cửa và từ giường phía tây thấy giấy ở chân ghế và ba lô. Sàn vẫn sáng và gọn hơn mẫu. |
| 18/03, 04 | Gần đạt | Có mảng tróc phía trên cửa phòng tắm và cụm giấy từ quạt tới tủ lạnh. Để trống lối giữa và chỗ nệm rơi nên giấy tập trung hơn GPT. |
| 18/05 | Đạt | Vữa lộ ở tường cao, nắp trần và ô thông gió vẫn nguyên vẹn, không có vật mới bên dưới. |
| 18/06, 07 | Đạt | Vết bong ở chân tường phía trong. Không rải giấy ra lối vào, mặt cửa phía hành lang và tờ nội quy như R9. |
| 18/08 | Gần đạt | Qua cửa phía tây thấy viền quầy inox rõ hơn. Mặt ngoài sáng rộng hơn GPT, đèn pin giữ nguyên. |

### Đối chứng khi tắt MapLook

Mở `build/graphics/anh_t288_off/index.html` để xem từng ảnh hiện trạng và hai lượt chụp `--look=0` của 12 góc. Bốn ảnh 01/15, 06/08, 06/09, 12/05 trùng từng điểm ảnh với hiện trạng. 13/03, 16/05, 16/13, 17/05 có sai khác tuyệt đối trung bình mỗi kênh RGB dưới 0,005 trên thang 255 ở lượt đầu.

Bốn ảnh còn lại có chênh lệch ngay cả khi lặp lại cùng lệnh tắt. Số đo dưới đây không chứng minh trùng từng điểm ảnh ở các góc có chuyển động. Không thấy lớp vữa, giấy, đổi màu hay vật mới lọt vào chế độ tắt. Các bài T-274 và T-288 kiểm thêm trạng thái vật liệu gốc và trường hợp tạo phòng bật rồi tạo phòng tắt trong cùng tiến trình.

| Góc | Hiện trạng với lượt tắt 1 | Giữa hai lượt tắt |
|---|---:|---:|
| 01/01 đèn pin | 0,189 | 0,265 |
| 01/01 đèn tuýp | 2,717 | 2,339 |
| 01/14 | 1,643 | 1,396 |
| 18/04 | 0,289 | 0,322 |

### Kiểm tra

Chạy riêng từng bộ bằng `pwsh tools/test.ps1 -Filter <bộ lọc>` với Godot 4.7.2. Bảng chỉ tính một lần mỗi bộ lọc. Sau khi xếp lại giấy và chỉnh màu cửa, đã chạy lại T-288 trong `levels/test_t28` và a30 trong `levels/test_t267`. Dấu vân tay giữ nguyên `T267_A30_FLOOR4 536397eca4bc3b110eeca2e2bcb3565d 1882`. Không sửa test a30 hay md5.

| Bộ lọc | Nhóm và nội dung | Dòng cuối |
|---|---|---|
| `levels/test_t27` | 1–4 · Các đợt R0 đến R6 | `RESULT: 13 passed, 0 failed` |
| `levels/test_t28` | 1–4 · R7 đến R9, đạo cụ và năm bài mới T-288 | `RESULT: 16 passed, 0 failed` |
| `levels/test_t267` | 1–4 · Dấu vân tay a30 và phòng camera | `RESULT: 8 passed, 0 failed` |
| `levels/test_t250` | 2 · Mô hình cầu thang | `RESULT: 5 passed, 0 failed` |
| `levels/test_t258` | 2 · Tường và lối đi cầu thang chính | `RESULT: 5 passed, 0 failed` |
| `levels/test_t259` | 3 · Vườn hoa | `RESULT: 11 passed, 0 failed` |
| `levels/test_t264` | 1, 3 · Nhà B, vỏ nhà, cây và nền | `RESULT: 18 passed, 0 failed` |
| `levels/test_t263` | 3, 4 · Nhà ăn và vườn | `RESULT: 12 passed, 0 failed` |
| `levels/test_t265` | 4 · Thư viện | `RESULT: 15 passed, 0 failed` |
| `levels/test_t266` | 2, 4 · Phòng 407 chương 4 và phòng bệnh | `RESULT: 15 passed, 0 failed` |
| `levels/test_room407_shell` | 1, 2 · Vỏ phòng, mặt nạ vật liệu và ban công | `RESULT: 15 passed, 0 failed` |
| `levels/test_room407_obstacles` | 1, 4 · Vật cản và đường đi phòng 407 | `RESULT: 5 passed, 0 failed` |
| `core/test_chapter1` | 1, 2 · Chương 1 | `RESULT: 49 passed, 0 failed` |
| `core/test_chapter3` | 2, 3, 4 · Chương 3 | `RESULT: 22 passed, 0 failed` |
| `core/test_chapter4` | 2, 3, 4 · Chương 4 | `RESULT: 15 passed, 0 failed` |
| `smoke` | 1–4 · Nạp các cảnh | `RESULT: 1 passed, 0 failed` |

Tổng 16 bộ lọc, 225 bài đạt, 0 lỗi. Log tại `build/t288/`, trong đó hai lượt cuối kiểm a30 và T-288 là `t267_followup.log` và `t28_followup.log`. Smoke có hai cảnh báo `Light switch has no assigned light.` tại `res://scripts/interaction/light_switch.gd:10` khi nạp riêng từng cảnh, giống T-283. Không có `ERROR` hoặc `SCRIPT ERROR` trong 16 log test.

Đã nhả khoá sau mỗi lượt Godot. `game/default_bus_layout.tres` sạch. Giữ nguyên hai log cũ `capture_pilot.txt`, `walk_canteen.txt` trong `art_source/graphics_upgrade/realistic_map/wave6/survey/` và hai bản chép `game/_probe_tmp/capture_atlas.gd`, `capture_atlas.tscn` có sẵn khi tiếp tục. Hai bản chép trùng nội dung nguồn trong `art_source`. Cả bốn file đều ở ngoài commit.

### Chờ chủ dự án chọn/xem

- Xem 01/14–15 cùng 11/03–05 để duyệt độ sáng phông, sắc vàng và rêu. Các ô vàng nhỏ đã có trong phông T-222 được giữ nguyên, không bật thêm cửa sổ.
- Xem vữa và mép gãy ở 05/08, 06/08–09. Bụi chỉ trải tới trước lối đi. Kiểm tra khi chơi ở cả hai phía đống sập.
- Ba góc lệch rõ là 10/06 và 12/05–06. Giữ tối giữa vườn khi nhìn từ tầng 4, giữ nguyên cỏ quanh hai sân và không bật SSR. Xem thêm độ mòn của đường ở 13/01–03.
- Xem inox và gỉ ở 16/05, 13, màu cửa thư viện từ hai phía 17/04–05 và ba cụm giấy ở 18/04. Ảnh phòng 407 chụp trước lúc nhấc vạt giường. Chờ chủ dự án xem thêm khi nệm đã rơi theo D-187.

### Yêu cầu thay đổi

Không có yêu cầu ngoài phạm vi, không bị chặn. Chưa chơi thử thủ công, không chạy bot, đo FPS, export hay đóng gói. Full test và check do integrator chạy khi tích hợp. Chỉ push nhánh lane B. Theo D-219, chờ danh sách lỗi chơi thử bản `31467bd4` và xử lý xong các lỗi đó trước khi integrator merge.

## Review (integrator, 14/12/2026)

- **Đạt, chờ chủ dự án xem hình.** Đủ bốn nhóm, đúng phạm vi:
  - không sửa file `.tscn`, không thêm đèn, va chạm hay navmesh;
  - mọi thay đổi chạy sau `MapLook.is_on()` (`outdoor_look.apply`, `building_b_look` gọi từ `MapLook`, `library_real` và `room407_look` kiểm công tắc);
  - vật liệu chỉ sửa trên bản sao tại chỗ.
- **Thêm vào:** 4.138 tam giác; hai texture 1024² (khoảng 1,4 MB bộ nhớ hình sau nén). Không đo FPS (D-215).
- `LOOK.shell(_furnished)`: lane B chuyển màu tường phòng 407 từ sửa vật liệu dùng chung sang bản sao gán riêng cho từng phòng. Đây là cùng kiểu lỗi rò T-287 tìm ra, nên đổi như vậy là đúng. `test_t274` được sửa để kiểm từng mặt tường và kiểm vật liệu gốc vẫn nguyên: hợp lý.
- **Integrator xem bảng R9 | T-288 | GPT ở 9 góc chính:**
  - ban công 407, góc 14: dãy nhà sau đọc được;
  - ban công 407, góc 15: tường vàng hơn, có vệt rêu, vẫn xám hơn ảnh GPT;
  - chỗ sập: mép vỡ nhẹ;
  - đường: vết nứt, mảng vá, vạch mòn rõ;
  - ki-ốt đỏ: gỉ và vân kim loại;
  - cửa sau thư viện: thấy rõ cửa xanh, khung cam;
  - giấy chương 4: ít, nhẹ.
- **Gộp thử** với nhánh sửa T-287 `integrator/T-287-merge` (`room407.gd` hai bên sửa chỗ khác nhau): sạch.
- **Merge** sau danh sách lỗi chơi thử (D-219), cùng full test + check bằng `tools/test_parts.ps1`.
