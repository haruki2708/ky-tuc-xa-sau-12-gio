# T-287 — Tìm vì sao `test_t267_a30` hỏng khi chạy sau `test_t261`…`test_t266`
- Lane: **C** (Gemini, Google AI Ultra, `gemini-4-neon-xhigh`; D-216, D-219) | Trạng thái: **giao 14/12/2026** | Nhánh: `lane-c/T-287-t267-a30-order`.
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
