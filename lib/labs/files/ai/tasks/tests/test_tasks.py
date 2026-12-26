import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import tasks


class TasksTest(unittest.TestCase):
    def setUp(self):
        self.list = []

    def test_add_numbers_tasks(self):
        self.assertEqual(tasks.add(self.list, "a")["id"], 1)
        self.assertEqual(tasks.add(self.list, "b")["id"], 2)

    def test_complete(self):
        tasks.add(self.list, "a")
        self.assertTrue(tasks.complete(self.list, 1)["done"])

    def test_complete_unknown(self):
        with self.assertRaises(KeyError):
            tasks.complete(self.list, 7)

    def test_overdue(self):
        tasks.add(self.list, "late", due="2030-01-01")
        tasks.add(self.list, "today", due="2030-01-02")
        tasks.add(self.list, "never")
        found = [t["title"] for t in tasks.overdue(self.list, today="2030-01-02")]
        self.assertEqual(found, ["late"])


if __name__ == "__main__":
    unittest.main()
