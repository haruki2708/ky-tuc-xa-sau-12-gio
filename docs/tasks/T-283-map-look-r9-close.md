# T-283 — R9: khép đợt đồ hoạ theo ảnh GPT
- Lane: **B** (Codex, GPT 6.3 Astra, effort xhigh; D-214) | Trạng thái: **xong 12/12/2026, merge `b1ad0408`; full test 1157 đạt / 0 hỏng, check 0 lỗi; FPS không đo (D-215)** | Nhánh: `lane-b/T-283-map-look-r9-close`.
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

### R9, lane B, 12/12/2026

Nhánh `lane-b/T-283-map-look-r9-close` từ `ec49389` (D-214). Đồ hoạ R0–R8 **bật mặc định** ở cả bốn chương. Đối chiếu bản cũ bằng `godot --path game -- --look=0`. Tham số `--look=1` vẫn dùng được. Không bật SSR, không thay thông số chung về trời, ánh sáng, đèn pin hay vật liệu.

- `game/rendering/map_look.gd` khởi tạo `enabled` bằng `true`, giữ cách đọc đối số trước khi dựng cảnh. Trong `art_source/graphics_upgrade/`, `realistic_map/atlas/capture_atlas.gd` mặc định ghi vào `anh_r9` khi bật, tránh ghi đè cột hiện trạng. Truyền `--out` vẫn ưu tiên tên đã chỉ định. `map_look/fps.gd` lấy nhãn bật/tắt từ `MapLook.is_on()` để tránh báo nhầm chế độ khi thiếu tham số.
- `game/scenes/levels/campus/building_b_look.gd` chỉnh riêng cửa chính nhà B. Kính ít loá, tay nắm và xích bớt phản chiếu. Mẫu xích trên hai tay nắm phía ngoài cao thêm 16 cm, lệch 2 cm dọc theo cửa để thanh đẩy không che hàng mắt xích dưới ở góc 09/06. Đố cửa vẫn che phần lớn ổ khoá khi nhìn từ sảnh. Từ sân thấy đủ hai vòng xích và ổ khoá. Chỉ di chuyển `Chains/Model`. Cả cụm vẫn ẩn khi mở khoá theo truyện.
- `game/scenes/levels/library/library_real.gd` giảm độ bóng của tờ sơ đồ dưới kính để thấy đường giữa ở 17/09. Giữ nguyên hình in, chữ và khung. Cả hai chỉnh sửa trên dùng bản sao vật liệu tại chỗ khi bật công tắc. Không đổi hình học va chạm, navmesh, điểm tương tác, luật chơi, âm thanh, camera hay đèn theo truyện.

### Ảnh và tự chấm

Ảnh lưu ở `build/graphics/anh_r9/` tại lane B, không commit. Mở `index.html` để chọn khu và xem từng ảnh gốc, hoặc mở bảng `R9_<tên thư mục khu>.jpg`. `R9_detail.jpg` so riêng hai chỉnh sửa với R8 (chụp trước khi chỉnh cục bộ) và GPT, kèm hai góc từ sân.

- Chép tạm `capture_atlas.gd` và scene vào `game/_probe_tmp/`. Chạy Godot 4.7.2 từng chương ở nền trước với `--chapter=N --look=1 --out=anh_r9`. Ghép 20 bảng bằng `python -I art_source/graphics_upgrade/map_look/compare.py anh_r9 build/graphics/anh_r9/R9_<khu>.jpg <khu>/`.
- Chương 1 có 71 ảnh, chương 3 có 112, chương 4 có 34. Mỗi lượt báo `0 missing`. Đã chụp lại trọn chương 3 và 4 sau khi chỉnh cửa và sơ đồ. Kiểm đủ 217 ảnh game ở 1920 × 1080 và 208 ảnh chuẩn D-200. Số 218 và 212 trong card tính cả `PROMPT_GPT.html` và `TIEN_DO_TAO_ANH.txt`. Có ba ảnh phụ `_gpt_b`. Chín góc đèn pin khu 01 không thuộc bộ 208 ảnh nên để trống cột GPT. Đã kiểm tra 687 liên kết trong mục lục, không có đường dẫn hỏng.
- Chấm theo từng khu, có ghi riêng góc lệch trong khu. **5 đạt, 14 gần đạt, 1 lệch**.

| Khu | Góc | Mức | Đối chiếu |
|---|---:|---|---|
| 01 · Phòng 407, chương 1 | 25 | Gần đạt | Tủ sơn, mùng và tường ố rõ. Đèn tuýp sáng hơn mẫu, dãy nhà và mặt tường nhìn từ ban công 14–15 còn tối, xám. |
| 02 · Hành lang tầng 4 | 13 | Gần đạt | Bàn trực 06–09 và đồ phơi rõ. Sàn ít phản sáng. Góc 13 bị tấm đồ phơi che nhà A, vẫn như cảnh gốc. |
| 03 · Nhà vệ sinh tầng 4 | 7 | Gần đạt | Cửa buồng và gạch xanh ngọc, gương phản chiếu đúng. Sàn ít bóng, máng rửa 03 và 06 tối hơn mẫu. |
| 04 · Phòng 401–406, 408 | 15 | Đạt | Từng phòng có vùng sáng riêng, thấy mùng, giường và bàn kể cả 406, 408. Mép cửa và ban công tối hơn. |
| 05 · Cầu thang chính | 8 | Gần đạt | Thấy tay vịn, bậc, chân tường tróc. Đầu nhịp 02–03 và bậc ngoài chùm đèn pin tối hơn. |
| 06 · Cầu thang thoát hiểm | 10 | Gần đạt | Thấy tay nắm, lối rẽ, vết nứt và đống bê tông ở 08. Thiếu mảng sàn vỡ lớn, rìa trần còn nguyên. |
| 07 · Tầng 3 | 7 | Gần đạt | Đường phản sáng giữa hành lang và mảng sơn tróc có đủ. Hướng từ đông 02 và trong phòng 06 tối hơn. |
| 08 · Tầng 2 | 7 | Đạt | Đúng tủ xanh ở 203, lối giữa tủ và giường trống, cửa 207 nhìn ra hành lang. Cuối hành lang tối hơn. |
| 09 · Sảnh và phòng quản lý | 13 | Gần đạt | Giữ bố cục bảng, hộp chìa, đồng hồ, phích theo 01. Lối khom 10–11 thông. Góc 06 thấy xích rõ hơn, một phần còn khuất sau đố cửa. |
| 10 · Vườn hoa | 8 | Gần đạt | Đèn, bồn, ghế và lối đi rõ ở tầm mắt. Góc 06 từ trong nhà B nhìn xuống tối hơn hẳn, nhất là mặt nhà A. |
| 11 · Mặt ngoài nhà B | 5 | Đạt | Thấy rõ dãy ban công, đèn ấm và vệt loang trên tường vàng. Dưới mái ít rêu, chân tường ít ướt. |
| 12 · Nhà A, giảng đường, nhà thể chất | 7 | Gần đạt | Khớp khối nhà và màu tường. Sân 03, 05, 06 lát gạch xen cỏ. Ảnh GPT là nền bê tông ướt. Giữ trạng thái cửa sổ theo truyện. |
| 13 · Đường, cây và hàng rào | 10 | Gần đạt | Đại lộ và tán cây có chiều sâu. Ở 05–06 và 09–10 vũng đèn pin trên cỏ yếu. Đường 07 thiếu quầng đèn phía xa. |
| 14 · Sân vận động | 11 | Lệch | Sân, mái khán đài và gầm khán đài 02–08, 11 tối hơn ảnh GPT rõ rệt. Giữ tối tới lúc bật đèn pha theo D-204. |
| 15 · Cổng trường | 11 | Gần đạt | Đọc được biển, rào chắn, chốt và cọc. Sân ít ướt, không có vòm và đèn ngoài hàng rào như ảnh. |
| 16 · Nhà ăn, bếp, kho | 15 | Gần đạt | Tách được sảnh, bếp, kho. 04–05, 07–08 rọi xa nên vũng sáng yếu theo D-210. Thùng đỏ 13 còn trơn. |
| 17 · Thư viện | 20 | Gần đạt | Thấy sàn và kệ cả ba tầng. Cửa sau nhìn từ trong 05, cầu thang 11 và bàn đọc 14 còn tối. Giảm loá trên sơ đồ 09. |
| 18 · Phòng 407, chương 4 | 8 | Gần đạt | Chăn áo bừa đúng trạng thái trước khi tìm. 07 nhìn từ hành lang sáng đều hơn mẫu, 08 thấy lối tây nhà ăn. |
| 19 · CCTV | 11 | Đạt | Phân biệt được cả năm phòng và hành lang. 106 còn quầng vàng rộng, sàn hành lang 405–407 ít phản sáng. |
| 20 · Phòng bệnh | 6 | Đạt | Hai kết khác nhau ở thẻ và chăn gấp, thấy hai bóng y tá. Giữ ánh sáng riêng D-167, cửa sổ trắng hơn mẫu. |

### Kiểm tra

**Các test cũ đã sửa.** Khi chuyển mặc định sang bật, bốn bài dưới đây thất bại do so ánh sáng mới với mốc cũ. Trong `game/tests/levels/`, lưu trạng thái từ `MapLook.is_on()`, tắt riêng lúc dựng cảnh gốc rồi khôi phục. Giữ nguyên mọi phép so sánh, kể cả số đèn và dấu vân tay va chạm.

| File | Bài kiểm tra | Mốc gốc cần giữ |
|---|---|---|
| `test_t256_floor4_rest.gd` | `test_washroom_colliders_and_nodes_are_main_s` | Đèn nhà vệ sinh trước R2 |
| `test_t256_floor4_rest.gd` | `test_cctv_corridor_set_is_real_and_keeps_its_contract` | Đèn tuýp hành lang CCTV trước R8 |
| `test_t259_garden.gd` | `test_light_copy_only_in_chapters_one_and_two` | Năng lượng đèn đường xa, phông vườn chưa có sáu đèn R2 |
| `test_t267_cctv.gd` | `test_rooms_keep_main_s_colliders_cameras_and_markers` | Năng lượng và tầm chiếu đèn từng phòng CCTV trước R8 |

**Test mới** trong `test_t283_map_look.gd` chạy riêng với cả ba cách khởi động (không tham số, `--look=0`, `--look=1`). Mỗi lượt `RESULT: 3 passed, 0 failed`.

- Kiểm tra chế độ thật khi dựng nhà B, đồ T-281, vị trí xích, vật liệu kính gốc và khi bật, xích ẩn theo cụm khi mở khoá, lối đi khi mở cửa. Kiểm tra sơ đồ vẫn dùng hình in cũ và chỉ đổi vật liệu tại chỗ.
- Bài chuyển sáng bật đồ hoạ mới và đặt camera ở hai phía sảnh nhà B, cửa trước và cửa tây nhà ăn, cửa kho, cửa thư viện. Kiểm tra lúc bắt đầu, giữa và cuối 0,6 giây theo cả hai chiều. Ánh sáng nền đi từ 0,78 qua 0,52 tới 0,26 và đèn pin từ 20 qua 16 tới 12 m khi vào nhà. Hành lang tầng 4 chương 4 vẫn là trong nhà, vào 407 dùng lại ánh sáng riêng R1 rồi trở về hành lang.

**Đối chiếu chế độ.** Chụp riêng 08/04, 09/05–06, 17/09 và 18/07 vào `anh_r9_default` và `anh_r9_off`. Đo sai khác tuyệt đối trung bình trên các kênh RGB của từng ảnh, thang 255.

- Mặc định so với `--look=1` lệch nhiều nhất 0,0646/255. So `--look=0` với ảnh hiện trạng, 08/04 và 17/09 trùng từng điểm ảnh. Ba góc còn lại lệch tối đa 0,116903/255, rõ nhất ở sân phía ngoài cửa nhà B. Không coi cả năm góc là trùng tuyệt đối.
- Ở 17/09, tỉ lệ điểm ảnh có mức xám từ 250/255 trở lên giảm từ 6,797% xuống 0,405% sau khi chỉnh giấy, ảnh GPT là 0,257%. So với `anh_r8`, cả 11 góc CCTV và 6 góc phòng bệnh của R9 trùng từng điểm ảnh.

**Kiểm tra bàn giao** bằng `pwsh tools/test.ps1 -Filter <bộ lọc>` dưới khoá Lượt Godot. Tổng **100/100**. Kết quả đã gồm ba bài T-283, không cộng lại các lượt kiểm tra tham số. Log cục bộ trong `build/t283/`.

| Bộ lọc | Kết quả |
|---|---|
| `levels/test_t28` | `RESULT: 11 passed, 0 failed` |
| `levels/test_t27` | `RESULT: 13 passed, 0 failed` |
| `levels/test_t256` | `RESULT: 9 passed, 0 failed` |
| `levels/test_t259` | `RESULT: 11 passed, 0 failed` |
| `levels/test_t267` | `RESULT: 8 passed, 0 failed` |
| `levels/test_t253` | `RESULT: 9 passed, 0 failed` |
| `core/test_chapter3` | `RESULT: 22 passed, 0 failed` |
| `core/test_chapter4` | `RESULT: 15 passed, 0 failed` |
| `smoke` | `RESULT: 1 passed, 0 failed` |
| `core/test_hospital_light` | `RESULT: 1 passed, 0 failed` |

Khi rà ảnh hưởng của việc bật mặc định, 19 nhóm khác đạt 174/174 qua runner headless theo từng bộ lọc `levels/test_…` (log `discovery_levels_test_*.log`). Gồm `t250`, `t251`, `t254`, `t255`, `t258`, `t261` tới `t266`, `room407_playable_furnished`, `corridor_g5`, `ch1v2`, `campus`, `floor4`, `wide`, `ch4_environment` và `mirror`. Bốn lỗi gốc của ba nhóm T-256, T-259 và T-267 đã được kiểm tra lại ở bảng trên.

Smoke có hai cảnh báo `Light switch has no assigned light.` ở `res://scripts/interaction/light_switch.gd:10` khi nạp từng scene riêng lẻ. Không có `ERROR` hay `SCRIPT ERROR` trong 10 log bàn giao. Không sửa công tắc thuộc lane A. Đã nhả khoá Godot và giữ nguyên hai log cũ của T-263 ngoài Git.

### Chơi thử (D-176)

1. Chương 1–2, đứng trong 407 lúc bật, nhấp nháy và tắt đèn tuýp. Rọi đèn pin vào nhà tắm. Xem ban công 01/14–15, góc đồ phơi 02/13, bàn trực và ánh sáng trên nhân vật ở ngưỡng cửa các phòng 401–406, 408.
2. Chương 3, xuống hai cầu thang tới 203, kiểm tra tủ xanh không lấn tuyến cứu Minh Nhật. Qua sảnh 103–104 xem bảng tin, hộp chìa, đồng hồ, bàn, giấy và phích. Xem xích từ hai phía cửa chính. Qua phòng 101 xem tủ, bảng giấy, hộp chìa và đồng hồ rồi khom qua cửa sổ. Quan sát chuyển sáng giữa sảnh và sân.
3. Đi từ vườn ra đường, thử đèn pin ở hàng rào và mái che (13/05–06, 09–10). Tại sân vận động (khu lệch 14/02–08 và 11), nhìn đường chạy, khung thành và gầm khán đài trước và sau khi đèn pha bật. Kiểm tra chốt bảo vệ và lối sang nhà ăn.
4. Qua cửa trước nhà ăn, bếp, kho rồi cửa sau. Nhìn lại từ ngoài, kiểm tra độ sáng và tầm đèn pin đổi dần ở ngưỡng cửa. Kiểm tra chùm đèn khi rọi gần và xa ở 16/04–05, 07–08 và thùng đỏ 16/13. Chương 4 kiểm tra thêm cửa tây 18/08.
5. Chương 4, mở cửa sau thư viện, bước vào rồi lùi ra, xem có đổi sáng đột ngột không. Đọc sơ đồ 17/09 dưới đèn pin, xem cầu thang, bàn đọc và sàn tầng 3. Tại 18/07 đi qua lại giữa hành lang và 407, theo dõi độ sáng trên giấy ở cửa và chùm đèn pin. Kiểm tra đồ bừa trước và sau khi tìm.
6. Xem camera trên điện thoại, nhất là số trên cửa và phòng 310 ở chương 2. Cuối chương 4 kiểm hai kết, góc ngước, hai bóng trên rèm, tên trên ba thẻ và hai giường trống khi ở lại một mình.

### Còn lại

**FPS chưa đo.** D-214 còn chờ chủ dự án cho phép qua integrator. Chưa có số R9 để kết luận ngưỡng trung bình 60 FPS ở 1080p. Chỉ kiểm tra nạp script trong scene tạm có autoload của game, không chạy phép đo. Không chạy bot, không export, không đóng gói. Full test, check và bản chơi do integrator làm khi merge. Chưa chơi tay. Đã dọn các file chụp và kiểm tra tạm ở `game/_probe_tmp/`.

**Yêu cầu thay đổi** ngoài lane B chỉ có tài liệu và chú thích. Nhờ integrator cập nhật dòng công tắc trong `docs/design/MAP_LOOK_PARAMS.md` và chú thích đầu `game/scenes/main/chapter1_main.gd` từ mặc định tắt sang bật, tắt bằng `--look=0`. Không có vướng mắc khác.

## Review (integrator, 12/12/2026)
- **Đạt.** Đồ hoạ mới bật mặc định bằng `MapLook.enabled := true`, tắt bằng `--look=0`. Hai chỉnh tại chỗ (kính và xích cửa nhà B, sơ đồ thư viện) chỉ chạy khi bật. Bốn test cũ đo mốc gốc bằng cách tạm tắt công tắc rồi trả lại; phép so sánh giữ nguyên.
- Tự chấm 20 khu: 5 đạt, 14 gần đạt, 1 lệch (sân vận động tối theo D-204). Chủ dự án xem ảnh (`lane-b2/build/graphics/anh_r9/index.html`) và duyệt (D-215).
- Full test trên nhánh gộp: lượt nền bị Claude Code dừng vì thiếu RAM sau `levels/test_t263` (1088 đạt / 0 hỏng); chạy nốt năm nhóm ở nền trước (69 đạt / 0 hỏng). Tổng **1157 đạt / 0 hỏng**; check **0 lỗi** (`build/integrator/T283_full.log`, `T283_rest.log`, `T283_check.out.log`).
- FPS không đo theo chủ dự án (D-215); xem các chỗ có thể giật trong lượt chơi thử.
