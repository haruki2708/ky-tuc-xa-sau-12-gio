# T-285 — Rà âm thanh sau đồ hoạ mới (R0–R9): chỉ khảo sát và đề xuất
- Lane: **E** (Gemini, Google AI Pro, `gemini-4-neon`; D-216) | Trạng thái: **giao 13/12/2026** | Nhánh: `lane-e/T-285-audio-audit-after-map-look`.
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
(lane E điền)
