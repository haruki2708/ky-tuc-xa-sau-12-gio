# T-285 — Rà âm thanh sau đồ hoạ mới (R0–R9): chỉ khảo sát và đề xuất
- Lane: **E** (Gemini, Google AI Pro, `gemini-4-neon`; D-216) | Trạng thái: **xong 13/12/2026 (báo cáo), merge vào main; chờ chủ dự án chọn các đề xuất** | Nhánh: `lane-e/T-285-audio-audit-after-map-look`.
- Đọc trước: [`BAN_GIAO_LANE_C_E_2026-12-13.md`](../handoff/BAN_GIAO_LANE_C_E_2026-12-13.md), `AGENTS.md`, [T-234](T-234-audio-audit-after-graphics.md) (lần rà trước, 08/11: xem cách làm và kết quả để không làm lại), [T-244](T-244-hinged-door-sounds.md), `docs/design/MAP_REALISM_PLAN.md` (đợt R0–R9 đổi những gì), `game/audio/CREDITS.md`.
- **Lượt này chỉ đo, kiểm tĩnh và báo cáo. Không đổi tiếng nào, không dời nguồn âm nào, không sửa file âm thanh.** Chủ dự án thích âm thanh nhỏ, nhẹ.

## Bối cảnh

Từ lần rà T-234 tới nay, hình ảnh game đổi nhiều nhưng âm thanh gần như giữ nguyên:
- **T-250…T-267:** dựng lại môi trường cả map: nhà B, tầng 4, các phòng 401–408, vườn, sân vận động, cổng, nhà ăn, thư viện, phòng bệnh, CCTV.
- **R0–R9 (T-273…T-283):** ánh sáng và bề mặt mới, **bật mặc định từ 12/12**:
  - trong nhà tối;
  - sàn gạch ướt bóng, sàn xi măng, đá mài;
  - đồ vật mới chỉ để nhìn ở nhà B (T-281: tủ sắt, đồng hồ treo tường, bảng tin, hộp chìa khoá, bàn có phích).

Câu hỏi: âm thanh còn khớp với cái người chơi **nhìn thấy** không?

## Việc

Đi qua từng khu theo các chương (tầng 4 và phòng 407; cầu thang, tầng 1–3 và sảnh nhà B; vườn; sân vận động; cổng; nhà ăn, bếp, kho; thư viện; phòng 407 chương 4; phòng bệnh; CCTV). Ghi vào bảng ở Handoff:

1. **Bước chân và bề mặt:** sàn mỗi khu nhìn thấy là gì, với `metadata/surface` của khối va chạm sàn và tiếng bước chân đang phát. Ghi chỗ lệch, ví dụ sàn nhìn là xi măng nhưng tiếng là gạch.
2. **Không gian và tiếng vang:** khu nào đang dùng `AudioZone`/`AmbientZone`, bus và mức vang nào. Phòng lớn mới (sảnh nhà ăn 40 × 24 m, thư viện ba tầng) có vang hợp với kích thước không.
3. **Tiếng môi trường:** khu nào im hoàn toàn mà hình ảnh gợi tiếng, ví dụ:
   - đèn tuýp sáng ở nhà ăn và hành lang (tiếng rè nhẹ?);
   - đồng hồ treo tường mới ở sảnh và phòng quản lý (tiếng tích tắc?);
   - mưa, ướt (sàn ướt bóng nhưng có tiếng mưa hay nhỏ giọt không?).

   **Chỉ đề xuất**, mỗi đề xuất kèm mức to dự kiến (nhỏ), nguồn âm có thể dùng (CC0 hoặc CC-BY, hoặc tự tạo), và câu hỏi cho chủ dự án.
4. **Nguồn âm và vị trí:** nguồn âm nào nằm ở chỗ đồ vật đã đổi vị trí hoặc đã bị thay sau T-234, như T-234 từng làm. Dùng code và scene, không cần nghe.
5. **Đèn pin, cửa, sự kiện theo truyện:** chỉ ghi nếu thấy lệch rõ với hình ảnh mới.

## Được phép sửa

- `game/tests/audio/`: thêm test tĩnh nếu cần để đo (không bắt buộc).
- Mục Handoff và Checklist của card này.

Không sửa scene, code game hay file âm thanh ở lượt này.

## Kiểm tra trước khi bàn giao

- `pwsh tools/test.ps1 -Filter audio` đạt. Theo luật Lượt Godot: khoá `D:\GAME_WORK\GODOT_DANG_CHAY.txt`, CreateNew, xoá khoá của mình khi xong.
- Không chạy full test, không chạy bot, không đo FPS.
- Viết Handoff, gồm:
  - bảng theo khu (bề mặt nhìn thấy, surface, tiếng bước, vang, tiếng môi trường, lệch);
  - danh sách đề xuất xếp theo ưu tiên;
  - các câu hỏi cho chủ dự án.

  Commit, push nhánh, báo lại ngắn gọn bằng tiếng Việt.

## Handoff

### Lane E — 13/12/2026 (Gemini, Google AI Pro; D-216)

- **Nhánh:** `lane-e/T-285-audio-audit-after-map-look` từ `origin/main` `1a34e65a` (đã `git pull --ff-only` và `git lfs pull`).
- **Phạm vi thực hiện:** Chỉ khảo sát, kiểm tĩnh code/scene, đối chiếu snapshot runtime (`test_audio_audit_snapshot.gd` xuất `build/t234/spatial_raw.json` trên map R9 hiện hành) và đề xuất. **Không sửa file âm thanh, không đổi gain/bus, không sửa scene, không sửa code game, không sửa `default_bus_layout.tres`.**
- **Ghi chú trung thực:** **Chưa nghe bằng tai**, chưa chơi thử bằng tay; không chạy full test, không chạy bot, không đo FPS. Mọi đánh giá dựa trên scene, script, `MapLook`/wave1–9/R0–R9 và số đo LUFS trong báo cáo âm thanh hiện có. Hai lỗi lệch vị trí P1 của T-234 (ổ điện `power_switch`/`power_short` và rung tay nắm 407) đã được integrator sửa ngày 08/11 nên không mở lại.

---

### 1. Bảng rà theo khu (Chương 1–4)

> **Lưu ý về bước chân (`player.gd:453-460`, `footstep_player.gd`):** Collider không có `metadata/surface` mặc định rơi về `&"concrete"`. `FootstepPlayer` chỉ hỗ trợ 3 loại: `&"tile"` (`slipper_tile` −56 LUFS / `slipper_run` −53 LUFS), `&"grass"` (`run_grass_01..04` −39,1 LUFS), `&"concrete"` (`run_concrete_01..04` −39,0 LUFS). `grass`/`concrete` dùng chung một bộ clip cho cả đi và chạy (chỉ hạ gain theo `intensity`, vẫn to hơn `slipper_tile` khoảng **+14 đến +17 LU** ở cùng cường độ).
>
> **Lưu ý về vang (`default_bus_layout.tres`, `reverb_zone.gd`):** Bus `Ambience` có reverb cố định (`0,35/0,65/0,12`). Bus `SFX` (nhận cả `Footsteps`) có `AudioEffectReverb_sfx` mặc định **khô (`wet = 0,0`)** khi đứng ngoài mọi `ReverbZone`. Toàn bộ game hiện chỉ có **4 cặp `ReverbZone`/`AmbientZone`**, đều nằm ở `floor4/`.

| Khu (Chương) | Bề mặt nhìn thấy (sau T-250…T-283) | `metadata/surface` | Tiếng bước đang phát | Vang (`ReverbZone` / bus SFX) | Tiếng môi trường & nguồn chính | Lệch / ghi nhận |
|---|---|---|---|---|---|---|
| **Tầng 4 — Phòng 407, nhà tắm & ban công** (C1–4) | Phòng & nhà tắm: gạch men ướt bóng (`floor_tiles_08`, `bath_tiles`); ban công: gạch/xi măng ban công | `Floor` = `&"tile"`, `FloorBalcony` = `&"tile"` | `slipper_tile` (−56) / `slipper_run` (−53) | `Room407/ReverbZone` = `ROOM` (`0,35/0,65/0,12`). Nhà tắm dùng chung `ROOM`; **ban công (`z < -6,95`) nằm ngoài zone → khô `0,0`** | `FanAmbience` (−34 LUFS, −12 dB), `StandingFan/FanHum` (−34 LUFS, −24 dB), `Room407MainLight/LightHum` (−44 LUFS, −10 dB). C1 có `HingedDoorAudio` 2 cửa nhà tắm/ban công | **Bề mặt OK** (ban công chấp nhận được). **Lệch cũ còn mở từ T-234:** biên ban công ngoài `AmbientZone`/`ReverbZone`. Cửa 407 mở/đóng thường và cửa ban công ở C2 vẫn im. |
| **Tầng 4 — Hành lang, bàn trực, nhà vệ sinh chung & 7 phòng 401–406, 408** (C1–4) | Hành lang, WC chung, 7 phòng: gạch men ướt bóng (`CorrFloor`, `WRFloor`, `F4Floor`, `F4BathFloor`) | Toàn bộ `Floor`, `RoomFloor` = `&"tile"` | `slipper_tile` / `slipper_run` | Hành lang & bàn trực: `CORRIDOR` (`0,70/0,45/0,22`); WC chung: `BATHROOM` (`0,85/0,20/0,32`). **7 phòng 401–406, 408 (T-255): KHÔNG có `ReverbZone`/`AmbientZone` → bước vào phòng rơi đột ngột về khô `0,0`** | Hành lang: 9 `LightHum` + `YardInsects` (trong `AmbientZone`). Bàn trực: `SpeakerIdle`, `FloorSpeaker`. WC: `WashroomLight/LightHum`, `WaterDrips`. 7 phòng mới: không có nguồn âm | **Lệch mới sau T-255:** (1) 7 phòng 401–406, 408 mất vang (`0,0` thay vì `ROOM`) khi đi qua cửa; (2) cả 21 cánh cửa mới mở bằng tay (`RoomDoorHand`, `BathroomDoor`, `BalconyDoor`) đều im; (3) **Lỗi wiring C3–4:** `Ch3Environment.insect_emitters` không được gán nên `YardInsects` (dế/xe máy) vẫn kêu ở hành lang tầng 4 trong C3–4. |
| **Nhà B — 2 cầu thang, hành lang tầng 1–3, sảnh & phòng quản lý** (C3–4) | Cầu thang & phòng mở: đá mài (`W1Terrazzo`) + bê tông vỡ chỗ sập (`W1Concrete`); hành lang & sảnh: đá mài/gạch sẫm bóng mờ (`W2HallFloor`). T-281 thêm đồng hồ ở sảnh và phòng quản lý | 29 collider sàn/cầu thang trong `building_b.tscn` = `&"tile"` | `slipper_tile` / `slipper_run` | **Không có `ReverbZone` → khô `0,0`** (dù `reverb_zone.gd` đã có preset `STAIRS 0,75/0,40/0,24` và `CORRIDOR` chưa gắn) | `Ch3Environment` phát nền 2D `stairs.ogg` (−52 LUFS) khi ở khu cầu thang/nhà B. **15 đèn `OmniLight3D` hành lang/cầu thang/sảnh không có `LightHum`.** Đồng hồ T-281 & `Clock4F` kim đứng yên ở 4:00 | **Lệch rõ:** (1) thiếu `ReverbZone` `STAIRS`/`CORRIDOR` cho nhà B; (2) 15 đèn sáng không có `LightHum`; (3) sàn cầu thang đá mài/bê tông vỡ dùng tiếng dép gạch men (lệch nhẹ, giữ mức nhỏ hợp lý hơn nhảy +17 LU); (4) đập bình chữa cháy 2F, mở cửa thoát hiểm, mở cửa chính đều im; chuông báo cháy 1F vẫn dùng `lock_alarm.ogg` tạm và đặt tại chỗ không có mô hình chuông. |
| **Vườn hoa trước nhà B & lối nối** (C3–4) | Sân lát gạch block con sâu xám ướt (`W3PavingBlock`), bồn hoa đất/cỏ (`ground_blend`), 6 cột đèn cầu | `Garden/Paving` = `&"tile"`; nền xung quanh `Campus/Ground/Tile_*` = `&"tile"` | `slipper_tile` / `slipper_run` | Không có `ReverbZone` → khô `0,0` (**hợp lý** ngoài trời) | `Ch3Environment` phát 2D `wind.ogg` (−53 LUFS). `far_scream` không chạy do `scream_points` rỗng | **Lệch rõ:** đi trên gạch block nhám và bồn cỏ/đất vẫn kêu dép lê gạch men trong nhà (`&"tile"`). Không có mưa/giọt nước dù sân lát ướt bóng (R5). |
| **Sân vận động** (C3–4) | Giữa sân: **cỏ thật** (`pitch.gdshader`); quanh sân: **đường chạy cao su đỏ** (`track.gdshader`); 2 khán đài: **bê tông trần** (`W4StandConcrete`); 4 cột đèn pha | `TrackBounds` (phủ cả sân cỏ + đường chạy) = **`&"tile"`**; `MainBleachers`, `SecondaryBleachers` = **`&"concrete"`** | Sân cỏ & đường chạy: `slipper_tile` (−56/−53); khán đài: `run_concrete` (−39 LUFS) | **Không có `ReverbZone` → khô `0,0`** (preset `STADIUM 0,95/0,65/0,12` đã có sẵn ở T-186 nhưng chưa gắn) | `Ch3Environment` phát 2D `stadium.ogg` (−52 LUFS); `Ch3SirenAudio` tại `SirenSpot` (−57 LUFS); `Ch3Music` `music_wave` | **Lệch rất rõ:** (1) chạy trên sân cỏ và đường chạy cao su lại kêu tiếng dép lê gạch men; **4 file `run_grass_01..04.ogg` (T-186) không hề được dùng ở bất cứ đâu trong game**; (2) bước lên khán đài nhảy độ to **+14…+17 LU** sang `run_concrete`; (3) thiếu `ReverbZone` `STADIUM`; (4) 4 đèn pha bật lên khi vào đợt sóng chưa có tiếng bật/ù nhẹ. |
| **Cổng trường & đường lớn khuôn viên** (C3–4) | Đường nhựa xám ướt (`W7Asphalt`), sân lát block xám sẫm (`W5CourtPavers`), cỏ ven đường (`ground_blend`), 21 cột đèn đường | `Gate/Court` = `&"tile"`; cả 70 `Campus/Ground/Tile_*` = **`&"tile"`** (chỉ `Props/Solids/*` = `&"concrete"`) | `slipper_tile` / `slipper_run` | Không có `ReverbZone` → khô `0,0` (**hợp lý** ngoài trời) | C3: `Ch3Environment` phát `wind.ogg` (−53 LUFS), `Ch3GuardAudio` (`baton_buzz` −42 LUFS). C4: `Ch4Music` `music_sparse` + `rescue_siren` (từ 8:30); **`drizzle.ogg` tắt khi ra đường** | **Lệch rất rõ:** toàn bộ mặt đường nhựa 500×350 m, sân cổng lát block và cỏ ven đường đều phát tiếng dép lê gạch men (`&"tile"`). Ở C4, ra ngoài trời đường ướt bóng thì lại **tắt** `drizzle.ogg` (trong khi ở trong thư viện lại có `drizzle.ogg`). |
| **Nhà ăn, bếp & kho** (C3–4) | Sảnh 40×24 m: gạch men (`W6FloorCeramic`, F1 D-181); bếp & kho: sàn xám trung tính bóng mờ (`W6KitchenFloor`). R6 thêm **20 đèn tuýp sáng**; 3 quạt trần đứng yên; đồng hồ bếp dừng ở 4:00 | `Floor`, `KitchenFloor`, `StoreFloor` = `&"tile"` | `slipper_tile` / `slipper_run` | **Không có `ReverbZone` → khô `0,0`**. Preset `CANTEEN` trong `reverb_zone.gd` đang là `(0,45/0,80/0,10)` — **nhỏ và đục hơn cả phòng 407** | `Ch3Environment` phát 2D `canteen.ogg` (−54 LUFS); TV phát thoại `ROOM_CH3_TV_NEWS` tại `CanteenTV`. **0 `LightHum` cho 20 đèn tuýp mới** | **Lệch rõ:** (1) sảnh 40×24 m trần cao nhưng vang SFX khô hoàn toàn `0,0`, và preset `CANTEEN` sẵn có cũng không khớp kích thước mới; (2) 20 máng tuýp sáng rõ ở R6 không có tiếng ù nhẹ nào; (3) bếp/kho sàn nhám hơn gạch men sảnh (lệch nhẹ). Quạt trần đứng yên và đồng hồ dừng 4:00 nên không cần tiếng quạt/tích tắc thường. |
| **Thư viện 3 tầng** (C4) | Tầng 1: gạch men (`W8FloorCeramic`); tầng 2: đá mài (`W8FloorTerrazzo`); **tầng 3: xi măng xám bóng mờ (`W8FloorCement`)**; cầu thang 2 nhịp: đá mài (`W1Terrazzo`). 6 đèn trần sáng | `Floor0_*`, `Floor1_*`, **`Floor2_*`** = `&"tile"`; **`Stairs0`, `Stairs1` không có `metadata/surface` → fallback `&"concrete"`** | Tầng 1–3: `slipper_tile` (−56); cầu thang: `run_concrete` (−39 LUFS) | **Không có `ReverbZone` → khô `0,0`** (chưa có preset cho thư viện 40×30×10 m thông tầng) | `Ch4Music` phát `library.ogg` (−54 LUFS) + `drizzle.ogg` (−56 LUFS) + `music_sparse` + `rescue_siren`; **6 `LightHum`** (−44 LUFS, −10 dB) dưới 6 đèn sáng; `Ch4DoorAudio` ở `BackDoor` | **Lệch rõ:** (1) **tầng 3 nhìn là sàn xi măng nhưng kêu tiếng gạch men**; (2) **cầu thang `Stairs0/1` thiếu metadata nên nhảy +17 LU sang `run_concrete`**, trái ngược cầu thang nhà B; (3) sảnh 3 tầng thông nhau nhưng vang SFX khô `0,0`; (4) có tiếng mưa phùn `drizzle.ogg` bên trong thư viện nhưng ra ngoài trời lại mất. |
| **Phòng 407 — Chương 4** (C4) | Gạch men ướt bóng + đồ bừa vải/chăn/quần áo/sách (`CH4_MESS` R1), nệm chăn gối rơi xuống sàn, cửa 407 vỡ theo lớp (T-266), nắp trần & chớp thông gió mở được | `Floor` = `&"tile"` (đồ bừa không va chạm) | `slipper_tile` / `slipper_run` | `Room407/ReverbZone` = `ROOM` (`0,35/0,65/0,12`) | `Ch4AudioRig` tắt nhạc/nền/còi khi vào 407; `Ch4DoorAudio` trên `Door407Proxy`; `neck_hand`, `pa_laugh`. Quạt trần/đứng & đèn 407 giữ nguyên | **Bề mặt/vang OK.** **Lệch sự kiện sau T-266:** mở nắp trần giả (`FakeCeiling`), mở chớp thông gió giả (`FakeVent`), và hất nệm/lật vạt giường (`bed_slat_flipped`) đều có hoạt ảnh rõ nhưng **im lặng hoàn toàn**. |
| **Phòng bệnh đoạn kết** (C4) | Sàn gạch/vinyl bệnh viện (`W9WardFloor`), rèm quây có bóng 2 y tá đứng yên, 1 đèn tuýp trần, màn hình theo dõi trên tường | `Floor` = `&"tile"` (người chơi nằm giường, không bước) | Không có bước người chơi | **Không có `ReverbZone` → khô `0,0`** (chấp nhận được với phòng nhỏ rèm vải) | `CeilingLight/LightHum` (−44 LUFS, −10 dB); `Ch4HospitalAudio`: `monitor` (−49 LUFS mỗi 1 s), `music_hospital` (−56 LUFS); giọng 2 y tá tại `Nurse1`/`Nurse2` | **Cơ bản khớp.** Ghi nhận nhỏ: `MonitorAudio` lệch **0,229 m** trước mặt màn hình mới (`z = -1,85` vs `-2,079`); `Nurse1`/`Nurse2` ở `y = 0` (mặt sàn); `nurse_step`/`hospital_door` trong `Ch4HospitalAudio` không được gọi (khớp vì 2 y tá đứng yên sau rèm). |
| **Trường quay CCTV (5 phòng 102, 306, 209, 106, 310 & hành lang)** (C1–2) | Đồ phòng 407 + hành lang gạch men `CVFloor` / đá mài `W1Terrazzo` (T-267, T-282), xem qua màn hình điện thoại 320×240 | 11 `Floor` = `&"tile"` (không đi lại) | Không đi lại | Không cần (xem qua điện thoại) | `CctvAudio` (2D SFX): `cctv_static`, `cctv_switch`, `camera_room_loss`; tiếng đổ chuông Kiệt & la hét từ `BuildingScreams`/`PhoneCallAudio` | **OK**, khớp với góc nhìn camera điện thoại. |

---

### 2. Rà soát vị trí nguồn âm 3D sau T-234 (đo trên map R9 hiện hành)

Đối chiếu từ `build/t234/spatial_raw.json` (chạy mới trên `1a34e65a`) và toạ độ lưới các đợt T-250…T-283 (ngưỡng rà 0,15 m như T-234):

| Nguồn âm / Marker | Đồ vật mới đối chiếu | Khoảng cách | Đánh giá |
|---|---|---:|---|
| `Floor4/Corridor/CorridorLight_401..408,_Desk/LightHum` (9 nguồn) | `G5Corridor/lamps/Lamp_CorridorLight_*` (T-237) | 0,023 m | **OK** |
| `Floor4/Washroom/WaterDrips` `(0,35; 0,90; −2,85)` | Vòi số 3 máng rửa mới `(0,282; 0,985; −2,85)` (T-256) | 0,109 m | **OK** |
| `Floor4/Washroom/WashroomLight/LightHum` `(3,0; 2,8; −2,0)` | Ống tuýp `WRTubeGlass` `(3,0; 2,938; −2,0)` (T-256) | 0,138 m | **OK** |
| `Floor4/DutyDesk/SpeakerIdle` & `FloorSpeaker` | `DutyDesk/Speaker/Speaker` (T-250) | 0,000 m | **OK** |
| `Floor4/Room407/FanAmbience`, `StandingFan/FanHum`, `Room407MainLight/LightHum`, 2 `HingedDoorAudio` | Đồ phòng 407 & 2 cửa T-244 | 0,000–0,019 m | **OK** |
| `Campus/Library/Light0..2_9/25/LightHum` (6 nguồn) | 6 máng tuýp sáng `Library/Real` (T-265) | 0,040 m | **OK** |
| `Campus/Anchors/CanteenTV` `(170,30; −7,50; 32,00)` | Màn hình TV mới `(170,29; −7,50; 32,00)` (T-263) | 0,010 m | **OK** |
| `Campus/Anchors/Clues/SirenSpot` `(198,0; −3,25; 227,575)` | Đỉnh khán đài chính mới (T-261) | 0,000 m | **OK** |
| `Ch4/Door407Proxy` → `Ch4DoorAudio` | Đồng bộ `Floor4/Door407` (T-266) | 0,000 m | **OK** |
| `HospitalRoom/MonitorAudio` `(0; 1,20; −1,85)` | Màn hình `Real/Monitor` (`z = −2,079`, T-266) | **0,229 m** | **Lệch nhẹ** (trước màn hình 23 cm; camera cách ~1,2 m nên ít nghe khác) |
| `HospitalRoom/Nurse1`, `Nurse2` `(±0,72; 0,0; 1,9)` | Bóng 2 y tá đứng sau rèm (`z = 1,5`, đầu cao ~1,55 m) | **~1,55 m (trục Y)** | **Lệch trục đứng** (đặt ở mặt sàn `y = 0` thay vì tầm đầu) |
| `Chapter3Director` `FireBell` `(42,0; −7,7; 0,2)` | Không có mô hình chuông tại điểm này; nút bấm `fire_alarm.glb` ở `(0,9; −8,5; 0,12)` | Không có lưới chuông | **Thiếu đồ / file tạm** (`ch1v2/lock_alarm.ogg`; mẫu chuông T-212 chưa nối) |
| `Campus/Anchors/Extinguisher2F` `(48,83; −5,50; 2,40)` | `BuildingB/FireExtinguisher` `(48,86; −5,80; 2,40)` (T-253) | **0,301 m** | **Lệch nhẹ + chưa có tiếng đập bình** |

---

### 3. Danh sách đề xuất (xếp theo ưu tiên)

> Mọi mức âm đều giữ tiêu chí **nhỏ, nhẹ** như chủ dự án thích (tham chiếu nền `fluorescent_hum` −44 LUFS / −10 dB, bước chân gạch −56/−53 LUFS, `drizzle` −56 LUFS). Toàn bộ nguồn âm mới nếu làm đều theo quy trình hiện có của lane E: **tự tổng hợp Python + FFmpeg (CC0 1.0, khai báo AI-assisted)** hoặc nguồn CC0/CC-BY ghi rõ `CREDITS.md`.

| Ưu tiên | Hạng mục & lý do | Phạm vi / Ai làm | Mức to dự kiến (file / gain) | Nguồn âm |
|---|---|---|---|---|
| **P1** | **Sửa bề mặt bước chân ngoài trời & tầng 3 / cầu thang thư viện + cân lại độ to bước `grass`/`concrete`:** (a) Gắn `metadata/surface` đúng cho sân cỏ (`&"grass"`), đường chạy/đường nhựa/sân lát/cầu thang & tầng 3 thư viện (`&"concrete"` hoặc thêm `&"terrazzo"`/`&"gravel"` nếu muốn); (b) Cân lại mức bước `grass`/`concrete` để đi bộ không nhảy **+14…+17 LU** so với `slipper_tile` (−56/−53 LUFS), tách bước đi nhẹ và bước chạy như gạch. | **B** (gắn surface collider ở `campus.tscn`, `stadium.tscn`, `garden.tscn`, `gate.tscn`, `library.tscn`); **E** (cân mức & thêm bank đi bộ nhỏ cho `grass`/`concrete` trong `audio_source/` & `footstep_player.gd`) | Đi bộ: **−54…−50 LUFS**; chạy: **−48…−45 LUFS** (bus `Footsteps`, không giật mình khi chuyển từ gạch sang sân/cầu thang) | Sửa/tái tạo từ `audio_source/ch3_process.py` (CC0 1.0, có sẵn) |
| **P1** | **Nối lại `Ch3Environment.insect_emitters` và `scream_points` + đồng bộ `drizzle.ogg` Chương 4:** (a) Tắt `Floor4/Corridor/YardInsects` trong C3–4 để hết tiếng dế/xe máy sau động đất; nối `scream_points` cho C3; (b) Cho `drizzle.ogg` (đã có sẵn) nghe nhẹ cả khi ra ngoài đường ở C4 (`road`/`return_b`), giảm nhẹ khi vào thư viện thay vì ngược lại. | **Integrator** (`chapter3_director.gd`, `chapter4_director.gd`); **E** (`ch4_music.gd` chỉnh gain mưa trong/ngoài nhà) | `drizzle.ogg` có sẵn **−56 LUFS** (ngoài trời 0 dB, trong thư viện −6 dB); `far_scream` có sẵn −48 LUFS | Asset có sẵn trong `game/audio/ch3/` & `ch4/` (CC0 1.0) |
| **P1** | **Bổ sung tiếng sự kiện gameplay đang im lặng rõ rệt:** (a) **Đập bình chữa cháy tầng 2 (C3)** — hiện chỉ bắn AI noise mà người chơi không nghe gì; (b) **Bật/tắt đèn pin điện thoại (`flashlight_toggled`)** — dùng liên tục trong R0–R9 tối; (c) Nối **chuông báo cháy thật T-212** (`fire_bell_candidate.ogg`) thay `lock_alarm.ogg` tạm nếu chủ dự án duyệt. | **E** (tạo/nối tiếng đập bình kim loại, tiếng click nút điện thoại rất nhẹ, nối chuông T-212); **Integrator** (gọi ở `chapter3_director.gd` / `phone_item.gd`); **B** (nếu đặt thêm mô hình chuông tầng 1) | Click đèn pin: **−46…−44 LUFS** (rất khẽ, không chói); đập bình kim loại: **−34…−32 LUFS** (3D SFX, tầm 25 m); chuông T-212: theo mức đã đo ở preview | Tự tổng hợp Python/FFmpeg (CC0 1.0) + `fire_bell_candidate.ogg` có sẵn |
| **P2** | **Gắn `ReverbZone` cho các khu lớn & 7 phòng tầng 4 mới (T-255, T-261, T-263, T-265):** (a) 7 phòng 401–406, 408 dùng `ROOM` (tránh rơi về khô `0,0` từ hành lang); (b) 2 cầu thang & hành lang nhà B dùng `STAIRS`/`CORRIDOR`; (c) Sảnh nhà ăn 40×24 m dùng `CANTEEN` (chỉnh lại preset từ `0,45/0,80/0,10` lên rộng hơn, dự kiến `~0,82/0,50/0,24`; bếp/kho dùng `ROOM`); (d) Thư viện 3 tầng thêm preset `LIBRARY` (`~0,80/0,70/0,18`, rộng nhưng sách hút âm cao); (e) Sân vận động gắn `STADIUM`. | **E** (chỉnh `CANTEEN`, thêm `LIBRARY` trong `reverb_zone.gd`); **B** (đặt `ReverbZone` trong `floor4_rooms.gd`, `building_b.tscn`, `canteen.tscn`, `library.tscn`, `stadium.tscn`) | Không tăng âm lượng tổng; chỉ chỉnh độ vang nhẹ `wet ≤ 0,24` để không ù/loãng tiếng | Thuần `AudioEffectReverb` sẵn của Godot |
| **P2** | **Mở rộng tiếng cửa (`HingedDoorAudio` / `RoomDoor`) sang các cửa mở bằng tay mới:** 7 phòng tầng 4 (T-255: 7 cửa phòng + 7 cửa nhà tắm + 7 cửa ban công), cửa chính 407, cửa ban công 407 ở C2, cửa thoát hiểm tầng 4 (C3). | **E** (mở rộng `hinged_door_audio.gd` + thêm clip nhẹ cho cửa phòng/cửa sắt thoát hiểm); **Integrator / B** (gắn tín hiệu vào `room_door.gd` & `campus/door.gd`) | Giữ mức nhỏ như T-244 (**−36…−42 LUFS**, player −6 dB, tầm 8 m) | Dùng lại 4 clip T-244 (CC0) + tổng hợp 2 clip cửa sắt thoát hiểm (CC0) |
| **P2** | **Tiếng ù đèn tuýp rất nhẹ cho nhà ăn (20 máng R6) và nhà B tầng 1–3 (15 đèn):** chỉ đặt ở 4–6 điểm đại diện (nhà ăn) và các đèn chính hành lang/sảnh nhà B (không cần 20 nguồn chồng nhau gây ù). | **B / Integrator** (gắn node `LightHum` hoặc `AmbientEmitter` theo đèn); **E** (tinh chỉnh `unit_size`/`max_distance` để không cộng dồn quá to) | Dùng lại `fluorescent_hum.ogg` (**−44 LUFS**, player −12…−10 dB, tầm 5–6 m, bus `Ambience`) | Có sẵn `game/audio/ambience/fluorescent_hum.ogg` (CC0 1.0, đã duyệt D-017) |
| **P3** | **Tiếng cho các tương tác có hình mới ở phòng 407 C4 (T-266) & cột đèn pha sân vận động (T-261):** mở nắp trần gỗ (`FakeCeiling`), mở chớp thông gió kim loại (`FakeVent`), hất nệm/lật vạt gỗ (`bed_slat_flipped`), và tiếng bật cầu dao/ù nhẹ 4 cột đèn pha sân vận động. | **E** (tổng hợp clip ngắn nhẹ); **Integrator** (gắn vào `search_feedback.gd`, `chapter4_director.gd`, `chapter3_director.gd`) | **−42…−38 LUFS**, SFX −4…−6 dB (nhỏ, vừa đủ phản hồi thao tác) | Tự tổng hợp Python/FFmpeg (CC0 1.0) |
| **P3** | **Giọt nước rỉ nhẹ chỗ trần ố/ướt (nếu chủ dự án muốn) & chỉnh vị trí nhỏ ở bệnh viện:** (a) 1–2 điểm nhỏ giọt rất thưa ở cầu thang sập nhà B hoặc kho nhà ăn để khớp bề mặt ướt R0–R9; (b) Dời `HospitalRoom/MonitorAudio` lùi ~0,23 m sát màn hình và nâng `Nurse1`/`Nurse2` lên `y = 1,55 m`. | **B** (`hospital_room.tscn`, điểm emitter nếu chọn); **E** (tư vấn tần suất/gain) | Giọt nước: dùng lại `water_drip_01..03.ogg`, player **−16…−14 dB**, chu kỳ thưa 6–15 s | Có sẵn `game/audio/sfx/water_drip_01..03.ogg` (CC0 1.0) |
| **Không đề xuất thêm** | **Đồng hồ treo tường mới T-281 (`lobby_clock`, `manager_clock`) & `Clock4F`/`KitchenClock`:** mọi đồng hồ trong game đều **dừng kim ở 4:00 sáng** theo cốt truyện động đất (`stopped_hour = 4`, `t281/build_props.py:164`). **Quạt trần nhà ăn (3 quạt):** đứng yên, không quay. | — | Im lặng (trừ khi chủ dự án muốn hiệu ứng kim giây kẹt rất khẽ, xem câu hỏi 3) | — |

---

### 4. Câu hỏi cho chủ dự án

1. **Bước chân ngoài trời & độ to (P1):** Ngoài trời (sân cỏ, đường nhựa, sân lát) và tầng 3/cầu thang thư viện hiện đang kêu tiếng dép gạch men hoặc nhảy to +17 LU trên khán đài/cầu thang thư viện. Chủ dự án muốn:
   - **(Đề xuất A):** Gắn đúng bề mặt (`grass` cho cỏ, `concrete` cho đường nhựa/sân lát/tầng 3 & cầu thang thư viện) và **hạ độ to + làm dịu** bộ `grass`/`concrete` xuống ngang tầm nhỏ nhẹ của `slipper_tile` (−54…−50 LUFS khi đi).
   - **(B):** Giữ nguyên tiếng bước gạch men cho toàn bộ các khu lát gạch/đá mài/sảnh, chỉ tách riêng sân cỏ (`grass`) và đường nhựa/xi măng (`concrete`) ở mức nhỏ.
2. **Mặt sàn ướt bóng (R0–R9) và tiếng mưa/nhỏ giọt:**
   - Ở **Chương 4**, `drizzle.ogg` hiện chỉ kêu trong thư viện mà tắt khi ra đường. Chủ dự án đồng ý **(Đề xuất A)** bật mưa phùn rất nhẹ cả ngoài trời ở C4 (nhỏ hơn chút khi vào trong thư viện), hay **(B)** bỏ hẳn mưa phùn ở C4?
   - Ở **Chương 1–3**, mặt sàn ướt bóng chủ dự án muốn hiểu là **sàn ẩm sau cơn mưa đã tạnh — không thêm tiếng mưa** (Đề xuất: giữ im, chỉ thêm tối đa 1–2 chỗ nhỏ giọt rất thưa ở cầu thang sập/nhà ăn nếu muốn), hay muốn thêm **tiếng mưa phùn rất khẽ ngoài trời**?
3. **Đồng hồ treo tường mới ở sảnh & phòng quản lý (T-281):** Hình ảnh các đồng hồ đều **dừng kim ở 4:00 sáng** (trùng giờ động đất). Chủ dự án chọn:
   - **(Đề xuất A):** Giữ **im lặng** để khớp tuyệt đối với chi tiết kim đứng yên lúc 4:00.
   - **(B):** Thêm tiếng kim giây kẹt/giật rất khẽ (cứ 1 giây cạch nhẹ tại chỗ, −54…−50 LUFS) ở sảnh và phòng quản lý để tăng cảm giác rợn.
4. **Đèn tuýp nhà ăn (20 đèn R6) & nhà B tầng 1–3 (15 đèn):** Chủ dự án có muốn thêm tiếng ù đèn tuýp rất nhỏ (`fluorescent_hum.ogg`, đã duyệt D-017) tại vài điểm đại diện ở sảnh nhà ăn và hành lang nhà B không? **(Đề xuất: Có**, đặt thưa 4–6 điểm với mức nhỏ hơn tầng 4 khoảng 2 dB để chỉ nghe khi đứng gần, không ù nền).
5. **Tiếng đèn pin, đập bình chữa cháy 2F, cửa mở bằng tay mới (7 phòng tầng 4, cửa 407, cửa thoát hiểm) & chuông báo cháy T-212:** Chủ dự án đồng ý làm gói bổ sung tiếng thao tác nhỏ nhẹ này ở lượt sau không? **(Đề xuất: Có**, ưu tiên trước tiếng đập bình 2F, click đèn pin và mở rộng `HingedDoorAudio` cho các cửa tầng 4).

---

### 5. Yêu cầu thay đổi ngoài phạm vi

Chưa yêu cầu thay đổi nào trong lượt khảo sát này. Nếu chủ dự án duyệt các đề xuất trên, các hạng mục ngoài phạm vi lane E sẽ được tách card riêng cho integrator (`chapter3_director.gd`, `chapter4_director.gd`, `phone_item.gd`) và lane B (surface collider, `ReverbZone`, `LightHum` trong scene level).

---

### 6. Kiểm tra trước khi bàn giao

- Đã lấy khoá `D:\GAME_WORK\GODOT_DANG_CHAY.txt` (chế độ `CreateNew`), chạy nền trước, và xoá khoá khi xong.
- Không chạy full test, không chạy bot, không đo FPS.
- `game/default_bus_layout.tres` không thay đổi (`git status` sạch ngoài file card này).
- Kết quả test lọc âm thanh:

```text
pwsh tools/test.ps1 -Filter audio
RESULT: 133 passed, 0 failed
```

- Blocked: không.

## Review (integrator, 13/12/2026)
- **Đạt.** Chỉ sửa card; test `audio` 133/0 (lane E).
- Integrator kiểm lại hai lỗi thật (không phải lựa chọn thiết kế):
  1. `chapter3_director.gd` tạo `Ch3Environment` bằng code mà không gán `insect_emitters`, `scream_points`, nên tiếng côn trùng sân vẫn kêu ở tầng 4 chương 3–4 và tiếng hét xa không chạy. Có từ trước, không do R0–R9.
  2. `library.tscn` `Stairs0`, `Stairs1` thiếu `metadata/surface`, nên bước chân rơi về `concrete` và to hơn.
- Các đề xuất ở mục 4 của Handoff chờ chủ dự án chọn; sau đó integrator viết card sửa.
