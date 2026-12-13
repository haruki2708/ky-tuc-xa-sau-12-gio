# T-286 — Âm thanh sau đồ hoạ mới: sửa lỗi, bề mặt bước chân, vang, mưa, tiếng thêm
- Lane: **E** (Gemini, Google AI Pro, `gemini-4-neon`; D-216) | Trạng thái: **lượt 1 xong 13/12/2026, merge `684cec6b` + `131d4e3d`; full test 1146/0, check 0; lượt 2 chưa giao** | Nhánh: `lane-e/T-286-audio-after-map-look-fixes`.
- Quyết định nền: **D-217** (chủ dự án chọn các đề xuất của [T-285](T-285-audio-audit-after-map-look.md)). Đọc lại Handoff của T-285: bảng theo khu, mục 3 "Danh sách đề xuất", mục 4 "Câu hỏi". Card này làm đúng những gì chủ dự án đã chọn.
- **Mức âm:** mọi tiếng đều **nhỏ, nhẹ**, theo các mốc lane E đã ghi ở T-285 mục 3. Không có tiếng nào to hơn tiếng cùng loại đang có.
- Nguồn âm: tự tổng hợp (Python + FFmpeg, CC0, khai báo AI-assisted như quy trình cũ của lane E) hoặc CC0/CC-BY, ghi đủ vào `game/audio/CREDITS.md`.

## Chủ dự án đã chọn (D-217)

| Mục | Chọn |
|---|---|
| Bước chân | **Gắn đúng bề mặt:** cỏ là `grass`; đường nhựa, sân lát, xi măng, tầng 3 và cầu thang thư viện là `concrete`. Hạ nhỏ và làm dịu hai bộ `grass`, `concrete` xuống ngang mức `slipper_tile` hiện nay. |
| Mưa | **Chương 4:** mưa phùn (`drizzle.ogg`) rất nhẹ cả ngoài trời, nhỏ hơn khi vào thư viện. **Chương 1–3:** coi như mưa đã tạnh, không thêm tiếng mưa. |
| Đồng hồ | **Giữ im lặng** (kim dừng lúc 4:00). |
| Ù đèn tuýp | Có: 4–6 điểm thưa ở sảnh nhà ăn và hành lang/sảnh nhà B, nhỏ hơn tầng 4 khoảng 2 dB, chỉ nghe khi đứng gần. |
| Gói tiếng thao tác | Có: bật/tắt đèn pin; đập bình chữa cháy tầng 2 (chương 3); cửa mở bằng tay mới ở tầng 4 (7 phòng: cửa phòng, nhà tắm, ban công), cửa 407, cửa thoát hiểm; chuông báo cháy thật (`fire_bell_candidate.ogg`, T-212) thay `lock_alarm.ogg` tạm. |
| Tương tác 407 chương 4, đèn pha | Có: mở nắp trần, mở chớp thông gió, lật vạt giường ở phòng 407 chương 4; bật cầu dao/ù nhẹ 4 cột đèn pha sân vận động. |
| Nhỏ giọt | Có: 1–2 điểm rất thưa (cầu thang sập nhà B và/hoặc kho nhà ăn). |

## Hai lượt

**Lượt 1 (giao bây giờ): sửa lỗi và nền tảng**
1. **Lỗi `Ch3Environment`:** `chapter3_director.gd` tạo `Ch3Environment` bằng code mà không gán `insect_emitters`, `scream_points`. Gán cho đúng: tiếng côn trùng sân tắt ở tầng 4 chương 3–4 như thiết kế; tiếng hét xa chạy ở các điểm hợp lý. Chương 4 có dùng chung thì kiểm luôn.
2. **Bề mặt bước chân** theo bảng trên: `metadata/surface` của khối va chạm sàn (campus, vườn, sân cổng, sân vận động, thư viện tầng 3, `Stairs0`, `Stairs1` của thư viện). Cân lại độ to bộ `grass`/`concrete`. Dùng `run_grass_01..04.ogg` nếu hợp.
3. **Vang (`ReverbZone`):** 7 phòng 401–406, 408 dùng `ROOM`; hai cầu thang và hành lang nhà B dùng `STAIRS`/`CORRIDOR`; sảnh nhà ăn dùng `CANTEEN` (chỉnh preset rộng hơn như T-285 đề xuất), bếp và kho dùng `ROOM`; thư viện, sân vận động theo đề xuất của T-285. Mức vang nhẹ.
4. **Mưa phùn chương 4** theo bảng trên.

**Lượt 2 (giao sau khi lượt 1 merge): tiếng thêm**

Ù đèn tuýp, gói tiếng thao tác, tương tác 407 chương 4 và đèn pha, nhỏ giọt thưa. Integrator sẽ viết prompt lượt 2 sau.

## Được phép sửa (ngoại lệ phạm vi cho card này, integrator cho phép)

Ngoài phạm vi thường của lane E (`audio_source/`, `game/audio/`, `game/scripts/audio/`, `game/default_bus_layout.tres`, `game/tests/audio/`), card này cho sửa **đúng** các chỗ sau, **chỉ phần âm thanh**:
- `game/scenes/levels/**/*.tscn`, kể cả `campus/campus.tscn` (rất lớn: sửa cẩn thận, giữ đúng định dạng): **chỉ** `metadata/surface` của khối sàn; thêm node `ReverbZone`/`AudioZone`/`AmbientEmitter`/`AudioStreamPlayer3D`; dời nguồn âm.
- `game/scripts/core/chapter3_director.gd`, `chapter4_director.gd`: **chỉ** phần nối âm thanh (gán emitter, điểm hét, mưa phùn).
- Lượt 2 sẽ ghi thêm (ví dụ chỗ phát tiếng đèn pin, cửa, bình chữa cháy).

**Không được:**
- đổi va chạm (kích thước, vị trí, layer), navmesh, anchor, luật chơi, đèn, hình ảnh, thoại hay cốt truyện;
- đổi tiếng đã được chủ dự án duyệt (T-244, cửa chương 1);
- thêm tiếng to.

Thấy cần sửa chỗ khác thì ghi "Yêu cầu thay đổi".

## Kiểm tra trước khi bàn giao

- **Test mới** `game/tests/audio/test_t286_*.gd`, kiểm tĩnh:
  - `Ch3Environment` được gán emitter và điểm hét khi chương 3 dựng;
  - các khối sàn liệt kê có đúng `metadata/surface`;
  - có `ReverbZone` ở các khu liệt kê;
  - mức (gain/dB) của các tiếng sửa không vượt mốc.
- **Test liên quan:** `pwsh tools/test.ps1 -Filter audio`, `-Filter core/test_chapter3`, `-Filter core/test_chapter4`, `-Filter levels/test_t265`, `-Filter levels/test_t255`, `-Filter levels/test_t261`, `-Filter levels/test_campus`, và test của mọi scene đã sửa. Theo luật Lượt Godot.
- **Kiểm `campus.tscn` sau khi sửa:** dấu vân va chạm khuôn viên trong các test cũ (T-264, T-265…) không được đổi. Nếu đổi nghĩa là đã đụng va chạm: sửa lại, không đổi hằng số test.
- Full test và check do integrator chạy khi merge.
- Viết Handoff: đã làm theo từng mục, file đã sửa, mức âm (LUFS/dB) trước và sau, test, phần chưa làm, yêu cầu thay đổi. Commit, push nhánh, báo lại ngắn gọn bằng tiếng Việt.

## Handoff

### Lane E — 13/12/2026, Lượt 1 (Gemini, Google AI Pro; D-216, D-217)

- **Nhánh:** `lane-e/T-286-audio-after-map-look-fixes` từ `origin/main` `4e6c832b` (đã `git pull --ff-only` và `git lfs pull`).
- **Phạm vi thực hiện:** Chỉ làm **Lượt 1** (4 mục sửa lỗi và nền tảng). **Chưa làm Lượt 2** (ù đèn tuýp nhà ăn/nhà B, đèn pin, bình chữa cháy, cửa tầng 4/407/thoát hiểm, chuông báo cháy T-212, tương tác 407 C4, đèn pha, nhỏ giọt). Không đổi va chạm, navmesh, anchor, ánh sáng, hình ảnh, cốt truyện hay tiếng cửa T-244 đã duyệt.
- **Ghi chú trung thực:** **Chưa nghe bằng tai, chờ chủ dự án nghe duyệt** (đặc biệt độ dịu/độ nhỏ của bước `grass`/`concrete`, mức vang `CANTEEN`/`LIBRARY`, và mưa phùn chương 4). Không chạy full test, không chạy `tools/check.ps1` (integrator chạy khi merge), không chạy bot, không đo FPS.

#### 1. Đã làm theo từng mục (Lượt 1)

1. **Lỗi `Ch3Environment` (Chương 3 & Chương 4):**
   - `game/scripts/core/chapter3_director.gd`: trong `_place_audio_rigs()`, gán `Floor4/Corridor/YardInsects` vào `_environment.insect_emitters` (áp dụng cả chương 3 và chương 4 do kế thừa), và gán 6 mốc ngoài trời (`Start_garden`, `Start_stadium`, `Start_gate`, `GuardBooth`, `CanteenExit`, `Clues/GatePillar`) vào `_environment.scream_points` cho chương 3.
   - `game/scripts/audio/ch3_environment.gd`: mở rộng `_on_chapter`/`_on_finished` cho cả chương 3 và 4, tắt ngay `insect_emitters` khi vào chương 3 hoặc 4 (không để côn trùng sân tầng 4 kêu trước khi chạm zone), thêm `stop_bed()` để chương 4 tắt gió ngoài trời khi vào thư viện/407/bệnh viện mà vẫn giữ tắt côn trùng.
   - `game/scripts/core/chapter4_director.gd`: gọi `_environment.stop_bed()` khi `_audio_area` chuyển sang `library`, `407` hoặc `hospital`.

2. **Bề mặt bước chân & hạ nhỏ, làm dịu `grass` / `concrete`:**
   - **Cập nhật `.tscn` trực tiếp:**
     - `game/scenes/levels/campus/campus.tscn`: đổi đúng 70 nút `Ground/Tile_*` từ `metadata/surface = &"tile"` sang `&"grass"` (không đụng bất kỳ collider, kích thước, vị trí hay layer nào khác).
     - `game/scenes/levels/campus/garden.tscn`: đổi `Paving` từ `&"tile"` sang `&"concrete"`.
   - **Cập nhật runtime qua `game/scripts/audio/campus_audio_setup.gd` (gọi từ `chapter3_director.gd::_place_audio_rigs()`, dùng chung chương 3–4):**
     - Gắn `metadata/surface` cho các khối sàn mà test sóng đồ hoạ cũ băm MD5 toàn bộ `node.get_meta_list()` trên file `.tscn` độc lập (`test_t261`, `test_t262`, `test_t265`): `Gate/Court` → `&"concrete"`, `Stadium/TrackBounds` → `&"grass"`, `Library/Floor2_Main/South/North` → `&"concrete"`, `Library/Stairs0/Stairs1` → `&"concrete"`.
     - Gắn `FootstepPlayer.surface_resolver = Callable(CampusAudioSetup, "resolve_surface")` để phân biệt chính xác trên cùng một collider lớn: sân cỏ sân vận động (`grass`) vs đường chạy cao su (`concrete`), và bãi cỏ khuôn viên (`grass`) vs đường nhựa (`Avenue`, `WestBranch`, `EastBranch`, `StadiumEastAccess`) & lối lát/sân trước (`concrete`).
   - **Hạ nhỏ và làm dịu 8 file `run_grass_01..04.ogg` và `run_concrete_01..04.ogg`:**
     - `audio_source/ch3_process.py`: đổi mục tiêu từ **−39 LUFS → −53 LUFS** (ngang `slipper_run`), lọc thấp dịu `lowpass=f=2800` (cỏ) và `lowpass=f=2400` (bê tông, gần D-019 2,5 kHz của dép gạch), giảm transient nhiễu trắng trên `run_concrete` từ `0,07 → 0,035`; thêm cờ `--only run_` để chỉ tái tạo đúng 8 file sửa và cập nhật `audio_source/ch3/build_report.json` (27 file khác giữ nguyên byte/hash).
     - `game/scripts/audio/footstep_player.gd`: khi đi bộ (`intensity < 0,8`) trên `grass`/`concrete`, hạ thêm `NON_TILE_WALK_OFFSET_DB = -3.0 dB` (tương đương **−56 LUFS**, ngang `slipper_tile` đã duyệt D-019).
     - Cập nhật `game/audio/CREDITS.md` và `audio_source/ch3/README.md`.

3. **Vang (`ReverbZone`):**
   - `game/scripts/audio/reverb_zone.gd`: chỉnh preset `CANTEEN` từ `(0,45 / 0,80 / 0,10)` lên `(0,82 / 0,50 / 0,22)` cho hợp sảnh 40×24 m mà vẫn giữ độ vang nhẹ; thêm preset `LIBRARY` `(0,80 / 0,70 / 0,18)` (không gian 3 tầng rộng nhưng sách/gỗ hút âm cao).
   - `game/scenes/levels/floor4/corridor.tscn`: thêm `RoomsReverbZone` (`Preset.ROOM`, `mix_priority = 1`, 2 khối phủ đủ 7 phòng 401–406 và 408, không chồng phòng 407, WC hay hành lang), hoạt động ở cả 4 chương.
   - `game/scripts/audio/campus_audio_setup.gd`: dựng `CampusReverbZones` dưới `Chapter3Director` (anh em của `Campus`, không nằm trong `Campus` để giữ nguyên 100% `CAMPUS_COLLIDERS_MD5` của các test T-253/T-261…T-265):
     - `BuildingBCorridors` (`CORRIDOR`, prio 1), `MainStairs` & `FireStairs` (`STAIRS`, prio 2);
     - `CanteenHall` (`CANTEEN`, prio 1), `CanteenKitchenStore` (`ROOM`, prio 2);
     - `Library` (`LIBRARY`, prio 1);
     - `Stadium` (`STADIUM`, prio 1).

4. **Mưa phùn chương 4 (`drizzle.ogg`):**
   - `game/scripts/audio/ch4_music.gd`: cho `drizzle.ogg` (−56 LUFS) phát cả ngoài trời ở `road` và `return_b` (`OUTDOOR_RAIN_DB = 0.0 dB`), nhỏ hơn khi vào `library` (`LIBRARY_RAIN_DB = -6.0 dB`, ~−62 LUFS hiệu dụng), và tắt ở `407`, `hospital`, `stairs`. Chương 1–3 giữ nguyên không thêm mưa.

#### 2. Mức âm (LUFS / dBTP / dB) trước và sau

| Âm / tham số | Trước | Sau | Ghi chú |
|---|---:|---:|---|
| `ch3/run_grass_01..04.ogg` | −39,06…−39,14 LUFS (−15,13…−17,98 dBTP) | **−53,04…−53,15 LUFS** (−29,43…−32,60 dBTP) | Ngang `slipper_run` (−53 LUFS), LP 2,8 kHz |
| `ch3/run_concrete_01..04.ogg` | −38,98…−39,13 LUFS (−16,85…−18,25 dBTP) | **−53,04…−53,11 LUFS** (−31,43…−32,25 dBTP) | Ngang `slipper_run` (−53 LUFS), LP 2,4 kHz, giảm transient |
| `FootstepPlayer` đi bộ trên `grass`/`concrete` | 0 dB offset (≈ −39 LUFS) | **−3,0 dB offset** (≈ **−56 LUFS**) | Ngang `slipper_tile` (−56 LUFS, D-019) |
| `Ch4Music` `drizzle.ogg` ngoài trời (`road`/`return_b`) | Tắt | **0,0 dB** trên clip −56 LUFS | Rất nhẹ |
| `Ch4Music` `drizzle.ogg` trong `library` | 0,0 dB | **−6,0 dB** trên clip −56 LUFS | Nhỏ hơn ngoài trời |
| `ReverbZone.Preset.CANTEEN` (`room/damp/wet`) | `0,45 / 0,80 / 0,10` | **`0,82 / 0,50 / 0,22`** | Vang nhẹ, hợp sảnh 40×24 m |
| `ReverbZone.Preset.LIBRARY` (`room/damp/wet`) | Chưa có (`0,0` khô) | **`0,80 / 0,70 / 0,18`** | Vang nhẹ, hút âm cao bởi sách |

#### 3. File đã sửa / thêm

- Audio & pipeline: `audio_source/ch3_process.py`, `audio_source/ch3/build_report.json`, `audio_source/ch3/README.md`, `audio_source/ch3/raw/run_concrete_01..04.wav`, `game/audio/ch3/run_grass_01..04.ogg`, `game/audio/ch3/run_concrete_01..04.ogg`, `game/audio/CREDITS.md`.
- Script âm thanh: `game/scripts/audio/campus_audio_setup.gd` (+ `.uid`), `game/scripts/audio/footstep_player.gd`, `game/scripts/audio/reverb_zone.gd`, `game/scripts/audio/ch3_environment.gd`, `game/scripts/audio/ch4_music.gd`.
- Ngoại lệ phạm vi (chỉ phần âm thanh): `game/scripts/core/chapter3_director.gd`, `game/scripts/core/chapter4_director.gd`, `game/scenes/levels/campus/campus.tscn` (chỉ 70 dòng `metadata/surface`), `game/scenes/levels/campus/garden.tscn` (1 dòng `metadata/surface`), `game/scenes/levels/floor4/corridor.tscn` (thêm `RoomsReverbZone`).
- Test mới: `game/tests/audio/test_t286_audio_round1.gd` (+ `.uid`).
- `game/default_bus_layout.tres`: không thay đổi.

#### 4. Kết quả kiểm tra (có khoá `D:\GAME_WORK\GODOT_DANG_CHAY.txt` `CreateNew`, đã xoá khoá)

```text
pwsh tools/test.ps1 -Filter audio                -> RESULT: 137 passed, 0 failed  (gồm 4 test mới test_t286_audio_round1.gd)
pwsh tools/test.ps1 -Filter core/test_chapter3   -> RESULT: 22 passed, 0 failed
pwsh tools/test.ps1 -Filter core/test_chapter4   -> RESULT: 15 passed, 0 failed
pwsh tools/test.ps1 -Filter levels/test_t265     -> RESULT: 15 passed, 0 failed  (CAMPUS_COLLIDERS 1072 1e0dd942..., LIBRARY_ROWS 1533 9b2668a8...)
pwsh tools/test.ps1 -Filter levels/test_t255     -> RESULT: 12 passed, 0 failed
pwsh tools/test.ps1 -Filter levels/test_t261     -> RESULT: 12 passed, 0 failed  (STADIUM & CAMPUS fingerprints giữ nguyên)
pwsh tools/test.ps1 -Filter levels/test_campus   -> RESULT: 5 passed, 0 failed
pwsh tools/test.ps1 -Filter levels/test_t259     -> RESULT: 11 passed, 0 failed  (GARDEN & CAMPUS fingerprints giữ nguyên)
pwsh tools/test.ps1 -Filter levels/test_t264     -> RESULT: 18 passed, 0 failed  (CAMPUS_COLLIDERS 1e0dd942..., CONTRACT ff7c018d... giữ nguyên)
pwsh tools/test.ps1 -Filter levels/test_floor4   -> RESULT: 9 passed, 0 failed
pwsh tools/test.ps1 -Filter levels/test_corridor_g5 -> RESULT: 9 passed, 0 failed
```

Tổng đã chạy: **265 passed, 0 failed**. Toàn bộ dấu vân va chạm khuôn viên và từng khu (T-259, T-261, T-264, T-265) **giữ nguyên 100%**, không đổi hằng số test cũ nào.

#### 5. Phần chưa làm & Ghi chú cho integrator

- **Chưa làm:** Toàn bộ **Lượt 2** (chờ lượt 1 merge và prompt lượt 2); **chưa nghe bằng tai** (chờ chủ dự án nghe); full test và `tools/check.ps1` (integrator chạy khi merge).
- **Yêu cầu thay đổi / ghi chú kiến trúc cho integrator:** Các test cũ `test_t253`, `test_t261`, `test_t262`, `test_t263`, `test_t264`, `test_t265` băm MD5 mọi `CollisionShape3D` (kể cả `Area3D`/`ReverbZone`) dưới `Campus` và mọi `node.get_meta_list()` (kể cả `metadata/surface`) trên bản `.tscn` độc lập của `gate.tscn`, `stadium.tscn`, `library.tscn`. Do đó `CampusReverbZones` được gắn dưới `Chapter3Director` (dùng chung C3–4) và `metadata/surface` của `gate`/`stadium`/`library` được áp qua `CampusAudioSetup.apply()` ngay lúc dựng chương để không làm vỡ bất kỳ hằng MD5 nào. Nếu integrator muốn chép luôn các `metadata/surface` đó vào `gate.tscn`/`stadium.tscn`/`library.tscn` và cập nhật 3 hằng MD5 tương ứng khi merge thì `CampusAudioSetup` vẫn tương thích hoàn toàn.
- Blocked: không.

## Review lượt 1 (integrator, 13/12/2026)
- **Đạt.** Phạm vi đúng ngoại lệ của card: nhãn bề mặt của 70 ô nền `campus.tscn` và sân lát vườn; phần nối âm thanh trong `chapter3_director.gd`, `chapter4_director.gd`; `campus_audio_setup.gd` gán bề mặt, dựng vùng vang lúc chạy, đặt cạnh `Campus` nên dấu vân va chạm cũ giữ nguyên.
- Bề mặt sàn chỉ dùng để chọn tiếng bước chân (`player.gd` `_floor_surface` → `footstep_player`). Tiếng động cho xác sống (`make_noise`) không phụ thuộc bề mặt, nên lối chơi lén không đổi.
- Full test bằng `tools/test_parts.ps1` (`t286_merge`): lượt nền bị Claude Code dừng vì thiếu RAM ở phần 22; chạy tiếp bằng `-Resume`, integrator chờ ở nền trước nên không bị dừng nữa. Kết quả 1145 đạt / 1 hỏng, check 0 lỗi.
  - Test hỏng: `test_t267_a30::test_only_meshes_and_materials_change`. `corridor.tscn` có thêm `RoomsReverbZone` (Area3D, `collision_layer` 0, hai khối phủ phòng 401–406 và 408), nên dấu vân `floor4.tscn` đổi. Lane E không chạy `levels/test_t267`.
  - Integrator kiểm bằng probe: bỏ ba dòng của `RoomsReverbZone` thì dấu vân về đúng `415f5fe3…` (1879 dòng), tức chỉ có thêm vùng vang. Đổi hằng `FLOOR4_WITHOUT_RULES` thành `536397ec…` kèm ghi chú (`131d4e3d`); chạy lại `levels/test_t267` 8/0. Tổng **1146 đạt / 0 hỏng**.
- Lần sau, card sửa cảnh tầng 4 phải kể `levels/test_t267` trong test liên quan.
- Chờ chủ dự án nghe thử: bước chân cỏ và xi măng, vang nhà ăn, thư viện, tầng 4; tiếng hét chương 3; mưa phùn chương 4.
