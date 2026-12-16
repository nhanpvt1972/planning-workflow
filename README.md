# planning-workflow

Bộ skill cho [Claude Code](https://claude.com/claude-code) áp dụng quy trình làm việc **Plan → Checklist tiến độ → Thực hiện → Hướng dẫn sử dụng**. Mọi kế hoạch, tiến độ và lỗi được ghi thành file HTML trong thư mục `Docs/` của project, để người dùng duyệt trước khi Claude thực hiện.

## Nội dung repo

| Đường dẫn | Nội dung |
| --- | --- |
| `skills/plan-checklist-workflow/` | Skill chính: quy trình 4 bước, script `checklist.py`, template checklist, ghi chú dùng archify với tiếng Việt |
| `skills/archify/` | Skill phụ thuộc: dựng file plan và hướng dẫn HTML (archify 3.2.0, bản gốc: [tt-a1i/archify](https://github.com/tt-a1i/archify), giấy phép Apache-2.0; giữ nguyên `LICENSE`, `NOTICE`) |
| `CLAUDE-md-snippet.md` | Đoạn quy tắc thêm vào `CLAUDE.md` để Claude tự áp dụng quy trình |
| `install.ps1` | Script cài cho Windows |
| `install.sh` | Script cài cho macOS / Linux / Git Bash |
| `.claude-plugin/` | Manifest để cài dạng plugin qua `/plugin` |

## Quy trình skill áp dụng

| Bước | Khi nào | Kết quả |
| --- | --- | --- |
| 0. Khảo sát | Trước khi lập plan | Đọc dữ liệu, code, file mẫu thật |
| 1. Plan | Ngay khi nhận yêu cầu | `Docs/plan-<slug>.html` (archify): mục tiêu, phạm vi, luồng hoạt động, dữ liệu, file sẽ sửa, rủi ro, checklist chia **Người dùng** / **Claude**. Chờ người dùng đồng ý |
| 2. Checklist | Khi plan được duyệt | `Docs/checklist-<slug>.html`: mọi task ☐, có thanh tiến độ |
| 3. Thực hiện | Trong lúc làm | Cập nhật từng task ngay khi xong; task lỗi giữ nguyên, thêm task **Phát sinh thêm** |
| 4. Hướng dẫn | Khi làm xong | `Docs/huong-dan-<slug>.html`: cài đặt, cách chạy, cấu hình, troubleshooting |

## Yêu cầu

| Thành phần | Dùng cho |
| --- | --- |
| Claude Code (CLI, VS Code, JetBrains hoặc desktop) | Chạy skill |
| Node.js ≥ 18 | archify dựng file HTML (không cần `npm install`) |
| Python 3 | `checklist.py` (chỉ dùng thư viện chuẩn) |
| Git | Clone repo |

## Cài đặt

### Cách 1 — Script (khuyến nghị)

Windows (PowerShell):

```powershell
git clone https://github.com/nhanpvt1972/planning-workflow.git
cd planning-workflow
powershell -ExecutionPolicy Bypass -File .\install.ps1 -AddClaudeMd
```

macOS / Linux:

```bash
git clone https://github.com/nhanpvt1972/planning-workflow.git
cd planning-workflow
./install.sh --add-claude-md
```

Script copy `skills/*` vào `~/.claude/skills/`. Skill trùng tên đã có được chuyển sang `~/.claude/skills-backup/<tên>-<thời gian>`; `CLAUDE.md` cũ được backup thành `CLAUDE.md.bak-<thời gian>`.

| Option | PowerShell | Bash | Tác dụng |
| --- | --- | --- | --- |
| Thêm quy tắc | `-AddClaudeMd` | `--add-claude-md` | Nối `CLAUDE-md-snippet.md` vào `CLAUDE.md` (bỏ qua nếu đã có) |
| Cài theo project | `-Project <dir>` | `--project <dir>` | Cài vào `<dir>/.claude/` thay vì thư mục home |

Mở phiên Claude Code mới sau khi cài.

### Cách 2 — Plugin

Trong Claude Code:

```
/plugin marketplace add nhanpvt1972/planning-workflow
/plugin install plan-checklist-workflow@planning-workflow
```

Cách này không sửa `CLAUDE.md`; nếu muốn Claude tự áp dụng quy trình, copy tay nội dung `CLAUDE-md-snippet.md` vào `~/.claude/CLAUDE.md`. Skill cài dạng plugin có tên kèm tiền tố plugin (`plan-checklist-workflow:archify`).

### Cách 3 — Copy tay

Copy `skills/plan-checklist-workflow` và `skills/archify` vào `~/.claude/skills/` (hoặc `<project>/.claude/skills/`), sao cho có `~/.claude/skills/<tên>/SKILL.md`.

## Kiểm tra sau khi cài

```bash
node ~/.claude/skills/archify/bin/archify.mjs doctor
```

Trong Claude Code, gõ ví dụ: `lên kế hoạch viết script đọc file data.xlsx và xuất báo cáo`. Kết quả đúng: Claude khảo sát file, tạo `Docs/plan-....html`, gửi link và chờ đồng ý.

## Dùng script checklist trực tiếp

```bash
python skills/plan-checklist-workflow/scripts/checklist.py init Docs/checklist-demo.html --title "Checklist: Demo" --tasks tasks.json
python skills/plan-checklist-workflow/scripts/checklist.py set  Docs/checklist-demo.html C1 done --note "21/21 test đạt"
python skills/plan-checklist-workflow/scripts/checklist.py add  Docs/checklist-demo.html C9 --desc "Sửa lỗi C3" --who Claude --from C3
python skills/plan-checklist-workflow/scripts/checklist.py status Docs/checklist-demo.html
```

`tasks.json`: `[{"id": "C1", "desc": "...", "who": "Claude"}, {"id": "U1", "desc": "...", "who": "Người dùng"}]`. Trạng thái: `todo`, `doing`, `done`, `error`.

## Troubleshooting

| Hiện tượng | Cách xử lý |
| --- | --- |
| Claude không dùng skill | Mở phiên mới; kiểm tra `~/.claude/skills/plan-checklist-workflow/SKILL.md` tồn tại; thêm `CLAUDE-md-snippet.md` vào `CLAUDE.md` |
| `install.ps1` bị chặn | Chạy kèm `-ExecutionPolicy Bypass` như trên |
| `node` / `python` not found | Cài Node.js ≥ 18, Python 3 và thêm vào `PATH` |
| File HTML hiện chữ Trung ở nút/nhãn | Nháp archify thiếu `@meta locale=en`; xem `skills/plan-checklist-workflow/references/archify-notes.md` |

## Gỡ cài đặt

Xoá `~/.claude/skills/plan-checklist-workflow` và `~/.claude/skills/archify`; xoá đoạn bắt đầu bằng `<!-- plan-checklist-workflow -->` trong `CLAUDE.md` nếu đã thêm. Với plugin: `/plugin uninstall plan-checklist-workflow@planning-workflow`.

## Giấy phép

- Skill `plan-checklist-workflow`, script cài đặt và tài liệu của repo: MIT (xem `LICENSE`).
- `skills/archify/`: Apache-2.0, theo bản gốc (xem `skills/archify/LICENSE`, `NOTICE`, `LICENSE-MIT`, `THIRD_PARTY_NOTICES.md`).

### Về archify

`skills/archify/` là bản sao **không sửa đổi** của archify 3.2.0 ([tt-a1i/archify](https://github.com/tt-a1i/archify)), phân phối lại theo Apache-2.0. Repo này không liên kết và không được tác giả archify bảo trợ. Giấy phép MIT của repo không áp dụng cho thư mục này.

Các icon thương hiệu đi kèm archify giữ giấy phép riêng của từng icon (một số chỉ cho phép dùng phi thương mại), xem `skills/archify/THIRD_PARTY_NOTICES.md`.
