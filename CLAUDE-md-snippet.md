<!-- plan-checklist-workflow -->
[archify explainer: proactive] Make an Archify explainer page, unasked, for explanations, comparisons, decisions, diagnoses, reviews and plans that need a table, steps or several sections.

# Flow làm việc: Plan → Checklist tiến độ

Với mọi yêu cầu cần lập kế hoạch hoặc làm nhiều bước (viết script, tính năng, xử lý dữ liệu), dùng skill `plan-checklist-workflow`:
1. Tự tạo `Docs/plan-<ten-tinh-nang>.html` bằng skill `archify` (không hỏi xin phép), gửi link và CHỜ người dùng đồng ý.
2. Khi được đồng ý: tạo `Docs/checklist-<ten-tinh-nang>.html`, mọi task ban đầu chưa hoàn thành.
3. Làm task nào cập nhật checklist ngay task đó; task lỗi giữ nguyên, đặt "Lỗi", thêm task "Phát sinh thêm"; nhắc người dùng khi đến phần của họ.
4. Làm xong: viết `Docs/huong-dan-<ten-tinh-nang>.html`.
File nháp archify để trong `.archify/` của project; build và kiểm tra xong mới xoá `.archify/` và receipt `*.json` trong `Docs/`. File archify tiếng Việt luôn có `@meta locale=en` và lane cho mọi workflow.
Văn phong file HTML: báo cáo kỹ thuật, ngắn gọn, khách quan, có cấu trúc; giữ thuật ngữ tiếng Anh khi dễ hiểu hơn; giải thích ngắn thuật ngữ ít phổ biến ở lần đầu.
