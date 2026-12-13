# T-286 — Âm thanh sau đồ hoạ mới: sửa lỗi, bề mặt bước chân, vang, mưa, tiếng thêm
- Lane: **E** (Gemini, Google AI Pro, `gemini-4-neon`; D-216) | Trạng thái: **giao 13/12/2026, lượt 1** | Nhánh: `lane-e/T-286-audio-after-map-look-fixes`.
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
(lane E điền)
