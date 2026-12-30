#!/usr/bin/env python3
"""Build the web site: a front page, and each course as a book with a menu and search.

  docs/site/build.py [OUTDIR]     default: ~/.cache/lab-site/html

Needs mdbook (https://github.com/rust-lang/mdBook/releases), and qrencode for the QR code on the
front page (left out without it). The pages are the course's own
Markdown files: nothing is written twice. The menu comes from the module table in the README.

  index.html          the front page, with a card for each entry in COURSES
  courses/NAME/       the course in docs/courses/NAME

A new course: add it to COURSES. Other documentation can get its own folder beside courses/.
"""
import html
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
COURSES = [  # folder in docs/courses, title, text on the front page, pages after the modules
    ("ai", "Using AI: a practical course",
     "Chat, command line agents, editors, local models, automation and office apps, step by step with pictures.",
     [("cli-reference.md", "Command reference"), ("videos.md", "Videos"), ("still-to-try.md", "Still to try")]),
    ("containers", "Containers: a practical course",
     "Docker and Podman side by side: build, connect, limit, secure and repair containers, all the way to production.",
     [("cheatsheet.md", "Cheat sheet")]),
    ("opentofu", "OpenTofu: a practical course",
     "Infrastructure as text: plan, state, modules, tests and secrets, on your own machine and with no cloud account. Also for HashiCorp's three Terraform exams.",
     []),
    ("vault", "Vault and OpenBao: a course for operations",
     "Secrets in operation: seals and keys, a cluster, policies, tokens, the agent and the audit log, for HashiCorp's Vault Operations Advanced.",
     []),
    ("cloud", "Cloud: a practical course",
     "AWS, Azure and Google Cloud side by side, on emulators on your own machine, and a cloud of your own with CloudStack: no account and no bill until you want one.",
     []),
    ("ubuntu", "Ubuntu SysAdmin: a course for Canonical's exams",
     "Using Linux Terminal, Using Ubuntu Desktop and Using Ubuntu Server: every published topic, with exercises, solutions and trial exams.",
     []),
]
MOVED = "ai"  # this course was at the root until 2026-12-28: its old addresses lead to the new ones
RENAMED = {  # pages of the course cloud until 2026-12-30, when OpenTofu got a course of its own
    "02-opentofu": "../opentofu/01-first-steps", "03-state": "../opentofu/02-state", "04-modules": "../opentofu/03-modules",
    "05-checks": "../opentofu/04-checks", "06-aws": "02-aws", "07-azure": "03-azure", "08-google-cloud": "04-google-cloud",
    "09-cloudstack": "05-cloudstack", "10-real-cloud": "06-real-cloud", "11-free-and-training": "07-free-and-training",
    "12-programmes": "08-programmes", "13-certifications": "09-certifications", "14-capstone": "10-capstone"}
RENUMBERED = {  # pages of the course opentofu until 2026-12-30, when it grew
    "05-capstone": "09-capstone", "06-certification": "10-certifications"}


def repo_url():
    """https://github.com/OWNER/REPO, from GitHub Actions or from the git remote."""
    if os.environ.get("GITHUB_REPOSITORY"):
        return f"{os.environ.get('GITHUB_SERVER_URL', 'https://github.com')}/{os.environ['GITHUB_REPOSITORY']}"
    out = subprocess.run(["git", "-C", str(ROOT), "remote", "get-url", "origin"], capture_output=True, text=True).stdout.strip()
    m = re.search(r"([\w.-]+)[:/]([\w.-]+/[\w.-]+?)(?:\.git)?$", out)
    return f"https://{m[1]}/{m[2]}" if m else ""


def site_url(repo):
    """https://OWNER.github.io/REPO/, where GitHub Pages puts the site of that repository."""
    m = re.fullmatch(r"https://github\.com/([^/]+)/([^/]+)", repo)
    return f"https://{m[1].lower()}.github.io/{m[2]}/" if m else ""


def qr_code(repo):
    """The front page's own address as a QR code, to show to somebody with a phone."""
    site = site_url(repo)
    if not site:
        return ""
    if not shutil.which("qrencode"):
        print("no QR code on the front page: qrencode is missing (sudo apt install qrencode)", file=sys.stderr)
        return ""
    svg = subprocess.run(["qrencode", "-t", "SVG", "--inline", "--svg-path", "-l", "M", "-m", "4", "-o", "-", site],
                         check=True, capture_output=True, text=True).stdout
    svg = svg[svg.index("<svg"):].replace("<svg", '<svg role="img" aria-label="QR code with the address of this page"', 1)
    address = html.escape(site)
    return f'<figure class="qr">{svg}<figcaption>This page on your phone:<br><a href="{address}">{address}</a></figcaption></figure>'


def summary(course, extra):
    readme = (course / "README.md").read_text()
    rows = re.findall(r"^\| (\d+[a-z]?) \| \[([^\]]+)\]\(([^)]+\.md)\)", readme, re.M)
    listed = {r[2] for r in rows}
    missing = sorted(p.name for p in course.glob("[0-9]*.md") if p.name not in listed)
    if missing:
        sys.exit(f"not in the README's module table: {', '.join(missing)}")
    lines = ["# Summary", "", "[About the course](README.md)", "", "# Modules", ""]
    lines += [f"- [{n}. {title}]({name})" for n, title, name in rows]
    lines += ["", "# Reference", ""] + [f"- [{t}]({n})" for n, t in extra if (course / n).exists()]
    return "\n".join(lines) + "\n", listed | {"README.md"} | {n for n, _ in extra}


def fix_links(text, course, pages, url):
    """Links to files that aren't pages of the book go to the repository instead."""
    def one(m):
        target = m[2]
        path, _, anchor = target.partition("#")
        if path == "README.md":  # mdBook calls that page index.html
            return f"{m[1]}(index.html{'#' + anchor if anchor else ''})"
        if not re.fullmatch(r"[\w./-]+", path) or path in pages or path.startswith("img/"):
            return m[0]
        real = (course / path).resolve()
        if not real.exists() or not real.is_relative_to(ROOT):
            sys.exit(f"dead link: {target}")
        other = real.relative_to(ROOT).parts  # docs/courses/NAME/PAGE.md: a page in another course on the site
        if len(other) == 4 and other[:2] == ("docs", "courses") and other[2] in {c[0] for c in COURSES} and real.suffix == ".md":
            page = "index" if real.stem == "README" else real.stem
            return f"{m[1]}(../{other[2]}/{page}.html{'#' + anchor if anchor else ''})"
        kind = "tree" if real.is_dir() else "blob"
        return f"{m[1]}({url}/{kind}/main/{real.relative_to(ROOT)}{'#' + anchor if anchor else ''})"
    parts = re.split(r"(^[ \t]*(?:\d+\.[ \t]+|[-*][ \t]+)?```.*?^[ \t]*```[ \t]*$)", text, flags=re.S | re.M)
    parts[::2] = [re.sub(r"(\[[^\]]*\])\(([^)\s]+)\)", one, p) for p in parts[::2]]
    return "".join(parts)


def build_course(name, title, extra, work, out, url):
    course = ROOT / "docs/courses" / name
    src = work / "src"
    (work / "theme").mkdir(parents=True)
    src.mkdir()
    menu, pages = summary(course, extra)
    (src / "SUMMARY.md").write_text(menu)
    for page in pages:
        (src / page).write_text(fix_links((course / page).read_text(), course, pages, url))
    if (course / "img").is_dir():
        shutil.copytree(course / "img", src / "img")
    shutil.copy(HERE / "site.css", work)
    (work / "theme/header.hbs").write_text('<a class="all-courses" href="{{ path_to_root }}../../index.html">&larr; All courses</a>\n')
    (work / "book.toml").write_text(f'''[book]
title = "{title}"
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
    return pages


def time_needed(name):
    """The totals from the module table in the course's README, for the front page."""
    m = re.search(r"^\| \| \*\*Total, (\d+) modules\*\* \| \| \*\*(~[\d.]+ h)\*\* \| \*\*(~[\d.]+ h)\*\* \| \*\*(~[\d.]+ h)\*\* \|$",
                  (ROOT / "docs/courses" / name / "README.md").read_text(), re.M)
    if not m:
        sys.exit(f"{name}: no row 'Total, N modules' in the README's module table")
    return f"{m[1]} modules, {m[4]}: {m[2]} to read and {m[3]} of exercises"


def front_page(url):
    cards = "\n".join(f'<a class="card" href="courses/{name}/index.html"><h2>{html.escape(title)}</h2><p>{html.escape(text)}</p><p><small>{time_needed(name)}</small></p></a>'
                      for name, title, text, _ in COURSES)
    return (HERE / "front.html").read_text().replace("@CARDS@", cards).replace("@REPO@", html.escape(url)).replace("@QR@", qr_code(url))


def moved_page(target):
    """The page that stands at an old address; it keeps the #heading."""
    return f'''<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><title>Moved</title>
<link rel="canonical" href="{target}">
<script>location.replace("{target}" + location.hash)</script>
<noscript><meta http-equiv="refresh" content="0; url={target}"></noscript>
</head><body><p>This page has moved: <a href="{target}">{target}</a></p></body></html>
'''


def main():
    if not shutil.which("mdbook"):
        sys.exit("mdbook is missing: see https://github.com/rust-lang/mdBook/releases")
    cache = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "lab-site"
    out = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else cache / "html"
    work = cache / "work"
    shutil.rmtree(work, ignore_errors=True)
    out.mkdir(parents=True, exist_ok=True)
    url = repo_url()
    for name, title, _, extra in COURSES:
        pages = build_course(name, title, extra, work / name, out / "courses" / name, url)
        if name == MOVED:
            for page in pages - {"README.md"}:
                old = page.removesuffix(".md") + ".html"
                (out / old).write_text(moved_page(f"courses/{name}/{old}"))
    for old, new in RENAMED.items():
        (out / "courses/cloud" / f"{old}.html").write_text(moved_page(f"{new}.html"))
    for old, new in RENUMBERED.items():
        (out / "courses/opentofu" / f"{old}.html").write_text(moved_page(f"{new}.html"))
    (out / "index.html").write_text(front_page(url))
    print(out / "index.html")


if __name__ == "__main__":
    main()
