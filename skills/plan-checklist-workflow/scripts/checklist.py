"""Tạo và cập nhật file checklist tiến độ (HTML).

Lệnh:
  init   <file.html> --title "..." [--plan plan-x.html] --tasks tasks.json
         tasks.json: [{"id": "C1", "desc": "...", "who": "Claude" | "Người dùng"}, ...]
  set    <file.html> <ID> <todo|doing|done|error> [--note "..."]
  add    <file.html> <ID> --desc "..." --who "Claude|Người dùng" [--from <ID hoặc lý do>]
         [--before <ID> | --after <ID>] [--note "..."]      # task "Phát sinh thêm"
  status <file.html>                                         # in danh sách trạng thái

Mô tả và ghi chú có thể chứa HTML đơn giản (<code>, <b>); ký tự <, >, & khác được giữ nguyên
nếu bạn tự escape. Thời gian cập nhật lấy theo giờ máy.
"""
from __future__ import annotations

import argparse
import datetime as dt
import html
import json
import re
import sys
from pathlib import Path

TEMPLATE = Path(__file__).resolve().parent.parent / "assets" / "checklist-template.html"
LABEL = {"todo": "☐ Chưa làm", "doing": "◐ Đang làm", "done": "☑ Hoàn thành", "error": "✖ Lỗi"}
ROW_RE = r'<tr data-status="\w+"><td class="id">{id}</td>.*?</tr>\n?'
TAG = ' <span class="tag">Phát sinh thêm</span>'


def now() -> str:
    return dt.datetime.now().strftime("%d/%m/%Y %H:%M")


def is_user(who: str) -> bool:
    return who.strip().lower() in ("người dùng", "nguoi dung", "user", "u")


def row(tid, desc, who, status="todo", updated="", note="") -> str:
    who_txt = "Người dùng" if is_user(who) else who
    who_cls = ' class="who-user"' if is_user(who) else ""
    return (f'<tr data-status="{status}"><td class="id">{tid}</td><td>{desc}</td>'
            f'<td{who_cls}>{who_txt}</td><td class="st">{LABEL[status]}</td>'
            f'<td>{updated}</td><td>{note}</td></tr>\n')


def read(path: Path) -> str:
    return path.read_text(encoding="utf-8")


def write(path: Path, s: str) -> None:
    path.write_text(s, encoding="utf-8")


def find_row(s: str, tid: str):
    return re.search(ROW_RE.format(id=re.escape(tid)), s, re.S)


def cmd_init(a) -> None:
    path = Path(a.file)
    if path.exists() and not a.force:
        sys.exit(f"{path} đã tồn tại; dùng --force để ghi đè")
    tasks = json.loads(Path(a.tasks).read_text(encoding="utf-8"))
    ids = [t["id"] for t in tasks]
    if len(ids) != len(set(ids)):
        sys.exit("ID task bị trùng")
    rows = "".join(row(t["id"], t["desc"], t.get("who", "Claude"), note=t.get("note", "")) for t in tasks)
    plan = f'Plan: <a href="{html.escape(a.plan)}">{html.escape(a.plan)}</a> · ' if a.plan else ""
    s = (read(TEMPLATE).replace("{{TITLE}}", html.escape(a.title)).replace("{{PLAN_LINK}}", plan)
         .replace("{{CREATED}}", dt.date.today().strftime("%d/%m/%Y")).replace("{{ROWS}}", rows))
    path.parent.mkdir(parents=True, exist_ok=True)
    write(path, s)
    print(f"Đã tạo {path} với {len(tasks)} task")


def cmd_set(a) -> None:
    path = Path(a.file)
    s = read(path)
    m = find_row(s, a.id)
    if not m:
        sys.exit(f"Không thấy task {a.id}")
    cells = re.findall(r"<td[^>]*>.*?</td>", m.group(0), re.S)
    # cells: id, desc, who, status, updated, note
    cells[3] = f'<td class="st">{LABEL[a.status]}</td>'
    cells[4] = f"<td>{now()}</td>"
    if a.note is not None:
        cells[5] = f"<td>{a.note}</td>"
    new = f'<tr data-status="{a.status}">' + "".join(cells) + "</tr>\n"
    write(path, s[:m.start()] + new + s[m.end():])
    print(a.id, a.status, now())


def cmd_add(a) -> None:
    path = Path(a.file)
    s = read(path)
    if find_row(s, a.id):
        sys.exit(f"Task {a.id} đã tồn tại")
    note = a.note or ""
    if a.origin:
        origin = f"Phát sinh từ {a.origin}"
        note = f"{origin}. {note}".strip(". ") if note else origin
    new = row(a.id, a.desc + TAG, a.who, note=note)
    anchor = a.before or a.after
    if anchor:
        m = find_row(s, anchor)
        if not m:
            sys.exit(f"Không thấy task {anchor}")
        pos = m.start() if a.before else m.end()
    else:
        pos = s.index("</tbody>")
    write(path, s[:pos] + new + s[pos:])
    print(f"Đã thêm {a.id} (Phát sinh thêm)")


def cmd_status(a) -> None:
    s = read(Path(a.file))
    rows = re.findall(r'<tr data-status="(\w+)"><td class="id">([^<]+)</td><td>(.*?)</td>', s, re.S)
    for st, tid, desc in rows:
        text = re.sub(r"<[^>]+>", "", desc)
        print(f"{LABEL[st]:<14} {tid:<6} {text[:90]}")
    done = sum(1 for st, _, _ in rows if st == "done")
    print(f"--- Hoàn thành {done}/{len(rows)}")


def main(argv=None) -> None:
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8")
        except Exception:
            pass
    ap = argparse.ArgumentParser(description="Checklist tiến độ HTML")
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("init")
    p.add_argument("file")
    p.add_argument("--title", required=True)
    p.add_argument("--plan")
    p.add_argument("--tasks", required=True)
    p.add_argument("--force", action="store_true")
    p.set_defaults(fn=cmd_init)
    p = sub.add_parser("set")
    p.add_argument("file")
    p.add_argument("id")
    p.add_argument("status", choices=list(LABEL))
    p.add_argument("--note")
    p.set_defaults(fn=cmd_set)
    p = sub.add_parser("add")
    p.add_argument("file")
    p.add_argument("id")
    p.add_argument("--desc", required=True)
    p.add_argument("--who", default="Claude")
    p.add_argument("--from", dest="origin")
    g = p.add_mutually_exclusive_group()
    g.add_argument("--before")
    g.add_argument("--after")
    p.add_argument("--note")
    p.set_defaults(fn=cmd_add)
    p = sub.add_parser("status")
    p.add_argument("file")
    p.set_defaults(fn=cmd_status)
    a = ap.parse_args(argv)
    a.fn(a)


if __name__ == "__main__":
    main()
