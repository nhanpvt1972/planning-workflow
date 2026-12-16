# Dùng archify cho plan và hướng dẫn tiếng Việt

Ghi chú thực hành, rút ra từ các lần dùng thật. Đọc trước khi viết nháp. Cú pháp đầy đủ nằm trong skill archify (`references/explainer-authoring.md`); file này chỉ ghi phần hay sai.

## Mục lục
1. Lệnh build, patch
2. Khung nháp tối thiểu
3. Lỗi đã gặp và cách tránh
4. Kiểm tra sau khi build
5. Dọn dẹp

## 1. Lệnh

`<archify>` là đường dẫn tới `bin/archify.mjs` của skill archify. Vị trí tuỳ cách cài:
- Cài bằng script: `~/.claude/skills/archify/bin/archify.mjs` (Windows: `%USERPROFILE%\.claude\skills\archify\bin\archify.mjs`).
- Cài dạng plugin: thư mục `archify` nằm cạnh thư mục của skill này (`<skill-dir>/../archify/bin/archify.mjs`).

Cần Node ≥ 18. Kiểm tra nhanh: `node <archify> doctor`.

```bash
# Build toàn bộ (validate + deliver + check)
node <archify> finalize explainer .archify/<folder>/candidate.archify.md Docs/plan-<slug>.html --json > .archify/<folder>/out.json

# Thay 1 panel trong file HTML đã có (giữ nguyên phần còn lại; giữ cả @meta)
node <archify> patch explainer Docs/plan-<slug>.html <panel-id> panel.md out.html
```

`patch` chỉ dùng khi đổi nội dung 1–vài panel. Nếu đổi kết luận đầu trang, nguồn (`@source`), hoặc nhiều panel cùng nhắc tới một thay đổi, hãy viết lại nháp đầy đủ và `finalize`.

## 2. Khung nháp tối thiểu

```md
# <Tiêu đề> {#doc-id}

<Kết luận trực tiếp trong 1–2 câu.>

- <Lý do 1>
- <Lý do 2>

@answer scope="<phạm vi, ngày, phiên bản>"
@meta locale=en

## <Câu hỏi của panel>? {#panel-id}
...
```

## 3. Lỗi đã gặp và cách tránh

| Hiện tượng | Nguyên nhân | Cách tránh |
| --- | --- | --- |
| Giao diện trang (nút Copy/Export, nhãn Kết luận, Nguồn) hiện **chữ Trung** | archify không có locale tiếng Việt; thiếu `@meta` thì tự chọn `zh-CN` | Luôn thêm `@meta locale=en` ngay sau `@answer` |
| Sơ đồ workflow hiện nhãn "分支 1, 2…" | Workflow không khai báo lane → archify tự sinh tên lane theo locale | Khai báo `\| lane <id> \| <Nhãn tiếng Việt> \|` cho mọi `@workflow`, gán lane ở cột thứ 4 của mỗi node |
| `explainer/duplicate-id` ở các dòng bảng | Ô đầu của mỗi dòng bảng thành ID dòng; nhiều dòng trùng ô đầu (vd cùng tên script) | Cột đầu của bảng phải có giá trị duy nhất; đổi thứ tự cột nếu cần |
| `explainer/diagram-field` ở `@erd` | Tên field bắt đầu bằng `_` hoặc có ký tự đặc biệt | Tên field chỉ gồm chữ thường, số, `_`, bắt đầu bằng chữ (`meta`, không `_meta`) |
| Mất nháp khi build lỗi | Gộp lệnh xoá `.archify/` vào cùng chuỗi lệnh build | Build và kiểm tra xong mới xoá, chạy lệnh xoá riêng |
| Cảnh báo `writing-sentence-length` | Câu dài theo chuẩn tiếng Anh | Chỉ là cảnh báo; tách câu nếu không mất nghĩa |

Không cần đặt `id` cho callout, facts, list. ID dùng chung một namespace cho panel, block, diagram, step, nên đặt tên diagram theo nội dung (`sync-flow`), khác tên panel (`luong`).

## 4. Kiểm tra sau khi build

```bash
python - <<'EOF'
import json, re
d = json.load(open(".archify/<folder>/out.json", encoding="utf-8"))
print(d["status"], d["gates"])
for x in d["diagnostics"]:
    if x["severity"] != "warning":
        print(x["code"], x["message"], x.get("subject", {}).get("line"))
s = open("Docs/<file>.html", encoding="utf-8").read()
vis = re.sub(r"<script\b.*?</script>|<style\b.*?</style>", "", s, flags=re.S)
print("lang:", re.search(r'lang="([^"]*)"', s).group(1))
print("CJK hiển thị:", re.findall(r"[一-鿿]+", vis))
print("nhãn sơ đồ CJK:", set(re.findall(r'"label":"[^"]*[一-鿿][^"]*"', s)))
EOF
```

Yêu cầu: `status` = `pass`, `lang` = `en`, cả 2 danh sách CJK rỗng. Chữ Trung còn lại bên trong `<script>` là bảng ngôn ngữ dự phòng của archify, không hiển thị, chấp nhận được.

## 5. Dọn dẹp

Sau khi kiểm tra đạt:

```bash
rm -rf .archify Docs/*.json
```

Chỉ giữ file `.html` trong `Docs/`.
