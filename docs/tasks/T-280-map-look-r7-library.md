# T-280 — R7: thư viện ba tầng theo ảnh GPT
- Lane: integrator | Trạng thái: **xong 12/12/2026, merge `a661e200`; full test 1142 đạt / 0 hỏng, check 0 lỗi** | Model: Opus 5.5.
- Quyết định nền: D-200 (208 ảnh GPT là đích), D-207 (đèn pin trong nhà dùng chùm cũ), D-208 (việc đồ hoạ do integrator làm), D-210 (làm R7 ngay; integrator quyết đèn pin nhà ăn và R3).
- Kế hoạch: [`MAP_REALISM_PLAN.md`](../design/MAP_REALISM_PLAN.md) đợt R7. Thông số chung: [`MAP_LOOK_PARAMS.md`](../design/MAP_LOOK_PARAMS.md).
- Đích: 20 ảnh `build/graphics/anh_gpt/17_thu_vien/` (chương 4).
- Ảnh chụp lại (chương 4): `build/graphics/anh_r7/17_thu_vien/` (không commit). Bảng ba cột *trước | sau | GPT*: `build/graphics/anh_r7/R7_thu_vien.jpg`.
- Phạm vi: ánh sáng và bề mặt như R3, R6. **Không thêm đồ vật mới.**

## Đã làm

Mọi thay đổi nằm sau `-- --look=1`.

| Việc | Cách làm | File |
|---|---|---|
| **Trong thư viện tối lại** | Thêm một hộp vào `MapLook.INTERIORS`: cả ba tầng (thư viện đặt ở (45; −9,9; 195), tường x 0–40, z 0–30, mái 9,95 tính theo toạ độ của thư viện). Vào trong thì ánh sáng nền và "Dawn" giảm, đèn pin về chùm điện thoại (D-207) | `game/rendering/map_look.gd` |
| **Đèn trần giữ nguyên** | Sáu đèn của thư viện (hai đèn mỗi tầng) đã cho vũng sáng và phản chiếu trên sàn giống ảnh GPT, nên không thay | — |
| **Trần** | Trước gần như đen, nay xám be và thấy vết loang như ảnh GPT: tấm trần `look_tint` (1,1; 1,05; 0,95), `look_lift` 0,6; trần bê tông `look_tint` (1,15; 1,05; 0,9), `look_lift` 0,4 | `W8CeilingPanel.tres`, `W8CeilingConcrete.tres` |
| **Sàn** | Sàn gạch tầng 1–2 sáng hơn một chút, bớt bóng (`look_lift` 0,25, `look_dry` 0,3). Sàn xi măng tầng 3 trước xanh đen vì bóng như gương và phản chiếu ánh sáng nền xanh; nay xám, chỉ bóng mờ (`look_lift` 1,0, `look_dry` 0,85, `look_tint` (1,05; 1; 0,92)) | `W8FloorCeramic.tres`, `W8FloorCement.tres` |
| **Mặt ngoài phong hoá** | `look_weather` 1,0 như R4/R5 | `W8FacadeYellow.tres`, `W8FacadeWhite.tres` |

## So với ảnh GPT (integrator tự chấm)

| Góc | Đánh giá | Còn lệch |
|---|---|---|
| 01–03 mặt ngoài | Gần đạt: tường vàng phong hoá | — |
| 05 tầng 1 từ cửa sau | Gần đạt | Ảnh GPT thấy rõ cánh cửa xanh và khung cam (được rọi); của ta cánh cửa tối |
| 06, 07 tầng 1 | Gần đạt: tối, vũng sáng dưới đèn, sàn bóng, trần có vết | Ảnh GPT sáng hơn chút ở vùng xa |
| 08 quầy thủ thư | Gần đạt | — |
| 11 cầu thang | Gần đạt | Bậc thang sẫm hơn ảnh GPT: vật liệu `W1Terrazzo` dùng chung với nhà B và đã được R3 làm sẫm, nên không đổi |
| 14, 15 tầng 2 | Gần đạt | Ở góc 14, ảnh GPT có vũng đèn pin trên bàn đọc; của ta không có, vì rọi xa (D-210) |
| 16–18 tầng 3 | Gần đạt: sàn xi măng xám, trần có vết | Sàn ảnh GPT phản chiếu đèn rõ hơn |

Các góc 04, 09, 10, 12, 13, 19, 20 chỉ nằm trên bảng chung, chưa so riêng từng ảnh.

## Chưa làm

- Cánh cửa sau (góc 05) chưa sáng như ảnh GPT.
- Bậc cầu thang (vật liệu dùng chung với nhà B).

## Kiểm tra

- Test mới `game/tests/levels/test_t280_library_look.gd`:
  - Hộp chứa 14 góc máy trong nhà, không chứa 6 góc ngoài trời.
  - Thông số chỉ nằm ở các uniform `look_*`.
- Full test: 1142 đạt / 0 hỏng (12/12 ghi nhầm 1152 do cộng sai; số đúng theo `T280_full.log` và `T280_full_rest.log`), chạy từng phần, `levels/test_t267` thành phần riêng (xem T-279). Lượt đầu (04/12) bị ngắt sau `test_t263` khi phiên đóng; phần còn lại chạy 11/12 (`T280_full.log`, `T280_full_rest.log`). Hai lần phải gỡ file khoá Godot sót lại, đã kiểm tiến trình giữ khoá không còn chạy.
- Check 0 lỗi (`build/integrator/T280_check.out.log`, 12/12).
- Chưa đo FPS (D-179, D-202). Không thêm đèn. Chưa chơi thử trong game.
