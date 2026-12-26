# A minimal MCP server

`server.py` speaks the Model Context Protocol over stdin/stdout: newline-separated
JSON-RPC 2.0. It offers one tool, `host_facts` (read-only). Read it: an MCP server is
just a program that lists tools and runs them. Real ones use an SDK.

    ./server.py --selftest
