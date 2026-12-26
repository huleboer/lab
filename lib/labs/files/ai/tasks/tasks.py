#!/usr/bin/env python3
"""tasks - a tiny to-do list. Used by the AI course: it has a bug, and room to grow."""
import argparse
import datetime
import json
import os
import sys

PATH = os.environ.get("TASKS_FILE", "tasks.json")


def load(path=PATH):
    if not os.path.exists(path):
        return []
    with open(path) as f:
        return json.load(f)


def save(tasks, path=PATH):
    with open(path, "w") as f:
        json.dump(tasks, f, indent=2)


def add(tasks, title, due=None, priority=3):
    task = {
        "id": len(tasks) + 1,
        "title": title,
        "due": due,
        "priority": priority,
        "done": False,
    }
    tasks.append(task)
    return task


def complete(tasks, task_id):
    for task in tasks:
        if task["id"] == task_id:
            task["done"] = True
            return task
    raise KeyError(task_id)


def overdue(tasks, today=None):
    """Open tasks whose due date has passed. A task due today is not overdue."""
    today = today or datetime.date.today().isoformat()
    return [t for t in tasks if t["due"] and t["due"] <= today]


def show(task):
    mark = "x" if task["done"] else " "
    due = f"  (due {task['due']})" if task["due"] else ""
    return f"[{mark}] {task['id']:>3}  P{task['priority']}  {task['title']}{due}"


def main(argv=None):
    p = argparse.ArgumentParser(prog="tasks")
    sub = p.add_subparsers(dest="cmd", required=True)
    a = sub.add_parser("add")
    a.add_argument("title")
    a.add_argument("--due", help="YYYY-MM-DD")
    a.add_argument("--priority", type=int, default=3, choices=range(1, 6))
    d = sub.add_parser("done")
    d.add_argument("id", type=int)
    sub.add_parser("list")
    sub.add_parser("overdue")
    args = p.parse_args(argv)

    tasks = load()
    if args.cmd == "add":
        print(show(add(tasks, args.title, args.due, args.priority)))
        save(tasks)
    elif args.cmd == "done":
        try:
            print(show(complete(tasks, args.id)))
        except KeyError:
            sys.exit(f"tasks: no task {args.id}")
        save(tasks)
    elif args.cmd == "list":
        for t in sorted(tasks, key=lambda t: (t["done"], t["priority"])):
            print(show(t))
    elif args.cmd == "overdue":
        for t in overdue(tasks):
            print(show(t))


if __name__ == "__main__":
    main()
