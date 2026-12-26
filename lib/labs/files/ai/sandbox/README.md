# What can a command reach?

`probe.sh` tries a few harmless things an agent's command could do, and prints what
worked. Run it bare, then in each sandbox, and compare. It reads one byte at most of
what it finds and sends nothing anywhere.
