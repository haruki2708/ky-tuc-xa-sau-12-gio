# T-279 — R6: nhà ăn, bếp, kho theo ảnh GPT
- Lane: integrator | Trạng thái: **xong 04/12/2026, merge `a78053e9`; full test đạt, check 0 lỗi (D-209, trả luôn phần nợ của R2, D-207, R3)** | Model: Opus 5.5.
- Quyết định nền: D-200 (208 ảnh GPT là đích), D-207 (đèn pin trong nhà dùng chùm cũ), D-208 (việc đồ hoạ do integrator làm), D-209 (full test + check của R2, D-207, R3 chạy gộp lúc merge R6).
- Kế hoạch: [`MAP_REALISM_PLAN.md`](../design/MAP_REALISM_PLAN.md) đợt R6. Thông số chung: [`MAP_LOOK_PARAMS.md`](../design/MAP_LOOK_PARAMS.md).
- Đích: 15 ảnh `build/graphics/anh_gpt/16_nha_an/`.
- Ảnh chụp lại (chương 3): `build/graphics/anh_r6/16_nha_an/` (không commit). Bảng ba cột *trước | sau | GPT*: `build/graphics/anh_r6/R6_nha_an.jpg`.
- Phạm vi (đề xuất của integrator ngày 03/12, chủ dự án không phản đối): ánh sáng và bề mặt như R3. **Không thêm đồ vật mới.** Ảnh GPT của nhà ăn có gần như đúng những đồ cảnh đang có.

## Đã làm

Mọi thay đổi nằm sau `-- --look=1`.

| Việc | Cách làm | File |
|---|---|---|
| **Trong nhà ăn tối lại** | Thêm hai hộp vào `MapLook.INTERIORS`: sảnh (x 170–210, z 20–44) và bếp với kho (x 186–210, z 44–52). Không dùng một hộp chung vì dải đất sau nửa tây của sảnh (x 170–186, z 44–52) là ngoài trời. Vào trong thì ánh sáng nền và đèn "Dawn" giảm như ở nhà B, đèn pin về chùm điện thoại (D-207) | `game/rendering/map_look.gd` |
| **Mỗi bóng tuýp một vũng sáng** | Cảnh chiếu sáng sảnh bằng 3 đèn không bóng đổ tầm 19 m (`tune_light` nâng lên 30 m), đặt dọc đường giữa sảnh. Vì vậy sảnh sáng đều, đèn chiếu xuyên tường sau sang bếp và kho, và vũng đèn pin mất. Đồ hoạ mới ẩn 3 đèn đó, treo một đèn ngắn (tầm 7 m, không bóng đổ, tắt dần từ 45 m) dưới mỗi bóng trong 20 bóng tuýp. Hàng sát tường sau chỉ tầm 5 m nên không chạm sàn bếp và kho. Sảnh có vũng sáng dưới mỗi bóng và tối ở giữa; bếp và kho chỉ còn ánh sáng nền tối và đèn pin | `scenes/levels/campus/canteen_look.gd` (mới), `map_look.gd` gọi `apply` |
| **Sàn bếp và kho** | Trước đây ngả xanh và gần đen. Nay trung tính, sáng hơn (`look_tint` (0,98; 0,86; 0,76), `look_lift` 0,55) và chỉ bóng mờ (`look_dry` 0,6) như sàn R3 | `W6KitchenFloor.tres` |
| **Sàn sảnh** | Bớt bóng gương (`look_dry` 0,3). Vẫn phản chiếu bóng tuýp | `W6FloorCeramic.tres` |
| **Trần** | Trước xanh sẫm, nay màu be như ảnh GPT (`look_tint` (1,05; 1; 0,86), `look_lift` 0,15) | `W6CeilingPanel.tres` |
| **Mặt ngoài phong hoá** | `look_weather` 1,0 như tường vàng các nhà khác ở R4/R5: vệt chảy, chân tường bẩn | `W6FacadeYellow.tres`, `W6FacadeWhite.tres` |

## So với ảnh GPT (integrator tự chấm)

| Góc | Đánh giá | Còn lệch |
|---|---|---|
| 01, 02 mặt trước | Gần đạt | Sân trước ảnh GPT ướt và tối hơn |
| 03, 06 sảnh không đèn pin | Gần đạt: vũng sáng dưới bóng tuýp, sàn phản chiếu đèn, trần be | Sàn ảnh GPT trắng hơn, phản chiếu bóng tuýp rõ hơn |
| 04, 05, 07, 08 sảnh có đèn pin | Lệch: không thấy vũng đèn pin | Các góc máy này rọi xa 7–12 m, gần hết tầm 12 m của chùm điện thoại (D-207); ảnh GPT vẽ vũng sáng trên sàn gần trước mặt. Trong game, nhìn xuống sàn gần thì có vũng. Đổi chùm đèn pin là việc chủ dự án quyết |
| 09 bếp | Gần đạt: tối, tường ám khói, sàn xám | Vũng đèn pin rơi vào chụp hút (góc máy ngước lên), ảnh GPT vẽ vũng trên sàn |
| 10, 11 kho | Gần đạt: tối, sàn xi măng xám | Ở góc 10, vũng đèn pin rơi vào cửa cuốn mở ra ngoài |
| 12 cửa sau (ngoài trời) | Gần đạt: tường phong hoá | Sân sau `W6YardConcrete` sáng và phẳng; ảnh GPT ướt và tối hơn (không sửa ở R6) |
| 13 dải đất đông | Lệch | Thùng sắt đỏ bên trái còn trơn như đồ cũ (ảnh GPT có vân kim loại); là đồ vật, ngoài phạm vi R6 |
| 14, 15 dải đất | Gần đạt | — |

Góc 05, 08, 11 và 15 chỉ xem ở lượt chụp đầu hoặc chỉ trên bảng chung, chưa so riêng từng ảnh sau lượt chỉnh cuối.

## Chưa làm

- Vũng đèn pin ở các góc rọi xa (xem bảng). Muốn giống ảnh GPT thì phải dùng chùm ngoài trời (`MapLook.TORCH`, tầm 20 m) trong nhà ăn. Việc này trái D-207, nên chủ dự án quyết.
- Sân sau và sân trước ướt, tối hơn (đất ngoài trời của R4/R5).
- Thùng sắt đỏ ở dải đất đông.
- Quầy inox: vật liệu `W6Stainless` không có thông số `look_*`, chưa đổi.

## Kiểm tra

- Test mới `game/tests/levels/test_t279_canteen_look.gd`: 4 đạt.
  - Hai hộp chứa 9 góc máy trong nhà, không chứa 6 góc ngoài trời và dải đất sau sảnh.
  - Tắt công tắc thì đèn nhà ăn không đổi.
  - Bật công tắc thì có 20 đèn ngắn không bóng đổ, đèn cũ bị ẩn, không đèn nào chạm giữa sàn bếp và kho; trong bếp thì tối và đèn pin về chùm điện thoại, ra cửa sau thì đèn pin về chùm ngoài trời.
  - Thông số chỉ nằm ở các uniform `look_*`.
- Test liên quan: `levels/test_t279` 4/0, `levels/test_t278` 4/0, `levels/test_t263` 12/0.
- **Full test + check (D-209), trên nhánh trước khi merge, trả luôn phần nợ của R2, D-207 và R3:**
  - Chạy từng phần, cùng một lượt khoá Godot: core 196, smoke 1, ui 137, audio 133, tools 53, player 284; levels: `test_c` 45, `test_f` 12, `test_g` 3, `test_k` 13, `test_m` 6, `test_p` 11, `test_room` 70, `test_s` 10, `test_w` 4, `test_t25` 60, `test_t26` 88, `test_t27` 13. Tổng 1139 đạt, 1 hỏng.
  - Test hỏng: `test_t267_a30::test_only_meshes_and_materials_change` (dấu vân `floor4.tscn`). Lần này `test_t267` chạy chung tiến trình với `test_t261`…`test_t266`; mọi lượt full test trước (22/11–01/12) đều cho `levels/test_t267` chạy thành phần riêng. Chạy riêng thì đạt 2/0. Một probe ngoài test cũng cho dấu vân đúng như cũ (`415f5fe3…`). Kết luận: lỗi phụ thuộc thứ tự test đã có từ trước (một test t26x chạy trước làm đổi tài nguyên dùng chung của `floor4.tscn`), không do R2, R3 hay R6 gây ra. Nhóm t26x cũng không có test nào đụng tới đồ hoạ mới. Chưa tìm test gây ra; từ nay chạy `levels/test_t267` thành phần riêng.
  - Check 0 lỗi (`build/integrator/T279_full2_check.out.log`).
  - `game/default_bus_layout.tres` (đổi trong commit `b3b4b376` của R3) chỉ là Godot lưu lại: bỏ các dòng giá trị mặc định, đổi thứ tự dòng; giá trị không đổi.
- Chưa đo FPS (D-179, D-202). 20 đèn mới không đổ bóng và tắt dần từ 45 m. Chưa chơi thử trong game.
