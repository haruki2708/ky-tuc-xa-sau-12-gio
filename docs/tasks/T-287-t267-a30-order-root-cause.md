# T-287 — Tìm vì sao `test_t267_a30` hỏng khi chạy sau `test_t261`…`test_t266`
- Lane: **C** (Gemini, Google AI Ultra, `gemini-4-neon-xhigh`; D-216, D-219) | Trạng thái: **lane C xong 14/12/2026; integrator sửa code game trên nhánh `integrator/T-287-merge` (D-220); chờ merge sau danh sách lỗi chơi thử (D-219)** | Nhánh: `lane-c/T-287-t267-a30-order`.
- Đọc trước: [`BAN_GIAO_LANE_C_E_2026-12-13.md`](../handoff/BAN_GIAO_LANE_C_E_2026-12-13.md), `AGENTS.md`, [T-284](T-284-full-test-parts-tool.md) (công cụ `tools/test_parts.ps1`), [T-267](T-267-realistic-graphics-wave10-cctv-room407.md) (mục a30, quanh dòng 537), [T-286](T-286-audio-after-map-look-fixes.md) (lần đổi dấu vân gần nhất, quanh dòng 144), `game/tests/levels/test_t267_a30.gd`, `game/tests/run_tests.gd`, `tools/test.ps1`.
- **Không merge vào main trước khi chủ dự án gửi danh sách lỗi chơi thử bản `31467bd4` (D-219).** Lane chỉ push nhánh; integrator review, merge sau.

## Vì sao

- `test_t267_a30::test_only_meshes_and_materials_change` tạo cảnh từ file (`instantiate()`, không đưa vào cây). Với mỗi node, test in ra một dòng: đường dẫn, lớp, transform, và với node không phải mesh thì mọi thuộc tính được lưu, kể cả thuộc tính của resource dựng sẵn trong cảnh (`scene_rows`, `_value`). Sau đó test so md5 của các dòng với bản của main.
- **Chạy riêng thì đạt:** `pwsh tools/test.ps1 -Filter levels/test_t267`.
- **Chạy cùng một tiến trình Godot sau `test_t261`…`test_t266` thì hỏng**, ví dụ `-Filter levels/test_t26`. Lỗi có từ trước, ghi ở [T-279](T-279-map-look-r6-canteen.md). Hiện chỉ né bằng cách để `levels/test_t267` thành phần riêng trong `tools/test_parts.ps1` (T-284).
- Cách né đó che mất nguyên nhân. Một test hay một đoạn code để lại trạng thái cho test sau thì có thể làm test khác đạt hoặc hỏng sai. Nặng hơn, đó có thể là **lỗi thật trong game**. Ví dụ: script sửa tại chỗ một resource dùng chung của cảnh đã nạp. Khi đó cảnh tạo lại lần sau (chơi lại sau khi chết, sang chương) nhận giá trị đã sửa, và một chỉnh sửa có thể bị áp hai lần.

## Việc

1. **Tái hiện.** Chạy `pwsh tools/test.ps1 -Filter levels/test_t26` (gồm `test_t261`…`test_t267`) rồi ghi lại:
   - test và assert nào hỏng;
   - các dòng `T267_A30_PRINT` và `T267_A30_FLOOR4` khác gì so với lúc chạy riêng `-Filter levels/test_t267`;
   - cảnh nào lệch: một trong năm cảnh của `SCENES`, hay `floor4.tscn`.
2. **Chia đôi.** Tìm file test ít nhất, và nếu được thì hàm test, mà chạy trước a30 trong cùng tiến trình làm a30 hỏng. `run_tests.gd` chỉ nhận một chuỗi con (`--filter=`), nên để chạy đúng một danh sách file theo thứ tự, được chọn một trong hai cách:
   - thêm **tuỳ chọn mới** vào `run_tests.gd` (ví dụ `--files=a.gd,b.gd`, chạy theo đúng thứ tự). Không đổi cách `--filter=` đang chạy. Có test tĩnh cho tuỳ chọn này trong `game/tests/tools/`;
   - hoặc sửa tạm ở máy, **không commit**.

   Ghi rõ trong Handoff đã dùng cách nào.
3. **Tìm chỗ rò.** Không chỉ so md5. So từng dòng của cảnh lệch giữa lần đạt và lần hỏng, rồi chỉ ra node, thuộc tính và giá trị khác nhau. Sau đó lần ngược tới dòng code đã đổi giá trị đó: code của test, hay code game mà test gọi.
   - Nghi phạm đáng xem trước: resource dựng sẵn trong một file `.tscn` (sub-resource) bị script sửa tại chỗ lúc chạy, không `duplicate()`. ResourceLoader giữ cảnh đã nạp trong cache, nên lần `instantiate()` sau nhận giá trị đã sửa. Ví dụ: `WorldEnvironment.environment`, shape, material của node không phải mesh.
   - Các nghi phạm khác: biến `static`, autoload (`MapLook`…), `ProjectSettings`, `Engine`, group.
4. **Sửa, nếu gọn và nằm trong test.**
   - Test chạy trước không dọn, hoặc sửa resource dùng chung ngay trong test: sửa test đó cho sạch, ví dụ dọn ở `after_each`, `duplicate()` trước khi sửa.
   - Nguyên nhân là **code game** (script trong `game/scenes`, `game/scripts`, `game/rendering`): **không sửa code game**, chỉ báo cáo ba điều:
     - file và dòng;
     - lúc chơi có thể thấy gì, ví dụ một vật hay ánh sáng khác đi tuỳ khu nào nạp trước, hay sau khi chơi lại;
     - cách sửa đề xuất.

     Integrator và chủ dự án quyết.
   - **Không** đổi md5 trong a30 cho qua, **không** nới assert.
5. **Giữ `levels/test_t267` là phần riêng** trong `tools/test_parts.ps1`. Giữ nguyên test `test_t267_is_isolated_part`. Gộp lại hay không thì integrator quyết khi merge.

## Luật

- Luật **Lượt Godot:**
  - khoá `D:\GAME_WORK\GODOT_DANG_CHAY.txt`, tạo bằng CreateNew;
  - có khoá của người khác thì chờ, không xoá khoá của người khác;
  - xoá khoá của mình khi xong, kể cả khi lỗi.
- Chạy Godot ở nền trước. Mỗi lượt `-Filter levels/test_t26` nặng, vì nạp sân vận động, cổng, nhà ăn, thư viện và phòng bệnh. Không chạy hai Godot cùng lúc.
- Chủ dự án sẽ chơi thử bản `31467bd4` vào lúc khác và báo trước. Chủ dự án hay integrator bảo dừng thì:
  1. dừng ở chỗ an toàn;
  2. xoá khoá của mình;
  3. cập nhật Handoff;
  4. push nhánh.
- Không sửa code game, cảnh, asset. Không chạy bot, không đo FPS, không export.

## Kiểm tra trước khi bàn giao

- **Nếu đã sửa,** các lệnh sau phải đạt:
  - `pwsh tools/test.ps1 -Filter levels/test_t26` (a30 đạt khi chạy chung);
  - `-Filter levels/test_t267`;
  - `-Filter tools`;
  - test của file đã sửa, chạy riêng.
- **Nếu không sửa** (nguyên nhân ở code game): ghi cách tái hiện ngắn nhất, gồm những file nào và theo thứ tự nào.
- **Không chạy full test.** Integrator chạy bằng `tools/test_parts.ps1` khi merge.
- Viết mục **Handoff:**
  - cách tái hiện;
  - file và hàm gây rò;
  - node, thuộc tính, giá trị khác nhau;
  - nguyên nhân;
  - đã sửa gì, hoặc cách sửa đề xuất;
  - lệnh đã chạy và dòng `RESULT`;
  - có ảnh hưởng tới lúc chơi không.

  Commit, push nhánh, báo lại ngắn gọn bằng tiếng Việt.

## Handoff

### Lane C (Gemini), 14/12/2026 — nhánh `lane-c/T-287-t267-a30-order`

#### 1. Cách tái hiện
- **Qua `-Filter` có sẵn:**
  ```powershell
  pwsh tools/test.ps1 -Filter levels/test_t26
  ```
  - Chạy riêng `pwsh tools/test.ps1 -Filter levels/test_t267`: đạt (`RESULT: 8 passed, 0 failed`, `T267_A30_FLOOR4 536397eca4bc3b110eeca2e2bcb3565d 1882`).
  - Chạy chung `pwsh tools/test.ps1 -Filter levels/test_t26`: hỏng đúng 1 test `test_t267_a30.gd::test_only_meshes_and_materials_change` (`RESULT: 88 passed, 1 failed`). Cả 5 cảnh trong `SCENES` (`dat_notebook.tscn`, `guitar_songbook.tscn`, `khoa_outlet.tscn`, `trash_bin.tscn`, `room407_anchors.tscn`) giữ nguyên MD5 và số dòng; chỉ lệch `floor4.tscn`: `expected <536397eca4bc3b110eeca2e2bcb3565d> got <400dd2eaf1948d957c8f7106f06d4edd>` (vẫn đúng 1882 dòng).
- **Tái hiện ngắn nhất (2 file theo đúng thứ tự, chọn cách thêm tuỳ chọn `--files=` vào `game/tests/run_tests.gd` theo mục 2 của card):**
  - Chiều hỏng (`test_t266_room407.gd` chạy trước `test_t267_a30.gd`):
    ```powershell
    D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path game res://tests/run_tests.tscn -- --files=levels/test_t266_room407.gd,levels/test_t267_a30.gd
    ```
    → `T267_A30_FLOOR4 400dd2eaf1948d957c8f7106f06d4edd 1882`, `FAIL test_t267_a30.gd::test_only_meshes_and_materials_change`, `RESULT: 8 passed, 1 failed`.
  - Chiều ngược lại (`test_t267_a30.gd` chạy trước `test_t266_room407.gd`):
    ```powershell
    D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path game res://tests/run_tests.tscn -- --files=levels/test_t267_a30.gd,levels/test_t266_room407.gd
    ```
    → `T267_A30_FLOOR4 536397eca4bc3b110eeca2e2bcb3565d 1882`, `RESULT: 9 passed, 0 failed`.
- **Cách chia đôi đã dùng (mục 2):** dùng probe tạm trên máy (đã xoá sạch sau khi đo, log ở `build/t287/probe_bisect.log` và `probe_methods.log`, không commit) để tách theo từng hàm test và so dòng; đồng thời thêm tuỳ chọn `--files=` vào `game/tests/run_tests.gd` (không đổi cách `--filter=` hoạt động) kèm test tĩnh `game/tests/tools/test_run_tests_files.gd` để tái hiện nhanh 2 file trên runner thật.

#### 2. File và hàm gây rò
- **Nguồn gốc trong code game:**
  - `game/scenes/levels/room407/room407.gd`:
    - `_blend()` (dòng 454–465, cụ thể dòng 455–462): ghi 3 metadata trực tiếp lên đối tượng `Environment` đang hoạt động (`target.set_meta(&"outside_lighting", outside)`, `target.set_meta(&"outside_ssao", ...)`, `target.set_meta(&"outside_ssao_radius", ...)`).
    - `_blend_room_lighting()` (dòng 419–440) và `_apply_room_lighting()` (dòng 443–450): gọi `_blend(_environment, ...)` ngay khung đầu tiên `_environment` thay đổi, kể cả khi `camera == null` và `weight == 0.0`.
    - `_exit_tree()` (dòng 410–414): dù comment dòng 411 ghi `# Floor 4's Environment is shared by every instance of the scene: hand it back untouched.`, hàm chỉ gọi `_apply_room_lighting(0.0)` để khôi phục các giá trị số/bool, **không gọi `remove_meta`** cho 3 metadata nói trên (và lúc đổi `_environment` ở dòng 427–429 cũng không gỡ meta khỏi `_environment` cũ).
  - `game/scenes/levels/floor4/floor4.tscn` (dòng 25–34, 179–180): `[sub_resource type="Environment" id="s4"]` không bật `resource_local_to_scene`, nên `ResourceLoader` giữ chung một đối tượng `Environment` cho mọi lần `instantiate()`.
  - Tương tự ở `game/scenes/levels/campus/campus.tscn` (dòng 1426–1435, 10342–10343): `[sub_resource type="Environment" id="s1056"]` cũng dùng chung và bị `room407.gd` gắn cùng 3 metadata.
- **File và hàm test kích hoạt trong nhóm `levels/test_t26`:**
  - Trong `test_t261`…`test_t266`, chỉ có `game/tests/levels/test_t266_room407.gd` nạp `floor4.tscn`.
  - Mọi 7/7 hàm trong `test_t266_room407.gd` đều làm `campus.tscn` (`s1056`) bị dính 3 metadata trên (vì `before_each()` gắn `campus` vào cây, `campus.gd:35-38` tạm gán `floor4/Environment.environment = null` nên `world.environment` là của `campus`).
  - Riêng **2 hàm** trong `test_t266_room407.gd` làm `floor4.tscn` (`s4`) bị dính 3 metadata và đổi MD5 sang `400dd2eaf1948d957c8f7106f06d4edd`:
    1. `test_search_feedback_turns_hatch_and_grille_and_restores` (dòng 253–254: gọi `campus.queue_free(); await wait_frames(3)` khi `floor4` vẫn đang ở trong cây).
    2. `test_door_damage_on_the_tripo_leaf` (dòng 310–311: gọi `campus.queue_free(); await wait_frames(3)` tương tự).
    Khi `campus` thoát cây, `campus.gd::_exit_tree()` (dòng 46–50) trả lại `floor4/Environment.environment = s4`; khung tiếp theo `room407.gd::_blend_room_lighting()` nhận `world.environment == s4` và ghi 3 metadata trực tiếp lên `s4`.
  - **Xác nhận độc lập:** probe nạp duy nhất `floor4.tscn` vào `tree.root` trong 2 khung rồi `queue_free()` (không có `campus`, không chạy `test_t266`) cũng cho đúng cùng mã băm lệch `400dd2eaf1948d957c8f7106f06d4edd` với cùng 3 metadata; xoá 3 metadata đó trên `s4` lập tức trả `floor4.tscn` về đúng `536397eca4bc3b110eeca2e2bcb3565d`. Vì vậy bất kỳ test nào đưa `floor4.tscn` không qua `MapLook` vào cây trước `test_t267_a30` đều sẽ gây cùng lỗi này.

#### 3. Node, thuộc tính và giá trị khác nhau
So từng dòng trong 1882 dòng của `floor4.tscn` (bỏ `RulesPaper`) giữa lần đạt (`536397ec…`) và lần hỏng (`400dd2ea…`): chỉ lệch **đúng 1 dòng duy nhất** (`DIFF[834]`):
- **Node:** `Environment` (`WorldEnvironment`)
- **Thuộc tính:** `environment` (`SubResource("s4")`, lớp `Environment`)
- **Giá trị khác nhau:** mọi thuộc tính ánh sáng/sương/SSAO của `Environment` đều giống hệt bản gốc; bản hỏng có thêm 3 thuộc tính lưu trữ `metadata/*` ở cuối danh sách thuộc tính resource (vì Godot đánh dấu `metadata/*` có cờ `PROPERTY_USAGE_STORAGE`, nên `test_t267_a30.gd::_value()` dòng 147–151 in ra):
  - **Lần đạt (`536397eca4bc3b110eeca2e2bcb3565d`):** kết thúc bằng `...,script:<null>}`
  - **Lần hỏng (`400dd2eaf1948d957c8f7106f06d4edd`):** kết thúc bằng:
    ```text
    ...,script:<null>,metadata/outside_lighting:{ "ambient_light_color": (0.3, 0.39, 0.47, 1.0), "ambient_light_energy": 0.40000000596046, "fog_light_color": (0.06, 0.09, 0.1, 1.0), "fog_density": 0.01200000010431 },metadata/outside_ssao:false,metadata/outside_ssao_radius:1.0}
    ```

#### 4. Nguyên nhân
Lỗi nằm ở **code game** (`game/scenes/levels/room407/room407.gd`, cộng thêm sub-resource `Environment` dùng chung trong `floor4.tscn` và `campus.tscn`):
- `room407.gd` tự sửa tại chỗ `world.environment` bằng cách lưu mốc ánh sáng bên ngoài vào 3 metadata trên chính resource `Environment` đó, nhưng không nhân bản resource và không xoá 3 metadata trong `_exit_tree()` hay khi đổi `_environment`.
- Đáng chú ý là `game/rendering/map_look.gd` (dòng 378–385) trước đây đã phải tự nhân bản `source.duplicate()` và gỡ đích danh đúng 3 metadata (`outside_lighting`, `outside_ssao`, `outside_ssao_radius`) khỏi bản sao (và `hospital_room.gd:14` cũng dùng `duplicate()`), nhưng đường chạy không qua `MapLook` (hoặc `--look=0`) vẫn chạm thẳng vào sub-resource gốc dùng chung.

#### 5. Có ảnh hưởng tới lúc chơi không
- **Khi chơi mặc định (đồ hoạ mới R9 bật, `MapLook.is_on() == true`):** **Không ảnh hưởng.** Cả 4 chương đều chạy `chapter1_main.gd:52` (`add_child(MAP_LOOK.new())`) trong `_ready()` trước khung `_process` đầu tiên; `MapLook._world()` (`map_look.gd:378-401`) nhân bản `Environment` thành bản sao riêng cho từng lần nạp cảnh nên sub-resource gốc không bị sửa, chết chơi lại hay chuyển chương không bị áp lặp.
- **Khi chơi với `-- --look=0` (chế độ đối chiếu đồ hoạ cũ) hoặc cảnh demo cũ `main.tscn` (không có `MapLook`):**
  - Trong lượt chơi thông thường (chết chơi lại `reload_current_scene()`, về menu, sang chương): `_exit_tree()` vẫn gọi `_apply_room_lighting(0.0)` nên các giá trị ánh sáng/sương/SSAO được trả về đúng mốc gốc, người chơi **không thấy ánh sáng bị áp hai lần hay lệch ngay**.
  - **Rủi ro tiềm ẩn:** vì 3 metadata không được gỡ khỏi sub-resource dùng chung, nếu có đoạn mã/cảnh khác chỉnh thông số `Environment` trước lần `Room407._blend()` kế tiếp trong cùng tiến trình (`--look=0`), `_blend()` thấy `has_meta(&"outside_lighting")` vẫn đúng nên sẽ ghi đè lại bằng mốc cũ kẹt trong meta; đồng thời mọi test tự động nạp `floor4.tscn` không có `MapLook` sẽ làm bẩn bản `floor4.tscn` trong cache cho test chạy sau.

#### 6. Đã làm và cách sửa đề xuất
- **Không sửa code game, không sửa cảnh, không đổi MD5 hay nới assert trong `test_t267_a30.gd`.**
- **Giữ nguyên** `levels/test_t267` là phần riêng trong `tools/test_parts.ps1` và giữ nguyên `test_t267_is_isolated_part` (mục 5).
- **Đã thêm trên nhánh này (theo mục 2):**
  - `game/tests/run_tests.gd`: thêm tuỳ chọn `--files=a.gd,b.gd` chạy danh sách file theo đúng thứ tự chỉ định (nhận đường dẫn `res://tests/...`, `levels/...`, `game/tests/...`, hoặc tên file nếu không trùng; báo lỗi rõ nếu thiếu/trùng). Giữ nguyên 100% đường chạy `--filter=`.
  - `game/tests/tools/test_run_tests_files.gd` (và `.uid`): 4 test tĩnh kiểm tra `parse_filter_arg`, `parse_files_arg`, `resolve_file_list` (giữ đúng thứ tự kể cả ngược bảng chữ cái, xử lý file thiếu/trùng) và đảm bảo `--filter=` không đổi.
- **Cách sửa đề xuất cho code game (chờ integrator / lane B quyết định):**
  1. **Trong `game/scenes/levels/room407/room407.gd` (dòng 410–414 và 427–430):** tách một hàm nhỏ (ví dụ `_release_environment()`), khi thoát cây hoặc chuyển sang `Environment` khác thì chỉ khôi phục về `0.0` nếu `_environment.has_meta(&"outside_lighting")` (tránh ghi lại meta nếu một `Room407` khác vừa dọn xong) rồi `remove_meta` cả 3 key (`&"outside_lighting"`, `&"outside_ssao"`, `&"outside_ssao_radius"`). Lưu ý **giữ nguyên** cơ chế ghi `outside_lighting` khi cảnh đang chạy vì `map_look.gd:274-277` đọc/cập nhật meta này để trộn sáng ngoài trời/trong nhà ở chương 3–4. (Có thể thêm chốt không gọi `_blend` khi `weight == 0.0` và `_inside_weight == 0.0` để không chạm `Environment` khi camera không ở trong 407.)
  2. **(Khuyến nghị làm kèm) Trong `game/scenes/levels/floor4/floor4.tscn` (dòng 25, `id="s4"`) và `game/scenes/levels/campus/campus.tscn` (dòng 1426, `id="s1056"`):** bật `resource_local_to_scene = true` trên hai sub-resource `Environment` để mỗi bản `instantiate()` có `Environment` riêng, triệt để không bao giờ rò trạng thái giữa hai lần nạp cảnh. Đã kiểm tra mã nguồn test: `test_t267_a30.gd:148` bỏ qua `resource_local_to_scene` nên MD5 `FLOOR4_WITHOUT_RULES` giữ nguyên, và không có test nào băm raw text của `floor4.tscn` hay `campus.tscn`.

#### 7. Lệnh đã chạy và kết quả `RESULT`
Toàn bộ lệnh Godot chạy ở nền trước dưới khoá `D:\GAME_WORK\GODOT_DANG_CHAY.txt` (`CreateNew`, chờ đúng lượt khi Lane B đang chạy T-288, đã nhả khoá sau mỗi lượt và khôi phục `game/default_bus_layout.tres`). Log cục bộ lưu ở `build/t287/` (không commit).

| Lệnh | Kết quả |
|---|---|
| `pwsh tools/test.ps1 -Filter levels/test_t26` (tái hiện) | `RESULT: 88 passed, 1 failed` (`test_t267_a30.gd::test_only_meshes_and_materials_change`, `T267_A30_FLOOR4 400dd2eaf1948d957c8f7106f06d4edd 1882`) |
| `pwsh tools/test.ps1 -Filter levels/test_t267` (chạy riêng, sau khi sửa `run_tests.gd`) | `RESULT: 8 passed, 0 failed` (`T267_A30_FLOOR4 536397eca4bc3b110eeca2e2bcb3565d 1882`) |
| `godot --headless --path game res://tests/run_tests.tscn -- --files=levels/test_t266_room407.gd,levels/test_t267_a30.gd` | `RESULT: 8 passed, 1 failed` (`T267_A30_FLOOR4 400dd2eaf1948d957c8f7106f06d4edd 1882`) |
| `godot --headless --path game res://tests/run_tests.tscn -- --files=levels/test_t267_a30.gd,levels/test_t266_room407.gd` | `RESULT: 9 passed, 0 failed` (`T267_A30_FLOOR4 536397eca4bc3b110eeca2e2bcb3565d 1882`) |
| `pwsh tools/test.ps1 -Filter tools` | `RESULT: 61 passed, 0 failed` (gồm 4 test mới trong `test_run_tests_files.gd` và 4 test của `test_test_parts_tool.gd`) |
| `pwsh tools/test_parts.ps1 -SuggestParts` | `COVERAGE OK: 159 test files across 25 parts (0 uncovered, 0 overlapping).` (exit 0) |
| Kiểm parse `res://tests/run_tests.gd` và `res://tests/tools/test_run_tests_files.gd` | `EXIT=0` cả hai file |

- **Chưa kiểm / không làm (đúng phạm vi card):** không chạy full test, không chạy `tools/check.ps1` đầy đủ, không chạy bot, không đo FPS, không sửa code game, không merge vào `main` (D-219).
- **Yêu cầu thay đổi ngoài phạm vi:** đề xuất sửa `game/scenes/levels/room407/room407.gd` (và tuỳ chọn `floor4.tscn`, `campus.tscn`) như mục 6 để integrator/lane B xử lý; lưu ý `game/tests/run_tests.gd` đã được thêm `--files=` theo lựa chọn mục 2 của card.

## Review (integrator, 14/12/2026)

- **Đạt.** Integrator đối chiếu với code và xác nhận nguyên nhân. `room407.gd` `_blend()` ghi 3 metadata (`outside_lighting`, `outside_ssao`, `outside_ssao_radius`) lên Environment dùng chung của `floor4.tscn` và `campus.tscn`. Hai chỗ bỏ quên chúng:
  - `_exit_tree()` trả giá trị về như cũ nhưng không xoá metadata;
  - khi Environment của thế giới đổi (campus rời cảnh, hoặc `MapLook` thay bằng bản sao), Environment cũ cũng bị bỏ lại nguyên metadata.
- Tuỳ chọn `--files=` của `run_tests.gd` đạt: `--filter=` chạy như cũ, có 4 test tĩnh.
- **Sửa code game (D-220, integrator, Opus 5.5):** trong `game/scenes/levels/room407/room407.gd`, thêm hàm `_forget()` xoá 3 metadata. Hàm được gọi ở `_exit_tree()`, và khi đổi Environment hay đèn pin thì gọi cho cái bị bỏ lại. Gọi sau `_apply_room_lighting(0.0)`, nên giá trị đã về như cũ trước khi xoá.
  - Không làm đề xuất 2 (`resource_local_to_scene` trong `floor4.tscn`, `campus.tscn`): sửa code là đủ, khỏi đụng file cảnh.
  - Lúc chơi mặc định không đổi gì: `MapLook` vẫn đọc metadata trên Environment đang dùng như trước.
- **Test mới** `game/tests/levels/test_t287_room407_shared_environment.gd` (thuộc phần `levels/test_t28`), 2 ca:
  - phòng 407 rời cảnh: Environment của `floor4.tscn` không còn metadata, giá trị như trước, lần tạo cảnh sau sạch;
  - campus rời cảnh: Environment của `campus.tscn` cũng vậy.

  Có bản sửa: 2 đạt / 0 hỏng. Tạm bỏ bản sửa: 0 đạt / 2 hỏng, đúng các assert về metadata.
- **Test chạy trên nhánh** (khoá Godot, log ở `build/integrator/T287_*`):

  | Test | Kết quả |
  |---|---|
  | `--files=levels/test_t266_room407.gd,levels/test_t267_a30.gd` | 9 đạt / 0 hỏng (`T267_A30_FLOOR4 536397eca4bc3b110eeca2e2bcb3565d`, trước khi sửa 8 / 1) |
  | `levels/test_t26` | 89 / 0 (trước khi sửa 88 / 1) |
  | `levels/test_room` | 70 / 0 |
  | `levels/test_t27` | 13 / 0 |
  | `levels/test_t28` | 13 / 0, chưa gồm test mới |
  | `levels/test_t287` | 2 / 0 |
  | `tools` | 61 / 0 |
  | `core/test_chapter1` | 49 / 0 |
  | `core/test_chapter4` | 15 / 0 |

- **Còn lại khi merge** (sau danh sách lỗi chơi thử, D-219): full test bằng `tools/test_parts.ps1 -Check`. Giữ `levels/test_t267` là phần riêng; gộp lại hay không thì quyết sau.
