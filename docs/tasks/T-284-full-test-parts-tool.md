# T-284 — Công cụ chạy full test theo phần, có khoá Godot, chạy tiếp được khi bị ngắt
- Lane: **C** (Gemini, Google AI Ultra, `gemini-4-neon-xhigh`; D-216) | Trạng thái: **xong 13/12/2026, merge `879f9066`; full test chạy bằng chính công cụ: 25/25 phần, 1142 đạt / 0 hỏng, check 0 lỗi** | Nhánh: `lane-c/T-284-full-test-parts-tool`.
- Đọc trước: [`BAN_GIAO_LANE_C_E_2026-12-13.md`](../handoff/BAN_GIAO_LANE_C_E_2026-12-13.md), `AGENTS.md`, `tools/test.ps1`, `tools/check.ps1`, `game/tests/run_tests.gd`.

## Vì sao

- Máy có 16 GB RAM. Chạy cả full test trong một lần thì có lúc bị dừng giữa chừng vì thiếu bộ nhớ (24/11, 04/12, 12/12).
- Integrator đang chạy test **từng phần** bằng một script riêng, không nằm trong repo.
- **Thứ tự phần có ý nghĩa:** khi `test_t261`…`test_t266` và `test_t267_a30` chạy chung một tiến trình Godot, `test_t267_a30::test_only_meshes_and_materials_change` hỏng (phụ thuộc thứ tự, có từ trước, ghi ở [T-279](T-279-map-look-r6-canteen.md)). Chạy `levels/test_t267` thành phần riêng thì đạt.
- **Tổng số test** từng bị cộng tay sai. Công cụ phải tự cộng.

Bộ lọc của `run_tests.gd` là **chuỗi con của đường dẫn** (`path.contains(filter)`).

## Việc

### 1. `tools/test_parts.ps1`
- **Danh sách phần:** khai báo ngay trong script, mặc định giống integrator đang dùng:
  - `levels/test_t28`, `core`, `smoke`, `ui`, `audio`, `tools`, `player`;
  - `levels/test_c`, `levels/test_f`, `levels/test_g`, `levels/test_k`, `levels/test_m`, `levels/test_p`, `levels/test_room`, `levels/test_s`, `levels/test_w`;
  - `levels/test_t25`, `levels/test_t261`, `levels/test_t262`, `levels/test_t263`, `levels/test_t264`, `levels/test_t265`, `levels/test_t266`, `levels/test_t267`, `levels/test_t27`.
- **Kiểm phủ trước khi chạy:** mỗi file `game/tests/**/test_*.gd` phải khớp **đúng một** phần. File không khớp phần nào, hoặc khớp nhiều phần, thì báo và dừng. Có tuỳ chọn in ra phần đề xuất cho file mới (ví dụ `test_t284_*` cần phần `levels/test_t28`).
- **Khoá Godot:**
  - lấy **một lần** cho cả lượt, bằng CreateNew, ghi `lane/người chạy, test_parts, giờ, PID`;
  - đang có khoá của người khác thì chờ, mỗi 10 giây xem lại;
  - nhả khoá trong `finally`, kể cả khi lỗi hoặc bị Ctrl+C.
- **Chạy từng phần:** gọi `tools/test.ps1 -Filter <phần>`, ghi log riêng từng phần vào `build/test_parts/<tên lượt>/`.
- **Tóm tắt:** dòng `RESULT` của từng phần, và **tổng đạt / tổng hỏng do script tự cộng**, ghi vào `summary.txt` và in ra màn hình.
- **Tuỳ chọn:**
  - `-Check`: chạy `tools/check.ps1` sau cùng;
  - `-From <phần>` hoặc `-Resume <tên lượt>`: chạy tiếp từ phần chưa xong sau khi bị ngắt, không chạy lại phần đã đạt;
  - `-Only <phần,...>`: chạy vài phần.
- **Cuối lượt:** `git checkout -- game/default_bus_layout.tres` nếu file bị Godot đổi.
- Không đổi `tools/test.ps1` hay `tools/check.ps1`, trừ khi thật cần và có ghi lý do.

### 2. Test của công cụ trong `game/tests/tools/`
Dùng cách test tĩnh như các test tools hiện có:
- danh sách phần phủ đủ và không trùng các file test hiện có;
- `levels/test_t267` là một phần riêng;
- script có nhả khoá trong `finally`.

### 3. Khảo sát nhỏ, chỉ báo cáo
Smoke test có hai cảnh báo kiểu "công tắc chưa gán đèn" (lane B thấy ở T-283). Tìm xem đến từ đâu, có từ trước R9 không, có ảnh hưởng tới chơi không. Ghi vào Handoff. **Không sửa code game.**

### 4. Hướng dẫn dùng
Thêm vào đầu script, và tóm tắt cách dùng trong Handoff.

## Kiểm tra trước khi bàn giao

- Chạy công cụ với `-Only levels/test_t28,smoke` (nhanh) và một lần `-Only` có hai phần, rồi thử ngắt giữa chừng và chạy tiếp bằng `-Resume`.
- **Không chạy cả full test**: integrator sẽ chạy bằng chính công cụ này khi merge.
- Test: `pwsh tools/test.ps1 -Filter tools` và `-Filter smoke`.
- Viết Handoff (đã làm, cách dùng, kết quả, khảo sát mục 3, yêu cầu thay đổi nếu có). Commit, push nhánh, báo lại ngắn gọn bằng tiếng Việt.

## Handoff

### Lane C (Gemini), 13/12/2026 — nhánh `lane-c/T-284-full-test-parts-tool`

#### 1. Đã làm
- **Tạo `tools/test_parts.ps1`** (không sửa `tools/test.ps1` hay `tools/check.ps1`):
  - Khai báo `$DefaultParts` gồm đúng 25 phần theo thứ tự của integrator, giữ `levels/test_t267` là phần riêng (chống lỗi thứ tự của `test_t267_a30` khi chạy chung với `test_t261`…`test_t266`).
  - **Chi tiết kỹ thuật tự quyết (phạm vi lane C):**
    - Neo 6 phần theo thư mục thành `tests/core/`, `tests/smoke/`, `tests/ui/`, `tests/audio/`, `tests/tools/`, `tests/player/` thay vì chuỗi con trần (`ui`, `audio`…). Lý do: `run_tests.gd` lọc bằng `path.contains(filter)`; trên `main`, chuỗi trần `ui` khớp thêm 3 file `levels/test_t264_buildings.gd` (7 test), `levels/test_t278_building_b_look.gd` (4 test), `levels/test_t281_building_b_props.gd` (2 test), còn `audio` khớp thêm `player/test_t244_door_audio_wiring.gd` (2 test) — tổng 15 test bị chạy lặp hai lần. Tham số `-Only` và `-From` vẫn nhận tên rút gọn (`core`, `smoke`, `ui`, `audio`, `tools`, `player`) để dùng tiện (ví dụ `-Only levels/test_t28,smoke`).
    - Kiểm phủ trước khi lấy khoá Godot: duyệt toàn bộ `game/tests/**/test_*.gd`, loại trừ đích danh `res://tests/test_case.gd` (lớp cơ sở `TestCase`, không chứa hàm `test_*`), kiểm tra mỗi file khớp **đúng 1** phần và không có phần trống/trùng. File chưa phủ hoặc trùng nhiều phần thì dừng ngay và in phần đề xuất (nhóm `test_t284_*` → `levels/test_t28`, `test_t290_*` → `levels/test_t29`, `test_t26x` giữ tách từng phần). Có tuỳ chọn `-SuggestParts` chỉ kiểm phủ và in đề xuất mà không chạm khoá Godot.
    - Khoá Godot (`D:\GAME_WORK\GODOT_DANG_CHAY.txt`, có thể đổi bằng `-LockPath`): lấy **một lần** cho cả lượt bằng `[IO.FileMode]::CreateNew`, ghi `<lane/người chạy>, test_parts, <giờ>, PID=<pid>`; đang có khoá của người khác thì chờ và kiểm lại mỗi 10 giây (có ghi chú nếu khoá cũ hơn 60 phút và không còn `godot*`/PID); luôn nhả khoá của chính mình trong `finally` (kể cả khi lỗi hoặc Ctrl+C).
    - Chạy từng phần qua `pwsh -NoProfile -File tools/test.ps1 -Filter <phần>`, ghi log trực tiếp từng dòng vào `build/test_parts/<tên lượt>/<stt>_<tên phần>.log`, lưu trạng thái nguyên tử (`state.json.tmp` → `state.json`) và cập nhật `summary.txt` sau mỗi phần với dòng `RESULT` từng phần và tổng đạt/hỏng tự cộng.
    - Hỗ trợ `-Check` (chạy thêm `tools/check.ps1`, ghi `check.log` và đưa kết quả vào `summary.txt`), `-From <phần>`, `-Resume <tên lượt>` (bỏ qua phần đã `PASS`, chạy tiếp phần `PENDING`/`RUNNING`/`FAIL` và cộng gộp tổng cả lượt), `-Only <phần,...>`, `-RunName <tên>`, `-Lane <nhãn>`.
    - Cuối lượt (trong `finally`): chạy `git checkout -- game/default_bus_layout.tres` nếu file vốn sạch trước lượt chạy nhưng bị Godot sửa (nếu file đã có sửa đổi trước lượt thì giữ nguyên).
  - Thêm khối hướng dẫn dùng đầy đủ (comment-based help, xem được bằng `Get-Help tools/test_parts.ps1 -Examples`) ngay đầu script.
- **Thêm test tĩnh `game/tests/tools/test_test_parts_tool.gd`** (và `.uid` do Godot sinh):
  - `test_default_parts_cover_all_tests_exactly_once`: đọc trực tiếp `$DefaultParts` từ `tools/test_parts.ps1` và kiểm mọi file `res://tests/**/test_*.gd` (trừ `test_case.gd`) khớp đúng 1 phần, không phần trùng/rỗng.
  - `test_t267_is_isolated_part`: kiểm `levels/test_t267` là phần riêng, khớp đúng `test_t267_a30.gd` và `test_t267_cctv.gd`, không dính phần nào khác.
  - `test_lock_uses_createnew_and_releases_in_finally`: kiểm đường dẫn `GODOT_DANG_CHAY.txt`, `FileMode]::CreateNew`, vòng chờ `Start-Sleep -Seconds 10`, khôi phục `game/default_bus_layout.tres`, và tách khối `finally { ... }` để xác nhận `Remove-Item` + `$LockPath` (có kiểm `$lockAcquired`) nằm trong `finally`.
  - `test_script_exposes_required_options_and_usage_header`: kiểm phần hướng dẫn đầu file và khai báo tham số `-Check`, `-From`, `-Resume`, `-Only`, `-SuggestParts`.

#### 2. Cách dùng `tools/test_parts.ps1`
- Chạy đủ 25 phần:
  ```powershell
  pwsh tools/test_parts.ps1
  ```
- Chạy đủ 25 phần rồi chạy thêm `tools/check.ps1` trong cùng một lượt khoá Godot:
  ```powershell
  pwsh tools/test_parts.ps1 -Check
  ```
- Chạy nhanh một vài phần (dùng tên phần đầy đủ hoặc tên gọn `core`, `smoke`, `ui`, `audio`, `tools`, `player`):
  ```powershell
  pwsh tools/test_parts.ps1 -Only levels/test_t28,smoke
  ```
- Chạy từ một phần trở về cuối:
  ```powershell
  pwsh tools/test_parts.ps1 -From levels/test_t264
  ```
- Chạy tiếp sau khi bị ngắt (bỏ qua phần đã `PASS`, giữ log cũ và cộng dồn tổng):
  ```powershell
  pwsh tools/test_parts.ps1 -Resume <tên lượt trong build/test_parts/>
  ```
  (Nếu bị ngắt cứng bởi OOM/taskkill khiến tiến trình không vào được `finally`, xoá khoá bỏ lại của chính PID đó ở `D:\GAME_WORK\GODOT_DANG_CHAY.txt` rồi chạy `-Resume`.)
- Kiểm phủ và xem đề xuất phần cho file test mới (không chạy Godot, không lấy khoá):
  ```powershell
  pwsh tools/test_parts.ps1 -SuggestParts
  ```
- Log từng phần và bản tóm tắt nằm ở `build/test_parts/<tên lượt>/summary.txt` (không commit).

#### 3. Kết quả kiểm tra
- Kiểm phủ & đề xuất không chạy Godot:
  - `pwsh tools/test_parts.ps1 -SuggestParts` → `COVERAGE OK: 156 test files across 25 parts (0 uncovered, 0 overlapping).` (exit 0).
  - Thử tạo tạm `game/tests/levels/test_t290_tmp_check.gd` (đã xoá ngay, không chạy Godot) → báo `UNCOVERED` và đề xuất `'levels/test_t29'` (exit 1).
  - Thử đối số xung đột (`-Only smoke -From core`) và phần sai tên → báo lỗi và dừng (exit 1).
- Chạy thật `-Only levels/test_t28,smoke -RunName t284_only_check` (dưới khoá `D:\GAME_WORK\GODOT_DANG_CHAY.txt`, tự lấy và tự nhả):
  - `levels/test_t28`: `RESULT: 11 passed, 0 failed` (73.0s)
  - `tests/smoke/`: `RESULT: 1 passed, 0 failed` (65.3s)
  - Tổng tự cộng trong `build/test_parts/t284_only_check/summary.txt`: **`RESULT: 12 passed, 0 failed`** (exit 0).
- Thử ngắt giữa chừng và chạy tiếp bằng `-Resume` (`-Only levels/test_w,levels/test_g -RunName t284_resume_check`):
  - Ngắt giữa lúc `levels/test_w` đã `PASS` (4/0, ghi lúc `06:55:40.5686634+07:00`) và `levels/test_g` đang `RUNNING`; kiểm `state.json` và `summary.txt` lưu đúng trạng thái ngắt; dọn khoá của PID bị kill cứng.
  - Chạy `pwsh tools/test_parts.ps1 -Resume t284_resume_check`: bỏ qua `levels/test_w` (`[SKIP 1/2] levels/test_w already PASS`, dấu giờ log `16_levels_test_w.log` giữ nguyên không đổi), chạy nốt `levels/test_g` (`RESULT: 3 passed, 0 failed`, 13.6s), tự nhả khoá Godot, tổng kết hợp **`RESULT: 7 passed, 0 failed`** (exit 0).
  - Chạy lại `-Resume t284_resume_check` khi đã xong hết → thoát 0 ngay, không lấy khoá Godot.
- Chạy test bàn giao (dưới khoá Godot `CreateNew`, đã nhả khoá và khôi phục sạch):
  - `pwsh tools/test.ps1 -Filter tools`: **`RESULT: 57 passed, 0 failed`** (gồm 4 test mới trong `test_test_parts_tool.gd`).
  - `pwsh tools/test.ps1 -Filter smoke`: **`RESULT: 1 passed, 0 failed`**.
  - Kiểm parse riêng `res://tests/tools/test_test_parts_tool.gd` bằng Godot `--check-only`: exit 0, không lỗi.
- **Chưa kiểm (đúng phạm vi card):**
  - Chưa chạy đủ cả 25 phần full test và chưa chạy `tools/check.ps1` đầy đủ (card giao integrator chạy khi merge); do đó nhánh `-Check` và `-From` chưa chạy thật qua Godot trong phiên này.
  - Không chạy bot, không đo FPS.

#### 4. Khảo sát mục 3 — hai cảnh báo "công tắc chưa gán đèn" trong smoke test
- **Nội dung log thật khi chạy `smoke`:** xuất hiện đúng 2 cảnh báo giống nhau:
  ```text
  WARNING: Light switch has no assigned light.
     at: push_warning (core/variant/variant_utility.cpp:1033)
     GDScript backtrace (most recent call first):
         [0] _ready (res://scripts/interaction/light_switch.gd:10)
         [1] test_all_scenes_load_and_instantiate (res://tests/smoke/test_smoke_scenes.gd:16)
  ```
- **Đến từ đâu:** `game/tests/smoke/test_smoke_scenes.gd` duyệt mọi file `.tscn` dưới `res://scenes/` rồi `instantiate()` và `tree.root.add_child(instance)` từng scene độc lập. Có đúng 2 prefab dùng lại gắn script `res://scripts/interaction/light_switch.gd` ở nút gốc mà không tự chứa đèn (vì `@export var light: Light3D` do cảnh cha gán trước khi đưa vào cây):
  1. `game/scenes/interaction/desk_lamp_switch.tscn` (kế thừa `light_switch.tscn`, đặt `flag = &"desk_lamp_on"`).
  2. `game/scenes/interaction/light_switch.tscn` (prefab gốc).
  Backtrace chỉ có 2 khung (`_ready` ← `test_all_scenes_load_and_instantiate`), xác nhận hai cảnh báo phát ra trực tiếp khi smoke nạp hai prefab này đứng riêng lẻ, không phải từ bất kỳ cảnh chương chơi nào.
- **Có từ trước R9 không:** **Có, có từ tháng 10/2026**, hoàn toàn không liên quan R9 hay đợt nâng đồ hoạ:
  - `light_switch.gd` (chứa dòng `push_warning`) và `light_switch.tscn` thêm ở commit `5dfefba8` (02/10/2026, T-129).
  - `desk_lamp_switch.tscn` thêm ở commit `0f44e825` (05/10/2026, T-161).
- **Có ảnh hưởng tới chơi không:** **Không.** Mọi cảnh dùng hai prefab này đều gán đèn hợp lệ trước khi vào cây:
  - Chương 1 (`game/scripts/core/chapter1_director.gd:1434-1439`): gán `Room407DeskLamp` (có trong `room_407.tscn:361`) trước `lamp_anchor.add_child(lamp_switch)`.
  - Cảnh demo cũ (`game/scenes/main/main.gd:72-75`): gán `$Floor4/Room407/Room407MainLight` trước `_attach(...)`.
  - Hai scene test `interaction_test.tscn:158-160` và `ch1v2_interactions_test.gd:48-51` đều gán đèn trước.
  - Không sửa code game (để nguyên `push_warning` vẫn có ích để phát hiện nếu sau này có cảnh thật nào quên gán đèn).

#### 5. Còn dở / Yêu cầu thay đổi ngoài phạm vi
- **Còn dở:** không có trong phạm vi lane C.
- **Yêu cầu thay đổi ngoài phạm vi:** không có.
- **Ghi chú nhỏ cho integrator khi merge:** sau khi chuyển 6 phần thư mục sang `tests/<dir>/` để bỏ 15 test chạy lặp (`test_t264_buildings`, `test_t278_building_b_look`, `test_t281_building_b_props`, `test_t244_door_audio_wiring`) và thêm 4 test mới của T-284, tổng số test thật duy nhất của full test dự kiến là **1142** (1138 trên `main` + 4 test mới), không còn bị đếm lặp 15 test như các lượt lọc `ui`/`audio` trước đây.

## Review (integrator, 13/12/2026)
- **Đạt.** Phạm vi đúng lane C (`tools/test_parts.ps1`, `game/tests/tools/test_test_parts_tool.gd`, card). Script chỉ nhả khoá do chính nó lấy, trong `finally`; chỉ trả `default_bus_layout.tres` khi trước lượt file sạch; không xoá gì khác.
- Phát hiện quan trọng: bộ lọc trần `ui` và `audio` khớp nhầm test ở thư mục khác (`building`, `door_audio`), nên các tổng số full test integrator ghi trước đây bị tính trùng khoảng 15 test (kết quả đạt/hỏng không đổi). Công cụ neo các phần thư mục thành `tests/<thư mục>/`.
- Integrator chạy full test khi merge bằng chính công cụ: `pwsh tools/test_parts.ps1 -Check -RunName t284_merge`, 25/25 phần đạt, **1142 đạt / 0 hỏng**, check 0 lỗi (`build/test_parts/t284_merge/summary.txt`). Từ nay integrator dùng công cụ này cho mọi lần merge; bị ngắt thì `-Resume <tên lượt>`.
- Hai cảnh báo smoke: vô hại, có từ T-129/T-161 (tháng 10), không sửa.
