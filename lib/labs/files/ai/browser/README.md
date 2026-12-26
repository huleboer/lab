# Browser automation

`site/` is a small web shop order form, with one bug. Serve it, then test it:

    python3 -m http.server 8000 -d site &
    .venv/bin/python check.py             # a fixed script (Playwright): same steps every time

An agent does the same through the Playwright MCP server (`playwright-mcp`), but decides the
steps itself. See module 13 of the course.
