# diskalert

Reads the output of `df -P` and names the file systems that are too full.

    diskalert LIMIT < df.txt          read standard input
    diskalert LIMIT --host HOST       run "df -P" on HOST over SSH

- One line for each file system where use is LIMIT percent **or more**: `MOUNTPOINT PERCENT%`, in the order they came.
- A mount point can contain spaces. `-` as capacity means "doesn't apply": skip the line.
- Exit code 0: nothing over the limit. 1: something is. 2: it couldn't find out (bad LIMIT, no input, a line it can't read, SSH failed),
  with a message on standard error. **Never 0 when it doesn't know.**
