# CrewAI on a local model

`crew.py`: two agents, two tasks, one after the other, on Ollama. Slow on a CPU (minutes).

    .venv/bin/python crew.py "why backups need restore tests"
    MODEL=ollama/qwen3.5:0.8b .venv/bin/python crew.py "..."      # faster, worse

The result is printed and written to `out/note.md`.
