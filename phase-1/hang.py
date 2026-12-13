#!/usr/bin/env python3
"""Phase 1 Level 3 "What is this process doing?": a process that hangs.

    python3 hang.py &

Don't read this file further until you've found out, with ps, /proc and
strace, exactly what it's waiting for and how to unblock it.
"""

import os
import time

FIFO = "/tmp/practice-fifo"

print(f"PID {os.getpid()} started; it will look stuck. Find out why.", flush=True)
time.sleep(1)
if not os.path.exists(FIFO):
    os.mkfifo(FIFO)
with open(FIFO) as pipe:          # blocks until something opens the pipe for writing
    data = pipe.read()            # then blocks until the writer closes it
print(f"unblocked, received: {data!r}", flush=True)
os.remove(FIFO)
