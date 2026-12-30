# 15. All of it, once

> **Estimate:** Read: ~10 min | Exercises: ~4 h | Total: ~4 h

## What this means

A job as you could get it at work, or on an exam. No recipe; the modules are allowed. Set aside an afternoon.

> **The assignment.** `visits` is going into production on box1. Colleagues on box2 are going to use it.
>
> 1. A `Containerfile` with a fixed base, not root, a health check, and a stop that takes under two seconds.
> 2. The image is in *your* registry (TLS and login) as `box1:5000/team/visits:2.0`, scanned, and with no CRITICAL findings that have a fix.
> 3. The app, Redis with a password, and nginx in front, in `~/containers/prod/compose.yaml` *or* as Quadlet files. Only nginx can be reached from outside, on port 80.
> 4. Redis can't be reached by nginx. The password is not in any variable, image or git.
> 5. Everything has a memory limit, a CPU limit and a limited log.
> 6. All of it comes up by itself after `sudo reboot`, and the count is still there.
> 7. A backup of the data each night, *and a restore that you have tried*.
> 8. A page, `RUNBOOK.md`: how to update, go back, find the logs, give it more memory, and restore.

Then **let somebody break it** (or an AI agent, from the [AI course](../ai/16b-operations.md)): stop something, take away a network, fill the disk, change a password. Find it with the five questions in module 13.

## Do you know containers now?

- [ ] explain to a colleague what a container is, without saying "lightweight VM"
- [ ] write a Containerfile for an app of your own, and say why the lines are in that order
- [ ] say why `localhost` doesn't work between containers, and what to do instead
- [ ] find out in five minutes why a published port doesn't answer
- [ ] make a registry that another machine trusts, without turning off the check
- [ ] tell 137 from 143, and give a running container more memory
- [ ] say what lives in a volume, and restore it
- [ ] do the same thing with Podman, without root, as a systemd service
- [ ] name three things that make a container unsafe

## How to solve

There are many right answers. Check yours:

```
curl -s http://box1/                                          # from box2: the count goes up
nc -zvw1 box1 6379; nc -zvw1 box1 8000                        # from box2: both closed
docker inspect $(docker ps -q) -f '{{.Name}} mem={{.HostConfig.Memory}} cpu={{.HostConfig.NanoCpus}} log={{.HostConfig.LogConfig.Type}}'
docker inspect $(docker ps -q) | grep -i passw                # only the name of a file
trivy image --severity CRITICAL --ignore-unfixed box1:5000/team/visits:2.0
time docker compose stop app
sudo reboot                                                   # and the first line again
```

Usual weaknesses: the app can't write its secret file's name but reads it as root (step 4: owner 10001, mode 400); nginx keeps the app's old address (module 10); a backup nobody has unpacked.
