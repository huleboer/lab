"""Order in the lab shop with a real (headless) browser, and take a picture of the result."""
import os
import pathlib
import sys

from playwright.sync_api import sync_playwright

URL = os.environ.get("URL", "http://localhost:8000")
CASES = [(1, False, 100), (1, True, 150), (20, False, 1800)]       # disks, express, expected total

pathlib.Path("out").mkdir(exist_ok=True)
failed = 0
with sync_playwright() as p:
    browser = p.chromium.launch()
    page = browser.new_page()
    for count, express, expected in CASES:
        page.goto(URL)
        page.get_by_label("Name").fill("Kari")
        page.get_by_label("Disks").fill(str(count))
        page.get_by_label("Express").set_checked(express)
        page.get_by_role("button", name="Order").click()
        text = page.get_by_role("status").inner_text()
        ok = text.endswith(f"Total: {expected}")
        failed += not ok
        print("PASS" if ok else "FAIL", f"{count} disks, express={express}: {text}")
    page.screenshot(path="out/order.png")
    browser.close()
sys.exit(1 if failed else 0)
