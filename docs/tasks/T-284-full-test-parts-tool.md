# T-284 — Công cụ chạy full test theo phần, có khoá Godot, chạy tiếp được khi bị ngắt
- Lane: **C** (Gemini, Google AI Ultra, `gemini-4-neon-xhigh`; D-216) | Trạng thái: **giao 13/12/2026** | Nhánh: `lane-c/T-284-full-test-parts-tool`.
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
(lane C điền)
