# T-275 — R4: ngoài trời theo ảnh GPT (trời, đường, đèn đường, cỏ, mặt ngoài các nhà)
- Lane: integrator | Trạng thái: **xong 29/11/2026: lượt 1 merge `63a47b3c`, lượt 2 (cây phượng) merge `3f99b4ca`; full test 1114 đạt / 0 hỏng, check 0 lỗi** | Model: Mythos 5.2 high.
- Nhánh: `integrator/T-275-map-look-r4-outdoor`.
- Quyết định nền: D-200 (208 ảnh GPT là đích), D-203 (integrator làm ngoài trời, tự duyệt theo ảnh GPT; mọi thay đổi sau công tắc `--look=1`). Chủ dự án giao 29/11: "ok thế bạn làm R4 đi".
- Kế hoạch: [`MAP_REALISM_PLAN.md`](../design/MAP_REALISM_PLAN.md) đợt R4. Thông số chung: [`MAP_LOOK_PARAMS.md`](../design/MAP_LOOK_PARAMS.md).
- Đích: 22 ảnh `build/graphics/anh_gpt/` khu `11_nha_B_mat_ngoai` (5), `12_nha_A_giang_duong_nha_the_chat` (7), `13_duong_cay_hang_rao` (10).
- Ảnh chụp lại: `build/graphics/anh_r4/` (không commit). Bảng ba cột *trước | sau | GPT*: `R4_nha.jpg` (12 góc mặt ngoài các nhà), `R4_duong.jpg` (10 góc đường, cây, rào).

## Lượt 1 đã làm

Mọi thay đổi nằm sau `-- --look=1`. Tắt công tắc: chụp lại 7 góc (chương 1 và 3), lệch trung bình so với ảnh hiện trạng ≤ 0,05/255.

| Việc | Cách làm | File |
|---|---|---|
| **Đèn đường** | Trước chỉ 6/21 cột có đèn, màu cam, yếu. Nay mỗi cột một đèn không bóng tại chao đèn (cao 6,9 m, ra 1,475 m theo cần): màu (1; 0,94; 0,82), mạnh 3,4, tầm 22 m, mờ dần từ 75 m. Đèn có sẵn ở `Props/Lights` trùng cột thì đổi theo; hai đèn nhấp nháy giữ độ mạnh riêng (`campus/flicker.gd`) | `map_look.gd` (`_street_lights`) |
| **Ngoài trời sáng hơn** | Chương 3–4: sáng nền 0,62 → 0,78, phơi sáng 1,05 → 1,2, bão hoà 0,93 → 1,0. Ảnh GPT để sân, cỏ, mặt nhà sáng hơn bản R0 | `map_look.gd` (`WORLDS`) |
| **Mặt đường nhựa** | Biến `look_lift` theo từng vật liệu: `W7Asphalt` sáng thêm 90% (xám, không đen). Mặt thô (nhựa, gạch lát) ít đọng nước hơn gạch men | `room407_shell.gdshader`, `W7Asphalt.tres` |
| **Cỏ** | Shader cỏ nhận `look_age`: cỏ nhạt và ngả ô-liu (× 1,7; 1,6; 1,2) | `wave3/materials/ground_blend.gdshader` |
| **Tường ngoài trời** | Biến `look_weather` theo từng vật liệu: bạc màu từng mảng, vệt nước chảy thưa, chân tường bẩn (1,3 m trên mặt đất y = −9,9). Bật cho `W7WallYellow`, `W7WallPale`, `W7Concrete`, `W7Trim`, `F4Exterior` | `room407_shell.gdshader`, 5 file `.tres` |
| **Đèn pin** | Để vũng sáng tới được bãi cỏ cách 8–12 m: tắt dần 1,25 → 0,25, tầm 14 → 20 m, mạnh 1,9 → 0,7. Ở 3 m sáng như cũ; đo 6 góc trong nhà của chương 1, độ sáng trung bình lệch dưới 5% so với ảnh đã duyệt. **Trong phòng 407 giữ tắt dần 1,25 đã duyệt** (`_process` chuyển trong 0,35 giây ở cửa); 5 góc phòng 407 trùng ảnh đã duyệt | `map_look.gd` (`TORCH`, `_process`) |
| **Ánh "Dawn"** | Phản chiếu 0,12 → 0,04: hết vệt chói trên đường ướt | `map_look.gd` |

## So với ảnh GPT (integrator tự chấm)

| Nhóm | Đã gần | Còn lệch |
|---|---|---|
| Đường (13: 01–03, 07) | Mặt đường xám có vũng sáng đèn, cột đèn sáng nối nhau, cỏ hai bên thấy được | Vạch sơn còn trắng gắt; đường chưa có vết nứt và mảng vá rõ như ảnh |
| Cây (13: 01–05, 09–10) | Phượng: tán có tầng, thấy từng tàu lá, hoa thành chùm (lượt 2). Lá mọi cây nhạt và ngả ô-liu hơn | Bàng và xà cừ giữ hình cũ (đã gần ảnh GPT); thân cây chưa có địa y, rêu như ảnh |
| Đèn pin ngoài trời (13: 05, 06, 09, 10) | Có vũng sáng mờ | **Vũng sáng yếu hơn ảnh GPT nhiều.** Ảnh GPT có đèn pin thì nền tối hẳn; ảnh không đèn pin thì nền sáng. Game chỉ có một mức nền. Đã chọn nền sáng (thấy được bóng người từ xa); muốn vũng đèn pin rõ thì phải hạ nền hoặc cho đèn pin mạnh hơn ngoài trời. Chờ chủ dự án chọn |
| Mặt nhà (11, 12) | Bạc màu, vệt chảy, chân tường bẩn; nhà B mặt sau có đèn đường chiếu | Ảnh GPT có rêu đen dày dưới mái và ban công, ô văng bê tông mục; cửa sổ sáng đèn (không làm: đổi nghĩa truyện) |
| Mặt đất quanh nhà (12: 03, 05, 06) | Cỏ thấy được | Ảnh GPT có sân bê tông ướt phản chiếu mặt nhà; game là cỏ và gạch lát khô hơn |

Các khu chưa tới lượt (vườn, sân vận động, cổng, nhà ăn, thư viện, sảnh, cầu thang) chụp thử không vỡ hình. Sân vận động còn tối: cỏ sân dùng vật liệu khác (R5).

## Điều chủ dự án nên biết

- **Cả 21 cột đèn đường đều sáng** khi bật công tắc. Trước đây 15 cột tắt. Ảnh GPT cho thấy các cột đều sáng. Việc này làm khuôn viên dễ nhìn hơn; luật chơi (vùng phát hiện của bảo vệ, xác sống) không dựa vào ánh sáng nên không đổi.
- Chưa đo FPS (D-179, D-202). 15 đèn mới không có bóng đổ, có mờ dần theo khoảng cách.

## Chưa làm

- Vết nứt, mảng vá mặt đường; vạch sơn mòn.
- Sân bê tông ướt quanh giảng đường và nhà thể chất.

## Kiểm tra

- Full test 1114 đạt / 0 hỏng (9 phần chạy ở nền trước, log `build/integrator/T275_p*.log`).
- Check 0 lỗi (`build/integrator/T275_check.log`).
- Tắt công tắc: 7 góc trùng ảnh hiện trạng. Phòng 407: 5 góc trùng ảnh R0 đã duyệt.
- Chưa đo FPS. Chưa chơi thử trong game.

## Lượt 2 (29/11): cây

Xem kỹ ảnh thì cành và thân đã ổn; chỗ lệch là lá. Bàng và xà cừ đã gần ảnh GPT, chỉ cần đổi màu lá. Phượng lệch nhiều nhất nên dựng lại.

| Việc | Cách làm | File |
|---|---|---|
| Màu lá mọi cây | Shader lá nhận `look_age`: phần xanh nhạt đi 40% và ngả ô-liu (× 1,05; 1,02; 0,78); hoa giữ màu | `wave3/materials/foliage.gdshader` |
| Bộ lá phượng mới | Vẽ bằng code: mỗi ô 1–2 tàu lá, lá chét to gấp ba, có khe hở giữa các nhánh. Bộ cũ vẽ lá đúng cỡ thật nên nhìn xa thành một mảng lốm đốm | `leaf_phuong_look.png`, `map_look/r4/make_r4_textures.py`; `W7LeafPhuong.tres` (`look_albedo_tex`) |
| Cây phượng mới | Dựng bằng Blender: nửa số tấm lá (233 thay cho hơn 360), mỗi tấm nghiêng một kiểu và rủ ở ngọn, thêm tầng lá thưa bên dưới, hoa thành chùm phía trên. Thân, cành, bốn phần (Bark, Leaves, LeavesMid, Far) và vật liệu như cũ; dưới 3 m chỉ có thân | `wave7/tree_phuong_look.glb`, `map_look/r4/build_r4_trees.py` |
| Đổi cây theo công tắc | `rest_real.gd` dùng file `_look` khi `MapLook.is_on()`; hàm này đọc công tắc cho các cảnh dựng trước khi node `MapLook` sẵn sàng | `campus/rest_real.gd`, `map_look.gd` |

Tắt công tắc: 4 góc có cây trùng ảnh hiện trạng (lệch ≤ 0,004/255).

Kiểm tra lượt 2: full test 1114 đạt / 0 hỏng (log `build/integrator/T275b_p*.log`), check 0 lỗi (`build/integrator/T275b_check.log`).
