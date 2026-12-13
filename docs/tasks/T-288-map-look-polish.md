# T-288 — Đánh bóng đồ hoạ: các chỗ còn lệch so với ảnh GPT sau R9
- Lane: **B** (Codex, GPT 6.3 Astra, effort xhigh; D-211, D-219) | Trạng thái: **giao 14/12/2026** | Nhánh: `lane-b/T-288-map-look-polish`.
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

### Lane B · 14/12/2026 · đợt 1

Nhánh `lane-b/T-288-map-look-polish` từ `a057c19e`. Commit mới trên main `d970be90` chỉ cập nhật bàn giao và trạng thái. Không rebase.

**1 · Ban công.** Trong `room407_look.gd` chỉnh riêng mặt nhà và gờ bê tông của phông xa, giữ hai vật liệu cửa sổ như cũ, kể cả các ô đã có sẵn trong phông T-222. Tường ban công vàng, vệt ẩm xanh, bù sáng riêng vách chia quay lưng về đèn. Không thêm đèn, tam giác hay texture (0 B). `room407.gd` truyền vỏ phòng vào hàm tạo bản sao cục bộ. T-274 nay kiểm từng bề mặt tường và kiểm bản gốc trong bộ nhớ vẫn nguyên. T-288 dựng lần lượt phòng bật rồi tắt, kiểm vách, phông và kính. `map_look/compare.py` nhận `--before=anh_r9`, mặc định vẫn là `anh_hien_trang`. Lúc push nhóm 1, đang chờ lượt Godot của lane C để thử và chụp.

**2 · Vữa và chỗ sập.** `rendering/plaster_loss_look.gd` và shader cùng tên tạo lớp vữa chỉ trên đúng mặt tường, gắn vào bản sao vật liệu trong `room407_look.gd` và `campus/building_b_look.gd`. Không chiếu decal lên đồ vật. `art_source/graphics_upgrade/map_look/t288/make_plaster.py` tạo `wave1/plaster_loss_look.png` 1024² từ nhiễu có hạt giống cố định (2.845.629 B, nhập S3TC kèm mipmap 699.116 B). `build_breaks.py` chạy Blender 5.2.2 tạo `wave1/stair_breaks_look.glb` 421.964 B, dùng lại bê tông R3. Nguồn trong `game/assets/models/graphics_pilot/realistic_map/CREDITS.md`. Hai mép tầng trên 636 tam giác mỗi bên, tấm gãy và rìa đống dưới 1.440, vụn 1.392, bụi 2, tổng 4.106 tam giác mới. Vữa dùng thêm lượt vẽ trên lưới có sẵn. Khối chặn, bậc và đường đi giữ nguyên. Vụn và bụi sàn tầng 2 ở z < 0,32 m, x < 46,5 m. Test mới kiểm các giới hạn đó và hai trạng thái công tắc.

Lúc thử nhóm 1, phông xa sáng phẳng nên thay bằng `rendering/balcony_masonry_look.gdshader` để phần thụt vào tối hơn mặt lan can. T-267 chạy riêng sau nhóm 1 đạt `RESULT: 8 passed, 0 failed`. Đang hoàn thiện đối chiếu ảnh và kiểm tra các nhóm tiếp.

**3 · Ngoài trời.** `campus/outdoor_look.gd`, `rest_real.gd`, `garden_real.gd`, `canteen_real.gd` và ba shader `road_wear_look`, `paving_look`, `bark_look`. Đường W7 có khe nứt và vá, vạch sơn mòn. `make_road.py` tạo mặt nạ 1024², `wave7/road_wear_look.png` 1.444.886 B (S3TC và mipmap 699.116 B), ghi nguồn cùng nhóm 2. Thêm 0 tam giác. Trộn lớp ướt theo nhiễu R0 trên gạch vườn, sân nhà ăn và phần z ≥ 80 m của W7Pavers để loại sân nhà A. Giữ cỏ, hình cây, đèn và SSR như cũ. Chỉ ba loại thân cây W7 nhận rêu và địa y. Dùng bản sao cục bộ, không ghi vào tài nguyên gốc. Kiểm thử tắt và bật với các GLB nền, kể cả cỏ. `levels/test_t27` đã đạt `RESULT: 13 passed, 0 failed`. Đang đợi lượt ảnh ngoài trời.

**4 · Đồ lẻ.** Trong `campus/outdoor_look.gd` và `kiosk_look.gdshader` chỉ phủ gỉ lên ô (6,3) của W7Palette dưới Props_2_0, tức 24 đỉnh thân đỏ của ki-ốt đông. `campus/canteen_look.gd` và `counter_look.gdshader` dùng màu và độ nhám riêng cho inox ở Real/Counter. Bàn, khay rơi, bồn nước và phòng bệnh vẫn dùng W6Stainless gốc. `library/library_real.gd` chỉ đổi vật liệu cục bộ trên BackFrame và BackLeaf, giữ kính và phần cơ khí. `room407_look.gd` và `notebook_pages_look.gdshader` vẽ 16 tờ giấy kẻ dòng trống ở chương 4, gộp thành một lưới 32 tam giác, cách sàn 2–3,8 mm, không đổ bóng, không thêm va chạm. Texture thêm 0 B, nguồn dùng lại ghi trong CREDITS. Tổng hình học mới cả bốn nhóm là 4.138 tam giác. Test T-288 kiểm từng tờ so với vùng nệm rơi, chiếu, cửa, điểm xuất phát, các marker vạt giường và chỗ tìm. Chờ hoàn tất kiểm ảnh và các bộ lọc test.
