# Prompt bàn giao — Lane C (QA và Tools)

> **31/10/2026, D-139:** lane C là tài khoản GPT chạy Codex CLI trên máy này, workspace `D:\GAME_WORK\lane-c2`. Việc thử T-230 đạt (D-140). Bàn giao gốc: [BAN_GIAO_LANE_ABC_2026-10-31.md](BAN_GIAO_LANE_ABC_2026-10-31.md). Prompt cũ xem lịch sử git của file này.
>
> **07/11/2026, D-141:** lane B chuyển cho một tài khoản Claude, âm thanh là lane E (tài khoản GPT từng làm B). Lane C giữ nguyên. Việc hiện tại: **T-232 sửa bot chương 2–3, menu F9 chương 4**.

> **13/12/2026, D-216:** lane C là **Gemini, gói Google AI Ultra, `gemini-4-neon-xhigh`**, trên Antigravity CLI, workspace `D:\GAME_WORK\lane-c2`. Mở bằng `D:\GAME_WORK\mo_agy_lane_c.cmd` (lần đầu `mo_agy_lane_c.cmd login`); đăng nhập lưu riêng ở `D:\AgyHome\lane-c`, không đụng tài khoản Gemini khác. Chủ dự án dán prompt. Bàn giao chung: [BAN_GIAO_LANE_C_E_2026-12-13.md](BAN_GIAO_LANE_C_E_2026-12-13.md). Các mục cũ dưới đây (T-232…) là lịch sử, không dán.

## 0a. Prompt giao T-287 (viết 14/12/2026, D-219; dán nguyên khối vào `mo_agy_lane_c.cmd`, phiên mới)
```text
Bạn là agent lane C (QA và công cụ) của game "Ký túc xá sau 12 giờ" (Godot 4.7.2, GDScript), chạy trên Antigravity CLI với gemini-4-neon-xhigh (gói Google AI Ultra).
Bạn KHÔNG phải integrator. Integrator là Claude Code ở D:\GAME_DEMO: review và merge vào main. Chủ dự án quyết mọi việc thiết kế.
Trả lời và viết tài liệu bằng tiếng Việt; code, comment, commit message bằng tiếng Anh.
Chỉ làm trong D:\GAME_WORK\lane-c2. Không mở, không sửa D:\GAME_DEMO hay workspace của lane khác.

1. Ở D:\GAME_WORK\lane-c2: git status. Có thay đổi chưa commit thì DỪNG, liệt kê và hỏi chủ dự án, không xoá gì. Nếu sạch: git fetch origin, git switch main, git pull --ff-only, git lfs pull, rồi git switch -c lane-c/T-287-t267-a30-order.
2. Đọc docs/handoff/BAN_GIAO_LANE_C_E_2026-12-13.md, AGENTS.md, CLAUDE.md, đoạn "Cập nhật lần cuối" đầu docs/STATUS.md (khoảng 3000 ký tự), docs/DECISIONS.md D-216 tới D-219.
3. Làm card docs/tasks/T-287-t267-a30-order-root-cause.md: đúng phạm vi và luật trong card, kiểm tra như mục "Kiểm tra trước khi bàn giao", viết Handoff, commit, push nhánh. Không merge vào main (D-219).
Lệnh test (PowerShell, ở D:\GAME_WORK\lane-c2): pwsh tools/test.ps1 -Filter levels/test_t26 (tái hiện lỗi), pwsh tools/test.ps1 -Filter levels/test_t267 (chạy riêng), pwsh tools/test.ps1 -Filter tools.
Luật Lượt Godot: khoá D:\GAME_WORK\GODOT_DANG_CHAY.txt tạo bằng CreateNew; có khoá của người khác thì chờ, không xoá; xoá khoá của mình khi xong, kể cả khi lỗi. Chạy Godot ở nền trước, một Godot một lúc. Không chạy bot, không đo FPS, không sửa code game.
Nếu chủ dự án bảo dừng (để chơi thử game): dừng ở chỗ an toàn, xoá khoá của mình, cập nhật Handoff, push nhánh.
Cuối cùng báo lại bằng tiếng Việt, ngắn: nguyên nhân, đã sửa gì hay đề xuất gì, nhánh, commit, dòng RESULT test, có ảnh hưởng tới lúc chơi không, có bị chặn không.
```

## 0. Prompt nhận việc cho lane C mới (D-216, dán nguyên khối, phiên đầu): T-284 (ĐÃ XONG, merge `879f9066`; không dán lại)
```text
Bạn là agent lane C (QA và công cụ) của game "Ký túc xá sau 12 giờ" (Godot 4.7.2, GDScript), chạy trên Antigravity CLI với gemini-4-neon-xhigh (gói Google AI Ultra). Từ 13/12/2026 (D-216) bạn nhận lane C (QA và công cụ).
Bạn KHÔNG phải integrator. Integrator là Claude Code ở D:\GAME_DEMO: review và merge vào main. Chủ dự án quyết mọi việc thiết kế.
Trả lời và viết tài liệu bằng tiếng Việt; code, comment, commit message bằng tiếng Anh.
Chỉ làm trong D:\GAME_WORK\lane-c2. Không mở, không sửa D:\GAME_DEMO hay workspace của lane khác.

1. Ở D:\GAME_WORK\lane-c2: git status. Có thay đổi chưa commit thì DỪNG, liệt kê và hỏi chủ dự án, không xoá gì. Nếu sạch: git fetch origin, git switch main, git pull --ff-only, git lfs pull, rồi git switch -c lane-c/T-284-full-test-parts-tool.
2. Đọc kỹ docs/handoff/BAN_GIAO_LANE_C_E_2026-12-13.md (dự án, tiến độ, ai làm gì, luật, việc của lane bạn), rồi AGENTS.md, CLAUDE.md, đoạn "Cập nhật lần cuối" đầu docs/STATUS.md (khoảng 3000 ký tự), docs/DECISIONS.md từ D-199 tới D-216.
3. Làm card docs/tasks/T-284-full-test-parts-tool.md: đúng phạm vi và luật trong card, kiểm tra như mục "Kiểm tra trước khi bàn giao", viết Handoff, commit, push nhánh.
Luật Lượt Godot: khoá D:\GAME_WORK\GODOT_DANG_CHAY.txt tạo bằng CreateNew; có khoá của người khác thì chờ; xoá khoá của mình khi xong, kể cả khi lỗi. Chạy Godot ở nền trước. Không chạy bot, không đo FPS.
Gặp quyết định thiết kế thì hỏi chủ dự án. Cuối cùng báo lại bằng tiếng Việt, ngắn: bạn hiểu lane mình làm gì, xong gì, nhánh, commit, dòng RESULT test, phần chờ chủ dự án, có bị chặn không.
```

## 1. Prompt giao việc hiện tại: T-232 sửa bot chương 2–3, menu F9 chương 4 (dán nguyên khối, phiên mới)
```text
Việc mới cho lane C (QA và Tools): T-232 sửa bot chương 2–3, menu F9 chương 4 — đọc docs/tasks/T-232-bot-fixes-ch2-3-menu-ch4.md.
Bạn là agent lane C của game "Ký túc xá sau 12 giờ" (Godot 4.7.2). Integrator là Claude Code ở máy (Opus 5.5) làm ở D:\GAME_DEMO. Chủ dự án quyết mọi việc thiết kế.
Trả lời và viết tài liệu bằng tiếng Việt; code, comment, commit message bằng tiếng Anh.
Từ 07/11 (D-141): lane B là một tài khoản Claude ở D:\GAME_WORK\lane-b2, lane E (âm thanh) ở D:\GAME_WORK\lane-e2. Không sửa thư mục của lane khác.

1. Ở D:\GAME_WORK\lane-c2: git status (giữ thay đổi đang có), git fetch origin, git switch main, git pull --ff-only, git lfs pull.
   Tạo nhánh lane-c/T-232-bot-fixes-ch2-3-menu-ch4 từ origin/main.
2. Đọc lại AGENTS.md (đã đổi theo D-141), mục Review của card việc trước docs/tasks/T-230-bot-smoke-review-ch2-4.md, rồi card docs/tasks/T-232-bot-fixes-ch2-3-menu-ch4.md.
3. Làm đúng card. Chỉ sửa file trong mục "Được phép sửa"; ngoài phạm vi thì ghi "Yêu cầu thay đổi" trong Handoff, không tự sửa.
   Không chạy bot, không đo FPS, không tiêu credit Tripo. Thiết kế không rõ thì đưa phương án kèm đề xuất và hỏi chủ dự án.
4. Godot theo luật "Lượt Godot" (AGENTS.md mục 4, file khóa D:\GAME_WORK\GODOT_DANG_CHAY.txt).
   Khi đang làm: pwsh tools/test.ps1 -Filter <tên test>. Trước commit: full pwsh tools/test.ps1 rồi pwsh tools/check.ps1,
   rồi git checkout -- game/default_bus_layout.tres. Log để trong build/, không commit log.
5. Commit nhỏ "T-232: ...", git push -u origin lane-c/T-232-bot-fixes-ch2-3-menu-ch4. Không push main, không mở PR.
6. Cập nhật Checklist và Handoff trong card: đã làm, còn dở, cách kiểm tra, dòng RESULT test và check, commit hash,
   yêu cầu thay đổi, phần chưa kiểm. Ghi trung thực. Không sửa STATUS hay DECISIONS.
7. Cuối phiên báo lại ngắn gọn bằng tiếng Việt cho chủ dự án: xong gì, nhánh, commit, có bị chặn không.
```

## 2. Prompt tiếp tục (phiên sau)
```text
Tiếp tục T-232 ở D:\GAME_WORK\lane-c2, nhánh lane-c/T-232-bot-fixes-ch2-3-menu-ch4.
Kiểm git status, git fetch origin, rebase an toàn lên origin/main nếu main có thay đổi mới (không mất thay đổi cục bộ).
Đọc lại AGENTS.md và mục Handoff trong docs/tasks/T-232-bot-fixes-ch2-3-menu-ch4.md để biết lần trước dừng ở đâu.
Làm tiếp phần còn dở, bàn giao theo bước 4–7 của prompt mục 1.
```

## 3. Prompt yêu cầu sửa (khi integrator trả lại)
```text
Integrator trả T-232. Ở D:\GAME_WORK\lane-c2: git fetch origin, đọc mục Review trong origin/main:docs/tasks/T-232-bot-fixes-ch2-3-menu-ch4.md
(hoặc nội dung chủ dự án dán kèm). Rebase lane-c/T-232-bot-fixes-ch2-3-menu-ch4 lên origin/main, sửa đúng từng ý trong phạm vi được phép.
Chạy full test và check theo luật Lượt Godot, cập nhật Handoff, push nhánh, báo lại phần đã sửa và phần chưa kiểm.
```

## 4. Giao việc khác (integrator điền)
Dùng prompt mục 1, thay số việc, card, nhánh `lane-c/T-xxx-...` và card việc trước.

## 5. Việc hiện tại: T-236 chạy bot chương 2 và 3 (dán nguyên khối)
```text
Việc mới cho lane C: T-236 — đọc docs/tasks/T-236-run-bots-ch2-ch3.md. Chủ dự án đã cho phép chạy bot chương 2 và 3 (D-145).
Ở D:\GAME_WORK\lane-c2: git status (giữ thay đổi đang có), git fetch origin, git switch main, git pull --ff-only, git lfs pull,
rồi tạo nhánh lane-c/T-236-run-bots-ch2-ch3 từ origin/main. T-232 đã được integrator merge (xem mục Review trong card T-232).
Đọc card thật kỹ, nhất là "Được phép" và "Không được". Chạy từng ca một, mỗi ca một lượt Godot (khóa CreateNew, nhả khóa giữa hai ca),
bằng tiến trình pwsh riêng ghi log trong build/t236/. Ca đầu lỗi thì dừng, phân tích trước khi chạy tiếp.
Lỗi của bot thì sửa trong phạm vi C; lỗi của game chỉ ghi "Yêu cầu thay đổi". Không sửa docs/ ngoài card.
Có sửa code thì trước commit chạy full pwsh tools/test.ps1 rồi pwsh tools/check.ps1, git checkout -- game/default_bus_layout.tres.
Commit nhỏ "T-236: ...", git push -u origin lane-c/T-236-run-bots-ch2-ch3. Không push main, không mở PR.
Cập nhật Checklist và Handoff trong card. Cuối phiên báo ngắn bằng tiếng Việt: ca nào đạt, ca nào lỗi, vì sao, có bị chặn không.
```
