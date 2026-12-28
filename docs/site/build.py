#!/usr/bin/env python3
"""Build the AI course as a web site (a book with a menu and search).

  docs/site/build.py [OUTDIR]     default: ~/.cache/lab-site/html

Needs mdbook (https://github.com/rust-lang/mdBook/releases). The pages are the course's own
Markdown files: nothing is written twice. The menu comes from the module table in the README.
"""
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
COURSE = ROOT / "docs/courses/ai"
EXTRA = [("cli-reference.md", "Command reference"), ("videos.md", "Videos"), ("still-to-try.md", "Still to try")]


def repo_url():
    """https://github.com/OWNER/REPO, from GitHub Actions or from the git remote."""
    if os.environ.get("GITHUB_REPOSITORY"):
        return f"{os.environ.get('GITHUB_SERVER_URL', 'https://github.com')}/{os.environ['GITHUB_REPOSITORY']}"
    out = subprocess.run(["git", "-C", str(ROOT), "remote", "get-url", "origin"], capture_output=True, text=True).stdout.strip()
    m = re.search(r"([\w.-]+)[:/]([\w.-]+/[\w.-]+?)(?:\.git)?$", out)
    return f"https://{m[1]}/{m[2]}" if m else ""


def summary(readme):
    rows = re.findall(r"^\| (\d+[a-z]?) \| \[([^\]]+)\]\(([^)]+\.md)\)", readme, re.M)
    listed = {r[2] for r in rows}
    missing = sorted(p.name for p in COURSE.glob("[0-9]*.md") if p.name not in listed)
    if missing:
        sys.exit(f"not in the README's module table: {', '.join(missing)}")
    lines = ["# Summary", "", "[About the course](README.md)", "", "# Modules", ""]
    lines += [f"- [{n}. {title}]({name})" for n, title, name in rows]
    lines += ["", "# Reference", ""] + [f"- [{t}]({n})" for n, t in EXTRA if (COURSE / n).exists()]
    return "\n".join(lines) + "\n", listed | {"README.md"} | {n for n, _ in EXTRA}


def fix_links(text, pages, url):
    """Links to files that aren't pages of the book go to the repository instead."""
    def one(m):
        target = m[2]
        path, _, anchor = target.partition("#")
        if path == "README.md":  # mdBook calls that page index.html
            return f"{m[1]}(index.html{'#' + anchor if anchor else ''})"
        if not re.fullmatch(r"[\w./-]+", path) or path in pages or path.startswith("img/"):
            return m[0]
        real = (COURSE / path).resolve()
        if not real.exists() or not real.is_relative_to(ROOT):
            sys.exit(f"dead link: {target}")
        kind = "tree" if real.is_dir() else "blob"
        return f"{m[1]}({url}/{kind}/main/{real.relative_to(ROOT)}{'#' + anchor if anchor else ''})"
    parts = re.split(r"(^[ \t]*(?:\d+\.[ \t]+|[-*][ \t]+)?```.*?^[ \t]*```[ \t]*$)", text, flags=re.S | re.M)
    parts[::2] = [re.sub(r"(\[[^\]]*\])\(([^)\s]+)\)", one, p) for p in parts[::2]]
    return "".join(parts)


def main():
    if not shutil.which("mdbook"):
        sys.exit("mdbook is missing: see https://github.com/rust-lang/mdBook/releases")
    cache = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "lab-site"
    out = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else cache / "html"
    work = cache / "work"
    shutil.rmtree(work, ignore_errors=True)
    src = work / "src"
    src.mkdir(parents=True)
    url = repo_url()
    menu, pages = summary((COURSE / "README.md").read_text())
    (src / "SUMMARY.md").write_text(menu)
    for name in pages:
        (src / name).write_text(fix_links((COURSE / name).read_text(), pages, url))
    shutil.copytree(COURSE / "img", src / "img")
    shutil.copy(HERE / "site.css", work)
    (work / "book.toml").write_text(f'''[book]
title = "Using AI: a practical course"
language = "en"

[build]
create-missing = false

[output.html]
additional-css = ["site.css"]
default-theme = "light"
preferred-dark-theme = "navy"
smart-punctuation = false
no-section-label = true
git-repository-url = "{url}"

[output.html.fold]
enable = false
''')
    subprocess.run(["mdbook", "build", str(work), "-d", str(out)], check=True)
    print(out / "index.html")


if __name__ == "__main__":
    main()
