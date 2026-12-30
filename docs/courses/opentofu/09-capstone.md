# 9. All of it, once

> **Estimate:** Read: ~5 min | Exercises: ~5 h | Total: ~5 h (4 to 6)

## What this means

One task without steps, on Docker only, so that it costs nothing and anybody can run it. The rule: somebody else must be able to clone the repository and get the same with three commands.

## Exercises

1. **The task.** A small company wants a web page with a database behind it. Make `~/opentofu/09-capstone` with:
   - a module `site`: a web container, a database container, a network of their own and a volume for the data. Only the web page has a port, on 127.0.0.1
   - `environments/dev` and `environments/prod`, each with a state of its own, encrypted
   - the database's password from `random_password`, and never in a file in git
   - checks on names and ports, so that a wrong value stops at `plan`
2. **Tests**: `tofu test` with mocks, for the names, and for that the database has no port open to the outside.
3. **A pipeline** (GitHub Actions or GitLab CI): `fmt`, `validate`, `tflint`, `trivy`, `test` on each pull request. No keys.
4. **Drift.** Change something by hand with `docker`. Show how you find it, and put it right.
5. **Move.** Rename the module, and add a third environment, without anything being deleted in the plan for `prod`.
6. **README.md** for a stranger: what, a drawing, how to start, how to delete it.

## How to solve

There isn't one answer. Check yourself against this:

1. `git grep -n 'provider "'` finds nothing in `modules/`, and `git grep -i password` finds only names of variables. `docker ps` shows no port for the database. The image is from module 1; for the database, look at its page on Docker Hub for the names of the variables and the folder with the data.
2. See [module 4](04-checks.md) for the form. `mock_provider "docker" {}`, and `length(docker_container.db.ports) == 0` as the condition.
3. The jobs that read the text need no login at all, and are therefore safe for pull requests from strangers.
4. `tofu plan -detailed-exitcode; echo $?` gives 2 when something differs.
5. A `moved` block. The plan for `prod` ends with `0 to add, 0 to change, 0 to destroy`.
6. Let somebody try, or an AI with a clean container, and watch where they stop. That is the best test of a README.

**Next:** the same thing in a real cloud's words is the [capstone of the cloud course](../cloud/10-capstone.md).
