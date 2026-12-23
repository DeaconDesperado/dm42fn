#!/usr/bin/env python3
"""Generate DM42-compatible .htm help files from .hp42s sources and suite READMEs.

Usage:
  gen-help.sh build/build.hp42s solar/solar.hp42s tenon/tenon.hp42s > help/dm42fnhelp.htm
  gen-help.sh --merge scripts/dm42help.orig.htm build/build.hp42s ... > help/dm42help.htm

Uses only HTML tags verified in SwissMicros's stock dm42help.htm:
  <h1>-<h3>, <br>, <ul>, <li>, <table>, <tbody>, <tr>, <td>, <b>, <a>
"""

import html
import os
import re
import sys


def clean_md(text: str) -> str:
    """Convert inline markdown/LaTeX from README tables into clean plain text."""
    text = text.replace("\\_", "_")
    text = re.sub(r"`([^`]*)`", r"\1", text)
    text = re.sub(r"\*\*([^*]*)\*\*", r"\1", text)
    # Simplify simple LaTeX math spans ($...$) to readable ASCII
    def _clean_math(m):
        s = m.group(1)
        s = s.replace("\\cdot", "*")
        s = s.replace("\\ge", ">=").replace("\\le", "<=")
        s = s.replace("\\times", "x")
        s = re.sub(r"\\text\{([^}]*)\}", r"\1", s)
        return s

    text = re.sub(r"\$([^$]+)\$", _clean_math, text)
    return text.strip()


def parse_hp42s_docs(src_path: str):
    """Extract (func_name, title, lines) tuples from @ ---- comment blocks."""
    funcs = []
    in_func = False
    title = None
    lines = []

    with open(src_path, "r", encoding="utf-8") as f:
        for raw in f:
            line = raw.rstrip("\r\n")
            if line.startswith("@ ="):
                continue
            if line.startswith("@ -"):
                if in_func:
                    if title is not None:
                        funcs.append((title.split(" - ", 1)[0].strip(), title, lines))
                    in_func = False
                    title = None
                    lines = []
                else:
                    in_func = True
                    title = None
                    lines = []
            elif in_func and line.startswith("@"):
                body = line[2:] if line.startswith("@ ") else line[1:]
                if title is None:
                    if body.strip():
                        title = body.strip()
                else:
                    lines.append(body)
            elif line.startswith("LBL "):
                if in_func and title is not None:
                    funcs.append((title.split(" - ", 1)[0].strip(), title, lines))
                in_func = False
                title = None
                lines = []

    if in_func and title is not None:
        funcs.append((title.split(" - ", 1)[0].strip(), title, lines))
    return funcs


def parse_readme_variables(readme_path: str):
    """Extract (subsection_title, rows) from the ## Variables section of a suite README."""
    if not os.path.exists(readme_path):
        return []

    sections = []
    in_vars = False
    sub_title = None
    rows = []

    with open(readme_path, "r", encoding="utf-8") as f:
        for raw in f:
            line = raw.rstrip("\r\n")
            if line.startswith("## "):
                if in_vars:
                    break
                if line.strip() == "## Variables":
                    in_vars = True
                continue
            if not in_vars:
                continue
            if line.startswith("### "):
                if sub_title and rows:
                    sections.append((sub_title, rows))
                sub_title = line[4:].strip()
                rows = []
            elif line.startswith("|"):
                cells = [c.strip() for c in line.strip().strip("|").split("|")]
                # Skip header separator (---) and header row
                if not cells or all(re.fullmatch(r"[-: ]+", c) for c in cells):
                    continue
                if cells[0].lower() in ("variable", "flag", "symbol"):
                    continue
                rows.append([clean_md(c) for c in cells])

    if sub_title and rows:
        sections.append((sub_title, rows))
    return sections


def esc(text: str) -> str:
    """Escape only &, <, > (the exact entity subset used in stock dm42help.htm)."""
    return html.escape(text, quote=False)


def format_doc_line(line: str) -> str:
    """Escape a comment line and bold leading metadata labels."""
    escaped = esc(line)
    m = re.match(r"^([A-Za-z][A-Za-z0-9 /]*:)(\s+.*)$", escaped)
    if m:
        return f"<b>{m.group(1)}</b>{m.group(2)}"
    return escaped


def render_suite(src_path: str) -> str:
    suite = os.path.basename(os.path.dirname(src_path))
    readme_path = os.path.join(os.path.dirname(src_path), "README.md")
    funcs = parse_hp42s_docs(src_path)
    var_sections = parse_readme_variables(readme_path)

    out = []
    out.append(f'<h2 id="dm42fn_{suite}">{esc(suite)}</h2>')

    # Quick jump list for this suite (space-separated links like stock A-Z index)
    links = []
    if var_sections:
        links.append(f'<a href="#dm42fn_{suite}_vars">Variables</a>')
    for fname, _, _ in funcs:
        anchor = f"dm42fn_{suite}_{re.sub(r'[^A-Za-z0-9_]', '', fname)}"
        links.append(f'<a href="#{anchor}">{esc(fname)}</a>')
    out.append("<ul>")
    out.append(f'<li>{" &nbsp; ".join(links)}</li>')
    out.append("</ul><br>")

    # Functions
    for fname, title, lines in funcs:
        anchor = f"dm42fn_{suite}_{re.sub(r'[^A-Za-z0-9_]', '', fname)}"
        out.append(f'<h3 id="{anchor}">{esc(title)}</h3>')
        for line in lines:
            if line.strip() == "":
                out.append("<br>")
            else:
                out.append(f"{format_doc_line(line)}<br>")
        out.append("<br>")

    # Variable definitions from README.md (bulleted list for crisp DM42 rendering)
    if var_sections:
        out.append(f'<h3 id="dm42fn_{suite}_vars">{esc(suite)} - Variables</h3>')
        for sub_title, rows in var_sections:
            out.append(f"<b>{esc(sub_title)}</b>")
            out.append("<ul>")
            for cells in rows:
                name = esc(cells[0])
                desc = esc(cells[1]) if len(cells) > 1 else ""
                extra = esc(cells[2]) if len(cells) > 2 and cells[2] else ""
                detail = f"{desc} ({extra})" if extra else desc
                out.append(f"<li><b>{name}</b> - {detail}</li>")
            out.append("</ul><br>")

    out.append(f'<a href="#dm42fn_{suite}">{esc(suite)}</a> &nbsp; <a href="#Home">Contents</a><br><br>')
    return "\n".join(out)


def render_all_suites(sources) -> str:
    parts = ['<h2 id="dm42fn">dm42fn Function Library</h2>']
    for src in sources:
        parts.append(render_suite(src))
    return "\n".join(parts)


def main():
    args = sys.argv[1:]
    merge_base = None
    if len(args) >= 2 and args[0] == "--merge":
        merge_base = args[1]
        sources = args[2:]
    else:
        sources = args

    suites = [os.path.basename(os.path.dirname(s)) for s in sources]
    toc_links = ", ".join(f'<a href="#dm42fn_{s}">{html.escape(s)}</a>' for s in suites)
    body_html = render_all_suites(sources)

    if merge_base:
        with open(merge_base, "r", encoding="utf-8") as f:
            base = f.read()

        toc_item = f'\t\t\t<li><a href="#dm42fn">dm42fn Function Library</a> ({toc_links})</li>'
        base = re.sub(
            r'(<h2 id="Home">Contents</h2>\s*<ul>)',
            r"\1\n" + toc_item,
            base,
            count=1,
        )
        base = base.replace(
            "</body></html>",
            f"\n{body_html}\n<a href=\"#Top\">Top</a>\n</body></html>",
            1,
        )
        sys.stdout.write(base)
    else:
        out = [
            "<!DOCTYPE html>",
            '<html lang="en"><head>',
            '<meta http-equiv="content-type" content="text/html; charset=UTF-8">',
            "<title>dm42fn Function Library</title>",
            "<style>",
            "body{font-family: sans-serif;}",
            "h1 {font-weight: bold; color: #000000;}",
            "a {font-weight: bold;}",
            "td {vertical-align: top; padding-right: 2em;}",
            "</style>",
            "</head><body>",
            '<h1 id="Top">dm42fn - Function Library</h1>',
            '<h2 id="Home">Contents</h2>',
            "<ul>",
        ]
        for s in suites:
            out.append(f'<li><a href="#dm42fn_{s}">{html.escape(s)}</a> (<a href="#dm42fn_{s}_vars">Variables</a>)</li>')
        out.append("</ul><br>")
        out.append(body_html)
        out.append('<a href="#Top">Top</a>')
        out.append("</body></html>\n")
        sys.stdout.write("\n".join(out))


if __name__ == "__main__":
    main()
