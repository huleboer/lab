# tasks

A tiny to-do list for the command line. Python 3, standard library only.

    python3 tasks.py add "Renew certificate" --due 2030-01-31 --priority 1
    python3 tasks.py list
    python3 tasks.py done 1
    python3 tasks.py overdue

Tasks are kept in `tasks.json` (`TASKS_FILE` to change it).
Tests: `python3 -m unittest discover -s tests`
