#!/usr/bin/env python3
"""hog: use up resources, to see what the limits do.
    hog.py mem MB        take that much memory, 10 MB at a time, and keep it
    hog.py cpu N         keep N processors busy, and say how much each second gets done
    hog.py pids N        start N processes
"""
import multiprocessing as mp
import sys
import time


def spin(n):
    while True:
        end, done = time.time() + 1, 0
        while time.time() < end:
            sum(range(1000))
            done += 1
        if n == 0:
            print(f"work done in a second: {done}", flush=True)


if __name__ == "__main__":
    what, much = sys.argv[1], int(sys.argv[2])
    if what == "mem":
        keep = []
        for mb in range(10, much + 1, 10):
            keep.append(bytearray(b"x" * 10_000_000))
            print(f"{mb} MB", flush=True)
            time.sleep(0.05)
        print("got it all", flush=True)
        time.sleep(3600)
    elif what == "cpu":
        for i in range(much):
            mp.Process(target=spin, args=(i,)).start()
    elif what == "pids":
        for i in range(much):
            mp.Process(target=time.sleep, args=(3600,)).start()
        print(f"{much} processes", flush=True)
