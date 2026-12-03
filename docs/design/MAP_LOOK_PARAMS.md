# Bảng thông số đồ hoạ theo ảnh GPT (R0, dùng cho R1–R8)

Viết 29/11/2026 sau [T-273](../tasks/T-273-map-look-foundation.md) (R0), D-200…D-202. Kế hoạch: [`MAP_REALISM_PLAN.md`](MAP_REALISM_PLAN.md). Mỗi đợt R1–R8 làm theo bảng này để không phải đoán. **Không sửa các file dùng chung ở mục 1**; cần đổi thì báo integrator.

## 1. Đồ hoạ mới nằm ở đâu

| File | Làm gì |
|---|---|
| `game/rendering/map_look.gd` (`MapLook`) | Node do `chapter1_main.gd` thêm vào cả bốn chương. Đổi môi trường, đèn, đèn pin, trời, đèn trăng phông, đèn bù cuối hành lang đông. Chỉ chạy khi có `-- --look=1` |
| `game/rendering/room407_shell.gdshader` | Shader tường, trần, sàn, mặt đường chung của mười đợt trước. Hai biến toàn cục `look_age` (tường, trần ố) và `look_wet` (mặt hướng lên bóng ướt), bằng 0 khi tắt |
| `game/rendering/night_sky.gdshader` | Trời đêm có mây, dùng lại `noise.png` |
| `game/project.godot` | Khai báo hai biến toàn cục `look_age`, `look_wet` |

**Công tắc:** mặc định tắt. Bản chơi chưa có đồ hoạ mới cho tới khi chủ dự án cho bật (dự kiến ở R9). Tắt thì hình như cũ (đã so ảnh).

**Xem và chụp:**
- Xem trong game: `D:\GAME_WORK\xem_do_hoa_moi.bat`.
- Chụp ảnh: `capture_atlas.gd -- --chapter=N --only=<khu> --look=1 --out=<thư mục dưới build/graphics>`.
- Ghép bảng ba cột: `python -I art_source/graphics_upgrade/map_look/compare.py <thư mục> <ra.jpg> [lọc]`.

## 2. Thông số đã duyệt (D-202)

### Môi trường

| | Chương 1–2 (chỉ tầng 4) | Chương 3–4 (có khuôn viên) |
|---|---|---|
| Sáng nền | 0,10, màu (0,36; 0,42; 0,56) | 0,78 (R4), màu (0,40; 0,44; 0,52) |
| Bão hoà màu | 0,86 | 1,0 (R4) |
| Phơi sáng | 1,05 | 1,2 (R4) |

Chung cho cả hai:
- SSAO bán kính 1,2, cường độ 2,2, độ mũ 1,6; glow 0,12.
- Điểm trắng 4,0, tương phản 1,1.
- Trời: `night_sky.gdshader`; sương ảnh hưởng trời 0,25.
- Phản chiếu màn hình (SSR): **không bật**. Thử rồi, không thấy khác.

### Đèn

| Loại | Màu | Độ mạnh | Tầm | Tắt dần | Bóng |
|---|---|---|---|---|---|
| Đèn trắng không bóng đổ (tuýp, bóng tròn; bão hoà màu ≤ 0,34) | pha 85% về (1; 0,98; 0,94) | × 1,3 | × 1,6, nhưng **dừng trước phòng 407** | 1,2 | `light_size` 0,12 |
| Đèn trắng có bóng đổ (4 đèn hành lang gần 407, D-104) | như trên | × 1,3 × 1,3 | **giữ nguyên** | 0,7 | giữ bóng cứng, **không bóng mềm** |
| Đèn có màu (trăng qua cửa sổ, LED) | giữ | giữ | giữ | giữ | giữ |
| "Dawn" chương 3–4 | (0,72; 0,72; 0,70) | giữ | | | phản chiếu 0,04 (R4) |
| Đèn pin ngoài trời (R4, chương 3–4) | (1; 0,95; 0,86) | 0,7 | 20 m | 0,25; **trong phòng 407 là 1,25** | góc 34°, viền mềm 2,4 |
| Đèn pin trong nhà (D-207, chương 1–2) | (1; 0,95; 0,86) | 1,5 (D-133) | 12 m | 1,0; **trong phòng 407 là 1,25** | góc 28°, có bóng đổ như cũ |
| Đèn pin trong nhà B (R3, chương 3–4, trong `INTERIORS`) | (1; 0,95; 0,86) | 1,5 | 12 m | 1,0 | góc 28°; chuyển sang chùm ngoài trời trong 0,6 giây ở cửa |
| "Dawn" và ánh sáng nền khi camera trong nhà B (R3) | giữ | "Dawn" × 0,12; nền 0,26 (ngoài trời 0,78) | | | chuyển trong 0,6 giây; phòng 407 không tính là trong nhà (giữ R1) |
| Đèn đường (R4), một đèn mỗi cột trong 21 cột | (1; 0,94; 0,82) | 3,4 | 22 m | 1,0 | không bóng, phản chiếu 0,25, mờ dần từ 75 m |
| Đèn vườn (R5), một đèn mỗi cột trong 6 cột | (1; 0,93; 0,80) | 3,4 | 12 m | 1,0 | không bóng, phản chiếu 0,25, mờ dần từ 60 m; đèn nhấp nháy cũ giữ nguyên |

Phản chiếu (`light_specular`) của mọi đèn trắng là 0,3.

**Bỏ qua:**
- mọi đèn dưới `Room407` (R1 làm);
- mọi đèn dưới `HospitalRoom` (R8 làm).

### Bề mặt

| | Áp cho | Hiệu ứng |
|---|---|---|
| `look_age` | tường, trần sơn (`kind` 0) | Vết loang và vệt chảy dọc theo toạ độ thế giới; trần tối thêm 35%, có mốc |
| `look_wet` | mọi mặt hướng lên dùng shader này | Độ nhám × 0,5 (tối thiểu 0,22); mảng đọng nước nhám 0,16, sẫm 12%; bớt bão hoà 35%. Mặt thô (độ nhám gốc gần 1) ít đọng nước hơn (R4) |
| `look_lift` (R4, R5; theo từng vật liệu, mặc định 0) | mọi mặt của vật liệu | Sáng thêm theo tỉ lệ, số âm là sẫm lại. `W7Asphalt` 0,9; `W4StandConcrete` 0,8; `W4Pillar` 0,6; `W5CourtPavers` −0,35 |
| `look_weather` (R4, theo từng vật liệu, mặc định 0) | tường ngoài trời | Bạc màu từng mảng, vệt nước chảy thưa, chân tường bẩn trong 1,3 m trên mặt đất y = −9,9. Đặt 1 cho `W7WallYellow`, `W7WallPale`, `W7Concrete`, `W7Trim`, `F4Exterior`; R5 thêm `W3Kerb`, `W4StandConcrete`, `W4Pillar`, `W5Plaster`, `W5BoothYellow` |
| `look_tint` (R3, theo từng vật liệu, mặc định trắng) | màu sơn của vật liệu | Nhuộm màu gốc. Chân tường `W1StairDado`, `W2HallDado`: (0,35; 0,62; 0,46). Sàn `W1Terrazzo`, `W2HallFloor`: (0,9; 0,87; 0,82), kèm `look_lift` −0,3 |
| `look_chips`, `look_bare` (R3, mặc định 0) | tường sơn (`kind` 0) | Sơn tróc từng mảng theo toạ độ thế giới, lộ vữa màu `look_bare` (0,80; 0,77; 0,69). Đặt 1 cho hai vật liệu chân tường trên |
| `look_dry` (R3, mặc định 0) | sàn (`kind` 1) | Phần độ ướt sàn không nhận: 0 là gạch men ướt, gần 1 là sàn khô. Sàn mài và sàn hành lang nhà B: 0,5 (bóng rộng, mềm) |
| Cỏ, đất (R4, R5) | `wave3/materials/ground_blend.gdshader` | Nhận `look_age`: cỏ nhạt, ngả ô-liu (× 1,7; 1,6; 1,2); đất nhạt và xám hơn (× 1,7, bớt bão hoà 50%) |
| Cỏ sân, đường chạy (R5) | `wave4/materials/pitch.gdshader`, `track.gdshader` | Cỏ sân × (2,4; 2,2; 1,6); đường chạy bớt bão hoà 30%, sẫm 8% |
| Lá cây (R4) | `wave3/materials/foliage.gdshader` (mọi cây, bụi, hoa của các đợt) | Nhận `look_age`: phần xanh nhạt đi và ngả ô-liu, hoa giữ màu. Vật liệu có thể kèm bộ lá riêng cho đồ hoạ mới: `look_albedo_tex` + `has_look_tex = true` |

## 3. Luật cho các đợt R1–R8

1. **Không thêm đèn có bóng đổ.** Không bật `light_size` cho đèn có bóng. Đây là phần tốn nhất ([báo cáo FPS](../../tools/reports/T-273-look-fps.md)).
2. Cần sáng hơn ở một chỗ: thêm **đèn không bóng, tầm ngắn**, đặt sao cho không chạm phòng khác. Ví dụ là `MapLookEastFill` ở cuối hành lang đông.
3. Vật liệu mới của tường, sàn dùng `room407_shell.gdshader` để tự có `look_age` và `look_wet`. Vật liệu `StandardMaterial3D` sẽ không cũ đi và không ướt.
4. Mỗi đợt chụp mọi góc máy của khu với `--look=1`, ghép bảng ba cột *trước | sau | GPT*, tự chấm từng ảnh (đạt, gần, lệch và lý do).
5. **Không đo FPS** (D-179, D-202). Nếu cần đo: thời gian khung đo bằng đồng hồ trên máy này dao động mạnh, vì hình đi qua card tích hợp ra màn 120 Hz. Dùng thời gian GPU (`RenderingServer.viewport_get_measured_render_time_gpu`), đo hai chiều. Chủ dự án không được dùng máy trong lúc đo: Godot bị che hoặc thu nhỏ thì ngừng vẽ và số đứng yên.
6. Script chạy từ dòng lệnh phải `preload("res://rendering/map_look.gd")`: tên lớp `MapLook` chưa có trong bộ nhớ lớp khi chưa mở editor.

7. Tường ngoài trời của khu: đặt `shader_parameter/look_weather = 1.0` trong file `.tres` của vật liệu (tường trong nhà để 0).
8. Trong nhà ở chương 3–4 quá sáng vì sáng nền và "Dawn" của khuôn viên: dùng `ReflectionProbe` kiểu trong nhà có sáng nền riêng cho từng toà, và `light_cull_mask` để "Dawn" không chiếu phần trong nhà. Không hạ sáng nền chung.

9. Mô hình hoặc texture dựng riêng cho đồ hoạ mới đặt tên `<tên cũ>_look` cạnh file cũ và chỉ nạp khi `MapLook.is_on()` (ví dụ `rest_real.gd` với `tree_phuong_look.glb`). File cũ không sửa, để tắt công tắc thì hình như cũ.

10. **Lớp hiển thị đã dùng** (`layers` / `light_cull_mask`): lớp 11 (`1 << 10`, trăng chiếu phông nền chương 1–2, `map_look.gd`), lớp 12 (`1 << 11`, ban công phòng 407, `room407_look.gd`). R2 dùng lớp 13 (`1 << 12`, phòng lẻ 401, 403, 405, 408), 14 (`1 << 13`, phòng chẵn), 15 (`1 << 14`, ban công các phòng), `floor4_look.gd`. Đợt sau dùng lớp 16–17 và ghi vào đây.
11. **So công tắc tắt:** góc có quạt quay hoặc đèn nhấp nháy thì hai lần chụp cùng một code cũng lệch (R1 đo được tới 1,15/255). Chụp hai lần trên nhánh của mình để biết mức nhiễu, rồi so với main cùng góc. Lệch main không quá mức nhiễu là đạt; góc không có gì chuyển động phải trùng hẳn.
12. **Trong nhà ở thế giới "campus" (R3):** nhà nào cần tối bên trong thì thêm hộp của mình vào `MapLook.INTERIORS` (toạ độ thế giới). Không tách lớp hiển thị cho "Dawn". Mô hình chỉ dùng cho đồ hoạ mới đặt tên `<tên cũ>_look.glb`, do một file `*_look.gd` của cảnh ẩn nút cũ và vẽ thay; khối va chạm của cảnh không đổi.

## 4. Việc đã biết cho từng đợt (từ ảnh kiểm R0)

| Đợt | Việc |
|---|---|
| R1 phòng 407 | Xong ([T-274](../tasks/T-274-map-look-r1-room407.md), D-205): đèn tuýp trắng ấm, ánh sáng hắt theo mức đèn tuýp, nhà tắm, ban công (lớp hiển thị riêng, lớp 12), mùng vải tuyn, tủ sắt sơn, vỏ phòng cũ hơn, đồ bừa chương 4. Phòng tối giữ D-113, đèn pin giữ D-133. Chưa làm: dãy nhà nhìn từ ban công, bong vữa mảng lớn |
| R2 tầng 4 | Xong ([T-277](../tasks/T-277-map-look-r2-floor4.md), lane B Antigravity, merge `0e5f7f4d`): mỗi phòng một lớp hiển thị và đèn fill riêng, đèn hành lang không lọt vào phòng, mùng, tủ, vỏ phòng, nhà vệ sinh xanh ngọc, hành lang, bàn trực, phông vườn. Còn: nhân vật trong phòng vẫn nhận đèn hành lang (lớp 1) |
| R3 nhà B trong | Xong ([T-278](../tasks/T-278-map-look-r3-building-b.md), D-208): trong nhà B tối lại khi camera ở trong (`MapLook.INTERIORS`), đèn pin về chùm điện thoại, chân tường xanh đậm có sơn tróc, sàn sẫm bóng mờ, ba đống đổ nát dựng lại bằng bê tông vỡ. Chưa làm: đồ vật thêm của ảnh GPT, mép tường vỡ quanh chỗ sập, mảng vữa bong lớn |
| R4 ngoài trời | Xong ([T-275](../tasks/T-275-map-look-r4-outdoor.md)): đèn đường, đường, cỏ, tường ngoài, đèn pin, cây phượng. Chưa làm: vết nứt mặt đường, sân bê tông ướt, địa y trên thân cây |
| R5 vườn, sân, cổng | Xong ([T-276](../tasks/T-276-map-look-r5-garden-stadium-gate.md)): đèn vườn, bồn hoa, cỏ sân, khán đài, tường cổng, sân lát. Sân vận động giữ tối, không thêm đèn (D-204). Chưa làm: mái tôn gỉ, cây bằng lăng và hoa sứ |
| R6, R7 nhà ăn, thư viện | Tường ngoài (`W6Facade*`, `W8Facade*`): đặt `look_weather = 1` |
| R8 phòng bệnh, CCTV | Phòng bệnh chưa đụng tới. Hành lang trường quay CCTV tối hơn ảnh GPT |
