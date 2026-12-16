---
name: plan-checklist-workflow
description: Quy trình làm việc Plan → Checklist tiến độ → Thực hiện → Hướng dẫn sử dụng, có tài liệu HTML trong thư mục Docs/ của project. Dùng skill này mỗi khi người dùng yêu cầu lập kế hoạch, lên plan, thiết kế, viết script/tính năng/công cụ mới, xử lý dữ liệu nhiều bước, hoặc nói "lên kế hoạch", "làm plan", "thực hiện tiếp checklist", "cập nhật checklist", "viết hướng dẫn sử dụng", kể cả khi họ không nhắc tới chữ "plan". Cũng dùng khi đang giữa chừng một plan và người dùng thêm yêu cầu mới, báo lỗi, hoặc muốn đánh dấu tiến độ.
---

# Quy trình Plan → Checklist tiến độ

Quy trình này cho người dùng quyền kiểm soát trước khi Claude chạm vào code hoặc dữ liệu thật. Mọi quyết định, tiến độ và lỗi được ghi lại trong file HTML để người dùng (và người khác) xem lại được. Tài liệu nằm trong `Docs/` của project đang làm việc:

| File | Khi nào tạo | Công cụ |
| --- | --- | --- |
| `Docs/plan-<ten-tinh-nang>.html` | Bước 1, trước khi làm bất cứ gì | skill `archify` (explainer) |
| `Docs/checklist-<ten-tinh-nang>.html` | Bước 2, khi người dùng đồng ý plan | `scripts/checklist.py` |
| `Docs/huong-dan-<ten-tinh-nang>.html` | Bước 4, khi làm xong | skill `archify` (explainer) |

`<ten-tinh-nang>` là slug tiếng Việt không dấu, nối bằng gạch ngang, ví dụ `dong-bo-danh-sach-may-chu`.

Skill này cần skill **archify** để dựng file plan và hướng dẫn. Trước khi viết, đọc `references/archify-notes.md`: file này ghi các lỗi đã gặp khi dùng archify với tiếng Việt và cách tránh. Nếu máy không có archify, viết HTML tĩnh với cùng các mục, và nói rõ với người dùng là đang không dùng archify.

## Bước 0 — Khảo sát trước khi lập plan

Đọc dữ liệu, code và file mẫu thật trước khi viết plan: cấu trúc sheet, header, kiểu dữ liệu, định dạng, ô công thức, tên file có dấu. Plan dựa trên dữ liệu thật thì ít câu hỏi thừa và ít rủi ro sai hơn. Ghi lại những gì quan sát được vào plan (mục "Dữ liệu hiện có").

## Bước 1 — Tạo plan

Tự tạo thư mục `Docs/` và file plan ngay, không hỏi xin phép (kể cả khi đang ở plan mode). Người dùng sẽ review file này rồi mới quyết định có làm hay không.

Nội dung plan phải đủ để người dùng quyết định mà không cần hỏi lại:

1. Mục tiêu, phạm vi (bảng Trong phạm vi / Ngoài phạm vi).
2. Cách hoạt động và luồng hoạt động: sơ đồ workflow, sequence hoặc data-flow.
3. Dữ liệu: có những data gì, lấy từ đâu, lưu gì, lưu ở đâu, định dạng và cấu trúc (ERD/schema nếu có).
4. Các file và thành phần sẽ tạo hoặc sửa.
5. Rủi ro, giả định, câu hỏi còn mở. Mỗi câu hỏi kèm **phương án mặc định đề xuất**, để người dùng chỉ cần trả lời "đồng ý" hoặc sửa từng câu.
6. Checklist các việc sẽ làm, chia rõ **Người dùng làm gì** (ID `U1`, `U2`…) và **Claude làm gì** (ID `C1`, `C2`…). Mỗi việc có hướng dẫn chi tiết từng bước.

Quy tắc file nháp archify:
- Đặt nháp tại `.archify/<loai>-<slug>-<YYYYMMDD-HHMM>/candidate.archify.md` trong project.
- Build bằng `finalize explainer`, kiểm tra kết quả (xem `references/archify-notes.md`).
- **Chỉ sau khi kiểm tra đạt** mới xoá thư mục `.archify/` và các file receipt `*.json` trong `Docs/`, chỉ giữ file HTML. Không gộp lệnh xoá chung với lệnh build: nếu build lỗi thì sẽ mất nháp.

Gửi đường dẫn file plan cho người dùng, tóm tắt cách làm và các câu hỏi mở, rồi **chờ người dùng đồng ý** trước khi thực hiện. Nếu người dùng trả lời các câu hỏi mở mà không phản đối plan, cập nhật plan theo câu trả lời (mục "Quyết định đã chốt"), nói rõ bạn coi đó là đồng ý, rồi bắt đầu. Riêng phần ghi vào dữ liệu thật vẫn phải chờ một bước duyệt riêng (xem Bước 3).

## Bước 2 — Tạo checklist khi người dùng đồng ý plan

Tạo checklist từ danh sách task trong plan bằng script:

```bash
python <skill-dir>/scripts/checklist.py init Docs/checklist-<slug>.html \
    --title "Checklist: <tên tính năng>" --plan plan-<slug>.html --tasks tasks.json
```

`tasks.json` là mảng `[{"id": "C1", "desc": "...", "who": "Claude"}, {"id": "U1", "desc": "...", "who": "Người dùng"}]`, theo đúng thứ tự thực hiện. Mọi task ban đầu là ☐ Chưa làm. Mỗi task có: ID, mô tả, người thực hiện, trạng thái, thời gian cập nhật, ghi chú. Đầu trang có thanh tiến độ (số task xong / tổng, %), tự tính khi mở trang.

## Bước 3 — Trong khi thực hiện

Cập nhật checklist **ngay khi** bắt đầu và xong từng task, không đợi làm xong hết:

```bash
python <skill-dir>/scripts/checklist.py set Docs/checklist-<slug>.html C3 doing
python <skill-dir>/scripts/checklist.py set Docs/checklist-<slug>.html C3 done --note "Kết quả: 21/21 test đạt"
```

Trạng thái: `todo` (☐ Chưa làm), `doing` (◐ Đang làm), `done` (☑ Hoàn thành), `error` (✖ Lỗi). Ghi chú nên có kết quả kiểm chứng (số test, số dòng, đường dẫn file backup), không chỉ ghi "xong".

**Khi task gặp lỗi**, kể cả lỗi phát hiện về sau ở task đã xong:
- Không xoá, không sửa đè task cũ. Đặt `error` và ghi lỗi gì, nguyên nhân, ảnh hưởng.
- Thêm task mới gắn nhãn **Phát sinh thêm**, ghi rõ phát sinh từ task nào:

```bash
python <skill-dir>/scripts/checklist.py add Docs/checklist-<slug>.html C16 \
    --desc "Sửa lỗi STT của C6" --who Claude --from C6 --before C9
```

**Khi người dùng thêm yêu cầu giữa chừng**: thêm task "Phát sinh thêm" (`--from "yêu cầu bổ sung ngày dd/mm/yyyy"`), cập nhật plan (mục "Quyết định đã chốt"), rồi làm.

**Nhắc người dùng** khi đến task thuộc phần "Người dùng làm". Chuyển task đó sang `doing` kèm ghi chú đang chờ gì.

**An toàn với dữ liệu thật** (đây là chỗ dễ gây thiệt hại nhất):
- Test trên bản sao hoặc trên dữ liệu mẫu cố định (`tests/fixtures/`), không trên file thật. Dữ liệu thật có thể bị người dùng thay bất cứ lúc nào.
- Trước khi ghi đè file thật: có chế độ chạy thử (dry-run) cho người dùng duyệt, tự backup có timestamp, kiểm tra file không đang mở (ví dụ file khoá `~$` của Excel).
- Trước mỗi lần ghi, kiểm tra file có bị thay đổi kể từ lần cuối mình đọc không (mtime, nội dung). Nếu có, đọc lại hiện trạng và báo người dùng trước khi làm tiếp.
- Sau khi ghi, kiểm chứng bằng số liệu (đếm dòng, so với backup, chạy lại dry-run phải ra 0 thay đổi) rồi mới báo xong.

## Bước 4 — Khi làm xong

Viết hướng dẫn sử dụng `Docs/huong-dan-<slug>.html` bằng archify, theo cùng quy tắc nháp (build, kiểm tra, rồi mới xoá `.archify/` và receipt). Nội dung gồm:
- Yêu cầu cài đặt.
- Cách chạy: lệnh, thao tác cụ thể, ví dụ.
- Giải thích option và cấu hình.
- Cách đọc kết quả.
- Tình huống thường gặp và cách xử lý (troubleshooting).
- Lưu ý và giới hạn.

Thêm task viết hướng dẫn vào checklist, đánh dấu như các task khác, rồi gửi link file hướng dẫn cho người dùng. Khi tính năng thay đổi sau này, cập nhật lại hướng dẫn: patch từng panel, hoặc build lại toàn bộ nếu thay đổi kết luận.

## Văn phong file HTML (plan, checklist, hướng dẫn)

- Giọng báo cáo kỹ thuật: ngắn gọn, khách quan, chính xác, có cấu trúc (mục, bảng, sơ đồ). Không văn nói, không cảm thán.
- Giữ thuật ngữ tiếng Anh khi dễ hiểu hơn bản Việt hoá (API, cache, schema, deploy, endpoint, build, commit, request/response, config, log, dry-run, backup). Không Việt hoá gượng ép.
- Lần đầu xuất hiện thuật ngữ ít phổ biến thì giải thích ngắn trong ngoặc.

## Trả lời người dùng trong chat

- Dẫn link file bằng đường dẫn tuyệt đối, bọc trong `<...>` nếu có dấu cách.
- Nói rõ cái gì đã làm, cái gì chưa (đặc biệt: đã ghi vào dữ liệu thật hay chưa).
- Báo lỗi trung thực, kể cả lỗi do chính mình gây ra trước đó, kèm cách đã sửa.
- Kết thúc bằng việc cần người dùng làm hoặc câu hỏi cần duyệt, đặt ở đoạn riêng.
