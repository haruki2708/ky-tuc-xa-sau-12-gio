# T-278 — R3: hai cầu thang, tầng 3, tầng 2, sảnh tầng 1 của nhà B theo ảnh GPT
- Lane: integrator | Trạng thái: **xong 03/12/2026, merge `82f094ed`; test liên quan 124 đạt / 0 hỏng, check 0 lỗi; chưa full test** | Model: Fable 5.2.
- Nhánh: `integrator/T-278-map-look-r3-building-b`.
- Quyết định nền: D-200 (208 ảnh GPT là đích), D-207 (đèn pin trong nhà dùng chùm cũ), D-208 (việc đồ hoạ, không chỉ ánh sáng, do integrator làm; R3 do integrator làm). Chủ dự án 03/12: "tôi sẽ cho bạn làm, những task gì liên quan đến đồ hoạ (không chỉ mình ánh sáng) thì sẽ cho bạn làm cho tối ưu đồ hoạ".
- Kế hoạch: [`MAP_REALISM_PLAN.md`](../design/MAP_REALISM_PLAN.md) đợt R3. Thông số chung: [`MAP_LOOK_PARAMS.md`](../design/MAP_LOOK_PARAMS.md).
- Đích: 46 ảnh `build/graphics/anh_gpt/` khu `05_cau_thang_chinh` (8), `06_cau_thang_thoat_hiem` (10), `07_tang_3` (8), `08_tang_2` (7), `09_tang_1_sanh` (13).
- Ảnh chụp lại (chương 3): `build/graphics/anh_r3/` (không commit). Bảng ba cột *trước | sau | GPT*: `R3_cau_thang_chinh.jpg`, `R3_cau_thang_thoat_hiem.jpg`, `R3_tang_3.jpg`, `R3_tang_2.jpg`, `R3_tang_1_sanh.jpg`.
- Phạm vi integrator tự đặt (chủ dự án chưa trả lời riêng): ánh sáng, bề mặt, đống đổ nát. **Không thêm đồ vật mới.**

## Đã làm

Mọi thay đổi nằm sau `-- --look=1`.

| Việc | Cách làm | File |
|---|---|---|
| **Trong nhà B tối lại** | Thế giới "campus" (chương 3–4) được chỉnh sáng cho ngoài trời: ánh sáng nền 0,78 và đèn "Dawn" không có bóng đổ, nên trong nhà mọi bức tường sáng đều, mất vũng đèn pin. Nay khi camera ở trong hộp nhà B (`MapLook.INTERIORS`), ánh sáng nền xuống 0,26 và "Dawn" còn 12%, chuyển trong 0,6 giây khi đi qua cửa. Camera bị đặt thẳng vào chỗ mới (xa hơn 3 m trong một khung hình) thì đổi ngay, không chuyển dần. Đứng trong nhà nhìn ra, sân chỉ còn sáng nhờ cột đèn, như ảnh GPT | `game/rendering/map_look.gd` |
| **Đèn pin trong nhà B** | Trong hộp nhà B, đèn pin về chùm của điện thoại (mạnh 1,5, góc 28°, tầm 12 m, D-207), giữ màu vàng ấm; ra ngoài trời lại là chùm R4. Chùm gốc của đèn pin được lưu trước khi `TORCH` ghi đè | `map_look.gd` |
| **Phòng 407 ở chương 4 giữ như R1** | Phòng 407 nằm trong hộp nhà B, nhưng không tính là "trong nhà" ở đây: ánh sáng phòng đã được duyệt ở R1 (D-206) | `map_look.gd` |
| **Chân tường xanh đậm, sơn tróc** | Shader vỏ nhà nhận ba thông số mới chỉ dùng cho đồ hoạ mới: `look_tint` (nhuộm lại màu sơn), `look_chips` (mảng sơn tróc theo toạ độ thế giới), `look_bare` (màu vữa lộ ra). Chân tường cầu thang và hành lang: nhuộm (0,35; 0,62; 0,46), tróc 1,0 | `room407_shell.gdshader`, `W1StairDado.tres`, `W2HallDado.tres` |
| **Sàn sẫm, bóng mờ** | Sàn mài cầu thang và sàn hành lang: nhuộm ấm (0,9; 0,87; 0,82), `look_lift` −0,3, và thông số mới `look_dry` 0,5 (nhận một nửa độ ướt: bóng rộng và mềm, không thành gương) | `W1Terrazzo.tres`, `W2HallFloor.tres` |
| **Đống đổ nát** | Ba đống gạch vụn (chỗ sập cầu thang thoát hiểm, lối lên tầng 5 bị chặn ở hai cầu thang) vốn ghép từ khoảng 100–250 mảnh ít mặt, trông như giấy vò. Dựng lại bằng Blender: giữ nguyên chỗ từng mảnh, thay bằng khối bê tông vỡ (khối góc cạnh, mảnh sàn dẹt, vụn nhỏ chen giữa), mặt gồ ghề. Bậc thang, thép chờ trong đống giữ nguyên. Đồ hoạ mới ẩn nút cũ và vẽ mô hình mới ở đúng chỗ đó; khối va chạm của cảnh không đổi | `scenes/levels/campus/building_b_look.gd`, ba file `*_look.glb` của wave1 |
| **Bê tông vỡ** | Vật liệu mới `W1RubbleLook` với ba ảnh texture 1024 px vẽ bằng code (nền xi măng xám, đá dăm lộ ra, lỗ rỗ, bụi), không dùng ảnh quét hay ảnh AI | `wave1/materials/W1RubbleLook.tres`, `assets/textures/.../wave1/rubble_concrete_look_*.png` |

Script dựng lại: `art_source/graphics_upgrade/map_look/r3/build_r3_rubble.py` (Blender, chạy không giao diện) và `make_r3_textures.py`.

Số tam giác của ba đống mới: 53.798 (chỗ sập), 24.288 và 23.432 (hai lối lên bị chặn). Đống cũ: 5.644 và khoảng 4.100.

## So với ảnh GPT (integrator tự chấm)

| Khu | Đã gần | Còn lệch |
|---|---|---|
| Cầu thang chính, cầu thang thoát hiểm | Tối, thấy rõ vũng đèn pin; chân tường xanh đậm có vết tróc; bậc và chiếu nghỉ sẫm, bóng mờ | Ảnh GPT sáng hơn một chút ở vùng ngoài vũng đèn pin; mảng vữa bong lớn trên tường chưa có |
| Chỗ sập | Đống đổ nát là bê tông vỡ có vân, không còn là mảnh giấy | Ảnh GPT có tấm sàn lớn gãy, mép tường và trần vỡ quanh đống, bụi và vụn rơi ra sàn; của ta chỉ là đống mảnh, mép tường còn nguyên |
| Tầng 3, tầng 2 | Hành lang tối giữa các bóng đèn, sàn bóng phản chiếu đèn, chân tường xanh đậm | Phòng 2xx, 3xx: trần và góc phòng tối hơn ảnh GPT; ảnh GPT có thêm tủ sắt trong phòng 203 |
| Sảnh tầng 1, phòng quản lý | Sảnh tối, đèn sân hắt qua cửa kính, sàn bóng | Ảnh GPT có thêm đồng hồ, bảng tin, hộp chìa khoá, tủ, bàn nhỏ; chân tường phòng quản lý của ta gần như đen khi không rọi đèn |

## Chưa làm

- Đồ vật có trong ảnh GPT mà cảnh chưa có (tủ sắt phòng 203; đồng hồ, bảng tin, hộp chìa khoá, tủ ở sảnh và phòng quản lý). Thêm hay không: chủ dự án quyết.
- Mép tường, trần vỡ và bụi quanh chỗ sập.
- Mảng vữa bong lớn trên tường.
- Các nhà khác (nhà ăn, thư viện, phòng bệnh) chưa có hộp trong `INTERIORS`; R6–R8 thêm hộp của mình.
- Hành lang tầng 4 của nhà B ở chương 4 cũng nằm trong hộp nên tối lại theo (góc `ch4_07_cua_tu_hanh_lang` đổi so với ảnh R1). Chưa so riêng với ảnh GPT khu tầng 4.

## Kiểm tra

- Test mới `game/tests/levels/test_t278_building_b_look.gd`: 4 đạt (tắt công tắc không đổi gì; vào nhà thì tối và đèn pin về chùm điện thoại, ra thì trả lại; ba đống đổ nát thay đúng chỗ, không có khối va chạm, trong ngân sách 60.000 tam giác; thông số chỉ nằm ở các uniform `look_*`).
- Test liên quan, chạy từng phần ở nền trước: `levels/test_t27*` 9 đạt, `levels/test_t25*` 60 đạt, `levels/test_t264` 18 đạt, `core/test_chapter3` 22 đạt, `core/test_chapter4` 15 đạt. Không hỏng test nào. **Chưa chạy full test** (full test của R2 và D-207 cũng còn nợ; nên chạy một lần trước R9).
- Check 0 lỗi, 472 mục đạt (`build/integrator/T278_check.log`).
- Tắt công tắc: chụp 8 góc chương 3 trên nhánh, so với ảnh hiện trạng. 5 góc trong nhà trùng tuyệt đối (lệch 0). 3 góc hành lang nhìn ra sân lệch ảnh hiện trạng tới 0,07/255 (ảnh hiện trạng chụp trước các đợt ngoài trời), nên so thêm main với nhánh cùng ba góc: lệch 0,001–0,004/255, trong mức nhiễu giữa hai lần chụp cùng code (đo được tới 0,006/255, do đèn sân nhấp nháy).
- Bật công tắc, phòng 407 chương 4: 6 góc trong phòng lệch 0,01–1,08/255 so với ảnh R1, ở vùng quạt trần (quạt quay). Ngoài trời chương 3: 4 góc lệch 0,17–0,59/255 so với ảnh R4.
- Chưa đo FPS (D-179, D-202). Chưa chơi thử trong game: chỗ chuyển sáng tối khi đi qua cửa nhà B chưa được xem bằng mắt.
