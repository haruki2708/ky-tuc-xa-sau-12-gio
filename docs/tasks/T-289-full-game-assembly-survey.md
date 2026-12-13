# T-289 — Ghép bản hoàn chỉnh: khảo sát và kế hoạch
- Lane: **integrator** (đề xuất Fable 5.2; D-183, D-222) | Trạng thái: **giao 14/12/2026** | Nhánh: làm trên main (chỉ tài liệu).
- Quyết định nền: D-059 (giai đoạn "Ghép bản hoàn chỉnh"), D-029 (phát hành theo chương), D-176 và D-221 (lượt chơi thử cuối không có lỗi), D-222.

## Vì sao

Đồ hoạ map xong (R0–R9, T-288), lượt chơi thử cuối không có lỗi. D-059 đặt giai đoạn 4 trước khi phát hành:
1. chơi liền mạch, hết chương tự nạp chương sau;
2. đồng bộ đồ hoạ tầng 4, phòng 407 và khuôn viên giữa các chương;
3. ánh sáng chuyển dần từ 4 giờ tới 9 giờ;
4. rà liền mạch: đồ đạc, trạng thái xác, chat, số người sống, ai đi cùng ai;
5. một tiến trình lưu xuyên suốt;
6. bot cả 4 chương, đo FPS, chơi tay trọn game.

Game đã có một phần nền: mỗi chương một cảnh (`scripts/core/app.gd`, `CHAPTER_SCENES`), `progress.json` (`scripts/core/progress.gd`: chương đã mở, các "fact"), `checkpoint.json` (`scripts/core/checkpoint.gd`), chọn chương ở màn hình tiêu đề (T-155), menu F9 các chương.

## Việc

1. **Khảo sát hiện trạng**, theo sáu mục của D-059:
   - cuối mỗi chương đang làm gì: về tiêu đề, mở khoá chương sau, hay nạp thẳng chương sau;
   - chương sau đọc những fact nào của chương trước, fact nào được ghi mà không ai đọc, và ngược lại;
   - giờ trong game và ánh sáng từng chương, so với 4 giờ → 9 giờ;
   - chỗ lệch giữa các chương: đồ đạc phòng 407, xác, chat, người sống, cửa đã mở;
   - lưu và chơi tiếp: checkpoint của từng chương, chuyện gì xảy ra khi thoát giữa chương;
   - bot hiện có (T-236, T-238), công cụ đo FPS (R0).
2. **Viết kế hoạch** `docs/design/FULL_GAME_ASSEMBLY_PLAN.md`:
   - bảng hiện trạng và chỗ thiếu;
   - chia thành các card nhỏ (T-290…), mỗi card một lane và một model;
   - thứ tự làm, phần nào cần chủ dự án chơi tay.
3. **Câu hỏi cho chủ dự án** (thiết kế, D-xxx): những chỗ cần chủ dự án quyết, mỗi câu có phương án và đề xuất.

## Luật

- Chỉ khảo sát và viết tài liệu. Không sửa code game ở card này.
- Chạy Godot (nếu cần thử) theo luật Lượt Godot.

## Kiểm tra trước khi bàn giao

- Kế hoạch có đủ sáu mục của D-059, mỗi mục ghi hiện trạng (có dẫn file và dòng) và việc còn thiếu.
- Câu hỏi cho chủ dự án gửi bằng AskUserQuestion; câu trả lời ghi thành D-xxx.

## Handoff
