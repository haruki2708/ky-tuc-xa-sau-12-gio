# Prompt bàn giao — Lane E (Âm thanh)

> **07/11/2026, D-141:** lane E (âm thanh) hoạt động trở lại. Agent là **tài khoản GPT từng làm lane B** (T-229), chạy **Codex CLI trên máy này**, workspace mới `D:\GAME_WORK\lane-e2`. Đọc [bàn giao](BAN_GIAO_LANE_B_E_2026-11-07.md).
>
> Lịch sử: E cũ (GPT Plus) làm âm thanh đến 10/10; D-078 cho E nghỉ, lane F nhận âm thanh (GPT Plus, rồi Claude Code web từ D-108); D-141 lane F dừng, âm thanh trở lại tên E. Tài liệu cũ ghi "lane F" sở hữu âm thanh thì hiểu là lane E. Tác giả, nguồn asset trong credits giữ nguyên. Prompt cũ của E xem lịch sử git của file này.

> **13/12/2026, D-216:** lane E là **Gemini, gói Google AI Pro, `gemini-4-neon`**, trên Antigravity CLI, workspace `D:\GAME_WORK\lane-e2` (không còn là Codex; D-212 bị thay). Mở bằng `D:\GAME_WORK\mo_agy_lane_e.cmd` (lần đầu `mo_agy_lane_e.cmd login`); đăng nhập lưu riêng ở `D:\AgyHome\lane-e`. Chủ dự án dán prompt. Bàn giao chung: [BAN_GIAO_LANE_C_E_2026-12-13.md](BAN_GIAO_LANE_C_E_2026-12-13.md). Các mục cũ dưới đây (Codex, T-234, T-244) là lịch sử, không dán.

## 00. Prompt nhận việc cho lane E mới (D-216, dán nguyên khối, phiên đầu): T-285
```text
Bạn là agent lane E (âm thanh) của game "Ký túc xá sau 12 giờ" (Godot 4.7.2, GDScript), chạy trên Antigravity CLI với gemini-4-neon (gói Google AI Pro). Từ 13/12/2026 (D-216) bạn nhận lane E (âm thanh).
Bạn KHÔNG phải integrator. Integrator là Claude Code ở D:\GAME_DEMO: review và merge vào main. Chủ dự án quyết mọi việc thiết kế.
Trả lời và viết tài liệu bằng tiếng Việt; code, comment, commit message bằng tiếng Anh.
Chỉ làm trong D:\GAME_WORK\lane-e2. Không mở, không sửa D:\GAME_DEMO hay workspace của lane khác.

1. Ở D:\GAME_WORK\lane-e2: git status. Có thay đổi chưa commit thì DỪNG, liệt kê và hỏi chủ dự án, không xoá gì. Nếu sạch: git fetch origin, git switch main, git pull --ff-only, git lfs pull, rồi git switch -c lane-e/T-285-audio-audit-after-map-look.
2. Đọc kỹ docs/handoff/BAN_GIAO_LANE_C_E_2026-12-13.md (dự án, tiến độ, ai làm gì, luật, việc của lane bạn), rồi AGENTS.md, CLAUDE.md, đoạn "Cập nhật lần cuối" đầu docs/STATUS.md (khoảng 3000 ký tự), docs/DECISIONS.md từ D-199 tới D-216.
3. Làm card docs/tasks/T-285-audio-audit-after-map-look.md: đúng phạm vi và luật trong card, kiểm tra như mục "Kiểm tra trước khi bàn giao", viết Handoff, commit, push nhánh.
Luật Lượt Godot: khoá D:\GAME_WORK\GODOT_DANG_CHAY.txt tạo bằng CreateNew; có khoá của người khác thì chờ; xoá khoá của mình khi xong, kể cả khi lỗi. Chạy Godot ở nền trước. Không chạy bot, không đo FPS.
Gặp quyết định thiết kế thì hỏi chủ dự án. Cuối cùng báo lại bằng tiếng Việt, ngắn: bạn hiểu lane mình làm gì, xong gì, nhánh, commit, dòng RESULT test, phần chờ chủ dự án, có bị chặn không.
```

## 0. Cài đặt cho chủ dự án (làm một lần)
1. Trong cửa sổ Codex đang dùng cho lane B, kết thúc phiên (agent đã bàn giao T-229 xong). **Không dùng tiếp thư mục `D:\GAME_WORK\lane-b2`**: thư mục này từ nay của Claude lane B.
2. Mở terminal mới, `cd D:\GAME_WORK`, chạy `codex` bằng **đúng tài khoản GPT đã làm lane B**. Workspace `lane-e2` chưa có; agent tự clone ở bước 1 của prompt.
3. Sau khi clone xong, các phiên sau mở Codex thẳng trong `D:\GAME_WORK\lane-e2`.
4. Quyền cần cho: `git`, `git lfs`, `pwsh`, Godot (`D:\Tools\Godot\`), ffmpeg (`D:\Tools\FFmpeg\`), espeak-ng (`D:\Tools\espeak-ng\`), Python.

## 1. Prompt nhận bàn giao (dán nguyên khối, phiên đầu)
```text
Bạn là agent Lane E (Âm thanh) của game "Ký túc xá sau 12 giờ" (Godot 4.7.2, GDScript).
Bạn chính là tài khoản đã làm lane B (T-229, khảo sát hành lang tầng 4, integrator chấm đạt). Từ hôm nay (D-141) bạn chuyển sang lane âm thanh.
Lane B từ nay do một tài khoản Claude làm trong D:\GAME_WORK\lane-b2: KHÔNG làm việc trong lane-b2 nữa.
Integrator là Claude Code ở máy (Opus 5.5) làm ở D:\GAME_DEMO: review và merge vào main. Chủ dự án quyết mọi việc thiết kế, kể cả âm thanh nghe ra sao.
Trả lời và viết tài liệu bằng tiếng Việt; code, comment, commit message bằng tiếng Anh.

Workspace mới: D:\GAME_WORK\lane-e2. Chỉ làm trong thư mục này. Không sửa D:\GAME_DEMO hay workspace lane khác.

Phiên này CHỈ nhận bàn giao, chưa có việc. Không sửa file, không commit.
1. git clone https://github.com/haruki2708/ky-tuc-xa-sau-12-gio.git D:\GAME_WORK\lane-e2
   rồi trong thư mục đó: git lfs install --local, git lfs pull, git switch main.
   (Nếu thư mục đã có: kiểm git status, không ghi đè thay đổi đang có, git fetch origin, git pull --ff-only.)
2. Đọc lần lượt: AGENTS.md (mục 3 lane E sở hữu audio_source/, game/audio/, game/scripts/audio/, game/default_bus_layout.tres, game/tests/audio/),
   docs/handoff/BAN_GIAO_LANE_B_E_2026-11-07.md, docs/handoff/lane-e.md, docs/STATUS.md (phần đầu và bảng task),
   audio_source/README.md, game/audio/CREDITS.md, docs/SETTINGS.md (phần [audio]),
   các card âm thanh gần nhất: docs/tasks/T-218-room407-object-audio.md, docs/tasks/T-212-graphics-audio-anchors.md, docs/tasks/T-200-ch4-voices-call-audio.md.
3. Lần đầu mở repo mới, Godot phải import toàn bộ asset (lâu). Làm theo luật "Lượt Godot" (AGENTS.md mục 4, file khóa D:\GAME_WORK\GODOT_DANG_CHAY.txt):
   khi tới lượt, chạy pwsh tools/test.ps1 -Filter audio. Ghi dòng RESULT. Xóa file khóa khi xong, kể cả khi lỗi.
4. Báo lại cho chủ dự án bằng tiếng Việt, ngắn gọn:
   - bạn hiểu lane E làm gì, được sửa thư mục nào, luật nào quan trọng nhất;
   - âm thanh dự án đang có gì (bus, pipeline, giọng các chương, cảnh nghe thử) và còn gì chờ chủ dự án nghe;
   - kết quả bước 1 và 3;
   - câu hỏi nếu có.
Sau đó chờ integrator giao card.
```

## 1b. Việc hiện tại: T-234 rà âm thanh sau đợt đồ họa (dán sau khi phiên nhận bàn giao xong)
```text
Việc mới cho lane E: T-234 — đọc docs/tasks/T-234-audio-audit-after-graphics.md.
Ở D:\GAME_WORK\lane-e2: git status (giữ thay đổi đang có), git fetch origin, git switch main, git pull --ff-only, git lfs pull,
rồi tạo nhánh lane-e/T-234-audio-audit-after-graphics từ origin/main.
Đọc card thật kỹ, nhất là mục "Chủ dự án chọn" (nếu có), "Được phép sửa" và "Không được".
Lượt này chỉ đo và báo cáo: không đổi file âm thanh, mức âm, bus hay vị trí nguồn âm. Ghi rõ phần nào "chưa nghe bằng tai, chờ chủ dự án nghe".
Làm và bàn giao theo prompt mục 2 của docs/handoff/lane-e.md (luật Lượt Godot, full test và check trước commit, log trong build/, Handoff trung thực, push nhánh, không push main).
```

## 1c. Việc hiện tại: T-244 tiếng cửa nhà tắm và cửa ban công (12/11/2026, D-161)
```text
Việc mới cho lane E: T-244 — đọc docs/tasks/T-244-hinged-door-sounds.md.
Ở D:\GAME_WORK\lane-e2: git status (giữ thay đổi đang có), git fetch origin, git switch main, git pull --ff-only, git lfs pull,
rồi tạo nhánh lane-e/T-244-hinged-door-sounds từ origin/main.
Kiểm origin/main có tín hiệu cho âm thanh: git grep -n "signal swung" origin/main -- game/scripts/interaction/hinged_door.gd (phải ra 1 dòng).
Đọc card thật kỹ, nhất là mục 1 (tín hiệu swung/settled, ai làm cửa quay), "Được phép sửa" và "Không được".
Chủ dự án thích âm NHỎ. Cửa nhà tắm là gỗ, cửa ban công là khung nhôm kính: tiếng khác nhau.
Không sửa hinged_door.gd hay chapter1_main.gd: cần integrator gọi hàm gắn tiếng thì ghi "Yêu cầu thay đổi" trong Handoff.
Làm và bàn giao theo prompt mục 2 của docs/handoff/lane-e.md (luật Lượt Godot, full test và check trước commit, log trong build/, Handoff trung thực, push nhánh, không push main).
```

## 2. Prompt giao việc (integrator điền T-xxx)
```text
Việc mới cho lane E: <T-xxx> — đọc docs/tasks/<file card>.md.
Ở D:\GAME_WORK\lane-e2: git status (giữ thay đổi đang có), git fetch origin, tạo nhánh lane-e/<T-xxx-...> từ origin/main.
Đọc lại AGENTS.md mục 3–5 và card. Chỉ sửa file trong mục "Được phép sửa"; ngoài phạm vi thì ghi "Yêu cầu thay đổi".
Luật âm thanh: chủ dự án thích âm NHỎ, nhẹ. Bạn không nghe được: đo bằng số (LUFS, true peak) và làm cảnh nghe thử có phím bấm; ghi rõ "chưa nghe bằng tai, chờ chủ dự án nghe".
Không thu lại lời đã duyệt, không tạo lại âm đã duyệt nếu card không yêu cầu. Nguồn âm mới chỉ CC0/CC-BY hoặc tự tổng hợp, ghi vào game/audio/CREDITS.md.
Không chạy bot, không đo FPS. Godot theo luật Lượt Godot. Khi làm: pwsh tools/test.ps1 -Filter <tên test>. Trước commit: full pwsh tools/test.ps1 rồi pwsh tools/check.ps1.
default_bus_layout.tres là file của lane E: chỉ commit khi bạn cố ý sửa; Godot tự ghi đè sau test thì git checkout -- game/default_bus_layout.tres.
Log để trong build/, không commit log. Commit nhỏ "<T-xxx>: ...", git push -u origin <nhánh>. Không push main, không mở PR.
Cập nhật Checklist và Handoff trong card (đã làm, còn dở, cách kiểm tra và cách nghe thử, dòng RESULT test và check, commit hash, yêu cầu thay đổi, phần chưa kiểm). Không sửa STATUS hay DECISIONS.
Cuối phiên báo ngắn bằng tiếng Việt: xong gì, nhánh, commit, có bị chặn không.
```

## 3. Prompt tiếp tục (phiên sau)
```text
Tiếp tục <T-xxx> ở D:\GAME_WORK\lane-e2, nhánh lane-e/<T-xxx-...>.
Kiểm git status, git fetch origin, rebase an toàn lên origin/main nếu main có thay đổi mới (không mất thay đổi cục bộ).
Đọc lại AGENTS.md và mục Handoff trong card để biết lần trước dừng ở đâu. Làm tiếp, bàn giao như prompt mục 2.
```

## 4. Prompt yêu cầu sửa (khi integrator trả lại)
```text
Integrator trả <T-xxx>. Ở D:\GAME_WORK\lane-e2: git fetch origin, đọc mục Review trong origin/main:docs/tasks/<file card>.md
(hoặc nội dung chủ dự án dán kèm). Rebase nhánh lên origin/main, sửa đúng từng ý trong phạm vi được phép.
Chạy full test và check theo luật Lượt Godot, cập nhật Handoff, push nhánh, báo lại phần đã sửa và phần chưa kiểm.
```
