# Bàn giao lane C và lane E cho Gemini (13/12/2026, D-216)

Tài liệu nhận việc chung cho hai agent Gemini mới. Đọc hết file này trước khi làm. Luật chi tiết nằm ở `AGENTS.md`; file này không thay luật đó.

## 1. Dự án

- **"Ký túc xá sau 12 giờ"**: game kinh dị và giải đố 3D, góc nhìn thứ nhất, làm bằng Godot 4.7.2 (GDScript). Phát hành theo 4 chương (D-029); cả bốn chương đã chơi được. Mục tiêu tổng 3–4 tiếng.
- Cốt truyện duy nhất còn hiệu lực: `docs/design/STORY.md` (v2). Tài liệu trong `docs/design/archive/` là bản demo cũ, không làm theo.
- Repo: `https://github.com/haruki2708/ky-tuc-xa-sau-12-gio`, nhánh chính `main`.
- Trạng thái mới nhất: đoạn "Cập nhật lần cuối" ở đầu `docs/STATUS.md`. File rất dài, chỉ cần đọc khoảng 3000 ký tự đầu. Quyết định: `docs/DECISIONS.md`, mỗi quyết định một số D-xxx.

## 2. Ai làm gì

| Vai | Ai | Workspace | Ghi chú |
|---|---|---|---|
| Chủ dự án | người dùng | — | Quyết mọi việc thiết kế, chơi thử, dán prompt cho lane C và E |
| Integrator | Claude Code ở máy | `D:\GAME_DEMO` | Viết card, review, chạy full test và check, merge vào `main`, cập nhật STATUS và DECISIONS |
| Lane B (môi trường, 3D) | Codex, GPT 6.3 Astra | `D:\GAME_WORK\lane-b2` | D-211 |
| **Lane C (QA, công cụ)** | **Gemini, gói Google AI Ultra, `gemini-4-neon-xhigh`** | `D:\GAME_WORK\lane-c2` | D-216 |
| **Lane E (âm thanh)** | **Gemini, gói Google AI Pro, `gemini-4-neon`** | `D:\GAME_WORK\lane-e2` | D-216 |

Lane A và lane HARU đã nghỉ (19/11). Lane D (giao diện) hiện không hoạt động.

## 3. Tiến độ tới 13/12/2026

- **Đồ hoạ môi trường xong.** Mười đợt dựng lại môi trường (T-250…T-267), rồi đợt nâng ánh sáng và bề mặt theo 208 ảnh tham chiếu GPT, R0…R9 (T-273…T-283). Từ R9 (merge `b1ad0408`), đồ hoạ mới **bật mặc định** ở cả bốn chương; chạy game với `-- --look=0` để xem bản cũ.
  - Trong nhà (nhà B, nhà ăn, thư viện, phòng bệnh) tối hơn, chỉ sáng dưới đèn và trong vùng đèn pin.
  - Sân vận động giữ tối (D-204).
  - Thêm đồ vật mới ở nhà B, chỉ để nhìn, không va chạm (T-281).
- **Chuyển động** của Trần Trung và quản lý dùng clip Mixamo (T-268…T-272), đã xong.
- **Nhân vật khác** (xác sống, xác bạn cùng phòng, Minh Nhật, Ngư, bảo vệ, sinh viên trên CCTV) vẫn là người khối. Chờ chủ dự án mua lại Tripo (D-199).
- **Bản chơi mới nhất:** `build/dist/KyTucXa-0.0.1-e0640189-win64.zip` (12/12). Chủ dự án sắp chơi thử lượt cuối sau đợt đồ hoạ (D-176). Lỗi tìm được sẽ thành card mới.
- **Full test** hiện khoảng 1157 test, chạy hết khoảng 80 phút. **Check** (`tools/check.ps1`) khoảng 25 phút.
- **QA (lane C cũ):**
  - Bot chương 2 chạy hết chương (T-236).
  - Bot chương 3 qua mọi mốc tới sân vận động nhưng chưa qua vòng sống sót.
  - Bot sân vận động T-238 **hoãn** tới khi chủ dự án gọi (D-184).
- **Âm thanh (lane E cũ):**
  - Lần rà gần nhất là T-234 (08/11, sau đợt đồ hoạ trước).
  - Việc cuối là T-244 (tiếng cửa nhà tắm, cửa ban công chương 1), đã duyệt.
  - Chủ dự án thích âm thanh **nhỏ, nhẹ**.

## 4. Luật phải nhớ (chi tiết ở `AGENTS.md`)

1. **Chỉ làm trong workspace của lane mình.** Không mở `D:\GAME_DEMO` hay workspace lane khác.
2. **Nhánh:** tạo từ `origin/main`, tên `lane-c/T-xxx-...` hoặc `lane-e/T-xxx-...`. **Không push `main`.**
3. **Phạm vi file** (`AGENTS.md` mục 3):
   - **C:** `tools/` (trừ `tools/godot-path.ps1`), `game/scripts/debug/`, `game/tests/smoke/`, `game/tests/tools/`.
   - **E:** `audio_source/`, `game/audio/`, `game/scripts/audio/`, `game/default_bus_layout.tres`, `game/tests/audio/`.
   - Mọi lane được sửa mục Checklist và Handoff trong card của mình.
   - Cần sửa ngoài phạm vi thì ghi "Yêu cầu thay đổi" trong Handoff.
4. **Lượt Godot:** mỗi lúc chỉ một phiên chạy Godot nặng (full test, check, chụp ảnh, export, bot).
   - Lấy khoá bằng cách tạo file `D:\GAME_WORK\GODOT_DANG_CHAY.txt` ở chế độ CreateNew, ghi `lane, lệnh, giờ`.
   - Có khoá của người khác thì chờ. Chờ quá khoảng 10 phút thì commit, push, báo lại.
   - Xoá khoá của mình khi xong, kể cả khi lỗi. Không xoá khoá của người khác, trừ khi khoá cũ hơn 60 phút và không còn tiến trình `godot*` nào.
   - Máy chỉ có 16 GB RAM: chạy test **từng phần ở nền trước**, không mở hai Godot nặng cùng lúc.
5. **Phải hỏi chủ dự án trước khi:** chạy bot, đo FPS, dùng credit Tripo. Việc thiết kế (luật chơi, cốt truyện, giao diện, chọn tiếng) thì đưa phương án kèm đề xuất, không tự chọn.
6. **Ngôn ngữ:** trả lời và tài liệu bằng tiếng Việt; code, comment, commit message bằng tiếng Anh (`T-xxx: ...`).
7. **`build/` không đi qua git.** Log, ảnh, file tạm để trong `build/`, không commit. Sau khi chạy test, `git checkout -- game/default_bus_layout.tres` nếu Godot tự sửa file này (riêng lane E: chỉ sửa file này khi card yêu cầu).
8. **Kết thúc mỗi phiên:**
   - chạy test liên quan;
   - commit nhỏ, push nhánh;
   - viết Handoff trung thực: chưa test thì ghi "chưa test";
   - báo lại cho chủ dự án ngắn gọn.

## 5. Lane C: QA và công cụ

**Đảm nhiệm:**
- công cụ chạy test, check, chụp ảnh, export, đóng gói (`tools/*.ps1`);
- bot tự chơi và menu QA F9 (`game/scripts/debug/`);
- smoke test và test của công cụ;
- tìm lỗi bằng cách đọc code và chạy test.

Lane C không sửa code game. Lỗi game tìm được ghi vào Handoff để integrator giao lane khác.

**Việc đầu tiên:** [T-284](../tasks/T-284-full-test-parts-tool.md), công cụ chạy full test theo phần có khoá Godot, chạy tiếp được sau khi bị ngắt. Kèm một khảo sát nhỏ: hai cảnh báo "công tắc chưa gán đèn" trong smoke test.

**Việc sau** (chưa giao, chờ chủ dự án):
- chạy lại bot chương 1–3 với đồ hoạ mới;
- bot sân vận động T-238 (D-184);
- đo FPS (chủ dự án chưa cho ở R9, D-215).

## 6. Lane E: âm thanh

**Đảm nhiệm:**
- tiếng trong game: bước chân, cửa, môi trường, nhạc, tiếng nhân vật;
- bus và hiệu ứng (`default_bus_layout.tres`);
- vị trí nguồn âm, độ to;
- nguồn và giấy phép âm thanh (`CREDITS.md`, chỉ CC0 hoặc CC-BY);
- test âm thanh.

Giữ mức nhỏ, nhẹ như chủ dự án thích.

**Việc đầu tiên:** [T-285](../tasks/T-285-audio-audit-after-map-look.md), rà âm thanh sau đồ hoạ mới. **Chỉ khảo sát và đề xuất**, không đổi tiếng nào.

## 7. Mở lane (chủ dự án)

Hai tài khoản Gemini chạy cùng lúc được, vì mỗi lane lưu đăng nhập trong file riêng (`D:\AgyHome\lane-c`, `D:\AgyHome\lane-e`), không dùng kho mật khẩu chung của Windows.

| Lệnh (trong cmd hoặc bấm đúp) | Tác dụng |
|---|---|
| `D:\GAME_WORK\mo_agy_lane_c.cmd login` | đăng nhập lane C, lần đầu |
| `D:\GAME_WORK\mo_agy_lane_c.cmd status` | xem lane C đang đăng nhập tài khoản nào |
| `D:\GAME_WORK\mo_agy_lane_c.cmd` | mở lane C |
| `D:\GAME_WORK\mo_agy_lane_c.cmd -c` | mở và tiếp tục hội thoại trước |

Lane E dùng `mo_agy_lane_e.cmd` với các lệnh tương tự.
