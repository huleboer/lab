# 10. All of it, once

> **Estimate:** Read: ~5 min | Exercises: ~8 h | Total: ~8 h (6 to 10)

## What this means

One task without steps, that you can show to others. It takes the OpenTofu course too, at least [state](../opentofu/02-state.md), [modules](../opentofu/03-modules.md) and [checks](../opentofu/04-checks.md). The rule: somebody else must be able to clone the repository and get the same with three commands.

## Exercises

1. **The task.** A small company wants a web page, a place for uploaded files, and an app that may write there and nowhere else. Make `~/cloud/10-capstone` with:
   - a module `site-storage` with **two** variants, for two of the three clouds, with the same variables and outputs
   - `environments/dev` and `environments/prod`, each with a state of its own, encrypted
   - checks on names and addresses, so that a wrong value stops at `plan`
   - an identity for the app with as few rights as possible
2. **Tests**: `tofu test` with mocks, for the names, for that nothing is open to the world, and for that `prod` can't be deleted by accident.
3. **A pipeline** (GitHub Actions or GitLab CI): `fmt`, `validate`, `tflint`, `trivy`, `test` on each pull request. No keys.
4. **Drift.** Change something by hand in the emulator. Show how you find it, and put it right.
5. **Move.** Rename the module, and add a third environment, without anything being deleted in the plan for `prod`.
6. **README.md** for a stranger: what, a drawing, how to start, what it costs in the real cloud, how to delete it.
7. **For real**, if you have an account: `dev` in one real cloud for an hour, with pictures, and then the proof that it is gone.

## How to solve

There isn't one answer. Check yourself against this:

1. The two variants have different resources and *the same* `variables.tf` and `outputs.tf`. If a variable makes sense in only one of them, it doesn't belong in the interface. `git grep -n 'provider "'` finds nothing in `modules/`.
2. `prevent_destroy` can't take a variable in every version; try it, and if not, test for what guards `prod` instead (a lock, `deletion_protection`, or versioning on the bucket). See [checks](../opentofu/04-checks.md) for the form of the tests.
3. The jobs that read the text need no login at all, and are therefore safe for pull requests from strangers. `plan` against a real cloud isn't.
4. `tofu plan -detailed-exitcode; echo $?` gives 2 when something differs.
5. A `moved` block. The plan for `prod` ends with `0 to add, 0 to change, 0 to destroy`.
6. Let somebody try, or an AI with a clean container, and watch where they stop. That is the best test of a README.
7. Pictures without account numbers, addresses and names.
