# T-276 — R5: vườn hoa, sân vận động, cổng trường theo ảnh GPT
- Lane: integrator | Trạng thái: **xong 01/12/2026 (làm 29/11, mất điện giữa lúc test), merge `69085cc9`; full test 1114 đạt / 0 hỏng, check 0 lỗi** | Model: Mythos 5.2 high.
- Nhánh: `integrator/T-276-map-look-r5`.
- Quyết định nền: D-200 (208 ảnh GPT là đích), D-203 (integrator làm ngoài trời, tự duyệt theo ảnh GPT; mọi thay đổi sau công tắc `--look=1`). Chủ dự án giao 29/11: "làm R5".
- Kế hoạch: [`MAP_REALISM_PLAN.md`](../design/MAP_REALISM_PLAN.md) đợt R5. Thông số chung: [`MAP_LOOK_PARAMS.md`](../design/MAP_LOOK_PARAMS.md).
- Đích: 30 ảnh `build/graphics/anh_gpt/` khu `10_vuon_hoa` (8), `14_san_van_dong` (11), `15_cong_truong` (11).
- Ảnh chụp lại: `build/graphics/anh_r5/` (không commit). Bảng ba cột *trước | sau | GPT*: `R5_vuon.jpg`, `R5_san.jpg`, `R5_cong.jpg`.

## Đã làm

Mọi thay đổi nằm sau `-- --look=1`.

| Việc | Cách làm | File |
|---|---|---|
| **Đèn vườn** | Sáu cột đèn vườn vốn chỉ có đèn nhấp nháy rất yếu (mạnh 0,35, tầm 5 m). Thêm mỗi cột một đèn đều, không bóng: màu (1; 0,93; 0,80), mạnh 3,4, tầm 12 m, mờ dần từ 60 m. Đèn nhấp nháy cũ giữ nguyên, chồng lên trên | `map_look.gd` (`_garden_lights`) |
| **Bồn hoa** | `W3Kerb` nhận `look_weather`: thành bồn bạc màu, có vệt chảy, chân bẩn | `wave3/materials/W3Kerb.tres` |
| **Cỏ sân vận động** | Shader cỏ sân nhận `look_age`: nhạt, ngả ô-liu (× 2,4; 2,2; 1,6) | `wave4/materials/pitch.gdshader` |
| **Đường chạy** | Shader đường chạy nhận `look_age`: bớt bão hoà 30%, sẫm 8% | `wave4/materials/track.gdshader` |
| **Khán đài** | `W4StandConcrete` và `W4Pillar`: `look_weather` và `look_lift` (0,8 và 0,6) cho bê tông sáng lên, có vệt bẩn | hai file `.tres` của wave4 |
| **Đất trống** | Shader mặt đất: phần đất nhạt và xám hơn (× 1,7, bớt bão hoà 50%) | `wave3/materials/ground_blend.gdshader` |
| **Tường rào cổng, chốt bảo vệ** | `W5Plaster`, `W5BoothYellow` nhận `look_weather` | hai file `.tres` của wave5 |
| **Sân lát cổng** | `W5CourtPavers`: `look_lift` −0,35 (sẫm lại như sân ướt trong ảnh) | `wave5/materials/W5CourtPavers.tres` |
| **`look_lift` cho mọi mặt** | Trước chỉ áp cho mặt hướng lên; nay áp cho mọi mặt của vật liệu, nhận cả giá trị âm | `room407_shell.gdshader` |

Tắt công tắc: chụp lại 6 góc. 5 góc trùng ảnh hiện trạng (lệch ≤ 0,02/255). Góc cột đèn vườn lệch 0,78/255 so với ảnh cũ vì đèn vườn nhấp nháy theo thời gian; chụp cùng góc đó trên code trước R5 và code R5 thì hai ảnh trùng hoàn toàn.

## So với ảnh GPT (integrator tự chấm)

| Khu | Đã gần | Còn lệch |
|---|---|---|
| Vườn hoa | Cột đèn có vũng sáng, thấy cả từ tầng 4; bồn hoa cũ đi | Gạch lát của ảnh GPT nâu ấm và ướt hơn; cây bằng lăng, hoa sứ chưa đổi hình; cửa sổ nhà A sáng đèn (không làm) |
| Sân vận động | Cỏ sân, khán đài, cột bê tông sáng lên, thấy được; đường chạy bớt gắt | **Vẫn tối hơn ảnh GPT rõ rệt.** Ảnh GPT trông như có nguồn sáng trong sân; game không có đèn nào ở đây cho tới khi đèn pha bật theo truyện, và tôi không thêm đèn không có cột. Đất dưới khán đài còn sẫm, nâu đỏ; mái tôn chưa gỉ |
| Cổng trường | Tường rào và chốt bảo vệ có vệt bẩn; sân lát sẫm lại; cột đèn cổng có vùng sáng (từ R4) | Vòm cổng và cây, đèn phía ngoài tường trong ảnh GPT không có trong game (không thêm: ngoài phạm vi và đổi bố cục); vũng đèn pin yếu như ghi ở T-275 |

## Chưa làm

- Sân vận động sáng như ảnh GPT: **không làm.** Chủ dự án chọn giữ tối (D-204, 01/12): sân tối cho tới khi đèn pha bật theo truyện.
- Gạch lát vườn nâu ấm hơn; mái tôn khán đài gỉ; đất dưới khán đài.
- Cây bằng lăng, hoa sứ của vườn.

## Kiểm tra

- Full test 1114 đạt / 0 hỏng (chạy từng phần ở nền trước, log `build/integrator/T276_p*.log`). Một test âm thanh (`test_ambient_zone_physics_entry_exit_and_reverse_fade`) hỏng một lần do thời gian, chạy lại hai lần đều đạt; R5 không đụng tới âm thanh.
- Check 0 lỗi (`build/integrator/T276_check.log`).
- Chưa đo FPS (D-179, D-202). Chưa chơi thử trong game.
