# 11. Trial exams

> **Estimate:** Read: ~5 min | Exercises: ~4 h | Total: ~4 h: questions 1 h, the practical one 2 h, and an hour to go through it

## What this means

Two parts. The **questions** are like those in Associate (1–14) and Professional (15–26). They are written for this course from the official objectives; they aren't from the real exams. The **practical exam** is like Advanced, on the lab's AWS emulator.

- Questions: about a minute and a half each, without looking anything up. *One* answer is right unless it says otherwise.
- The practical one: two hours by the clock, with only the program's and the provider's documentation. Get into the habit of reading the *whole* task, and of running `plan` again afterwards.
- Eight out of ten right means that you can book Associate. HashiCorp doesn't publish its own limit.

## Exercises

1. **State.** Where is the state when no backend is configured? (a) nowhere (b) `terraform.tfstate` in the folder (c) `~/.terraform.d` (d) `.terraform/`
2. **The lock file.** What should be in git? (a) `.terraform/` (b) `terraform.tfstate` (c) `.terraform.lock.hcl` (d) all of them
3. **Version rule.** Which one is allowed by `~> 5.1.0`? (a) 5.2.0 (b) 5.1.9 (c) 6.0.0 (d) 5.0.9
4. **validate.** What does `terraform validate` need? (a) a login at the provider (b) that `init` has been run (c) an existing state (d) nothing at all
5. **Data source.** What does `terraform destroy` do with what a `data` block has read? (a) deletes it (b) nothing (c) asks (d) an error
6. **Order.** B uses `A.id`. What do you have to write to have A made first? (a) `depends_on` (b) A above B in the file (c) nothing (d) `create_before_destroy`
7. **Sensitive.** A variable has `sensitive = true` and is used in a resource. Where can the value be read? (a) nowhere (b) in the output of `plan` (c) in the state (d) in the lock file
8. **Scope.** A child module needs the root's `var.region`. How? (a) it can see it (b) it is given as an argument in the `module` block (c) `global.region` (d) `parent.region`
9. **Module version.** For which source does `version = "1.2.0"` work? (a) `./modules/net` (b) a git address (c) a registry (d) all
10. **Somebody changed it by hand.** You want to keep the change, and only update the state. (a) `apply -refresh-only` (b) `apply -replace` (c) `init -upgrade` (d) `state rm`
11. **Import.** What does an `import` block do that the command `terraform import` doesn't? (a) can be seen in the plan first (b) writes to the state (c) works without a provider (d) needs no id
12. **Logs.** How do you get the most detailed log in a file? (a) `terraform -debug` (b) `TF_LOG=TRACE` and `TF_LOG_PATH` (c) `terraform log` (d) `-verbose`
13. **HCP.** What is a workspace in HCP Terraform? (a) a folder on your machine (b) a branch in git (c) one state, with variables, rights and history (d) a cloud account
14. **Two answers.** Which two keep a password *out* of the state? (a) `sensitive = true` (b) an ephemeral value in a write-only argument (c) `TF_VAR_password` into an ordinary argument (d) an ephemeral variable used only in a provider block (e) an encrypted bucket
15. **Expression.** What is `[for k, v in { b = 2, a = 1 } : k if v > 0]`? (a) `["b", "a"]` (b) `["a", "b"]` (c) `[2, 1]` (d) an error
16. **count to for_each.** Two buckets are made with `count`. You change to `for_each`. What does the plan say, without anything more? (a) no changes (b) 2 to add, 2 to destroy (c) 2 to change (d) an error
17. **And how do you avoid it?** (a) `ignore_changes` (b) `moved` blocks from `[0]` to `["a"]` (c) `-target` (d) `prevent_destroy`
18. **Conditions.** Which one only *warns*? (a) `validation` (b) `precondition` (c) `postcondition` (d) `check`
19. **Locked.** A pipeline died, and the state is locked. What do you do first? (a) `force-unlock` (b) delete the lock file (c) make sure that no run is still going (d) `-lock=false`
20. **Rights in the pipeline.** What is best for AWS? (a) a key in the pipeline's secrets (b) OIDC, with a role that only this repository and branch may take (c) the key in `terraform.tfvars` (d) a shared user, changed every quarter
21. **Exactly what was approved.** (a) `apply -auto-approve` (b) `plan -out=p` and then `apply p` (c) `apply -refresh=false` (d) `plan -detailed-exitcode`
22. **A private network.** HCP Terraform must make something in a data centre without an opening to the Internet. (a) execution mode *agent* (b) *remote* (c) a VCS-driven run (d) a run trigger
23. **Policy.** A rule must never be broken, not even by an administrator of the organization. In Sentinel: (a) advisory (b) soft-mandatory (c) hard-mandatory (d) a run task
24. **Provider in a module.** What belongs in a module that others use? (a) `provider "aws" { region = … }` (b) `required_providers`, with a minimum version (c) a backend (d) `terraform.tfvars`
25. **Unit test.** What makes `terraform test` run without a login? (a) `command = apply` (b) `mock_provider` (c) `-refresh=false` (d) `expect_failures`
26. **An AI writes it.** It uses arguments that the provider took away last year. What helps most? (a) a larger model (b) `init -upgrade` (c) the Terraform MCP server (d) `fmt`
27. **The practical exam.** Two hours: `cd ~/opentofu/11-trial`, `. ./env.sh`, and read `README.md`. Four tasks: take over, repair, refactor, share. `./check.sh` marks it.

## How to solve

1. **b.** The *local* backend.
2. **c.** The first can be fetched again, and the second holds secrets.
3. **b.** Three numbers: only the last may rise. `~> 5.1` would have let 5.2.0 through.
4. **b.** It must have the providers, to know which arguments there are. It asks no API.
5. **b.** It only reads.
6. **c.** The reference is enough. `depends_on` is for what doesn't show in the text.
7. **c.** The word only hides it on the screen.
8. **b.** A module sees only what it is given.
9. **c.** For git you write `?ref=v1.2.0` in the address.
10. **a.** And change the text too, or the next plan takes it back.
11. **a.** Both need an id, and a provider.
12. **b.**
13. **c.** In the program itself it is only one more state for the same folder.
14. **b and d.** (e) protects the file from others, but the password is in it.
15. **b.** Maps are gone through in the order of their keys, and `k` is the key.
16. **b.** The addresses are new: `x[0]` is gone, and `x["a"]` has come.
17. **b.**
18. **d.**
19. **c.** Then `force-unlock`, with the id from the error.
20. **b.** Nothing to steal, and nothing to change.
21. **b.** If the state has changed since, `apply` refuses: *saved plan is stale*.
22. **a.** The agent is on the inside and fetches its work.
23. **c.** *Soft-mandatory* can be overridden by those with the right to.
24. **b.** With `configuration_aliases` when it needs more than one.
25. **b.**
26. **c.** It looks up today's documentation.
27. Solutions in `~/opentofu/solutions/11-trial`. What usually takes the time:

    - **a-import:** get the ids from `make.sh`. `plan` until it says `2 to import, 0 to add` and only the tag to change. If it says *must be replaced*, look for `# forces replacement`: that argument is different from what is there. Never `apply` then.
    - **b-broken:** `init` finds the first fault (`awscc` is another provider), `validate` most of the others, one at a time: `for_each` with a list, a circle in `locals`, `+` between texts, `[*]` on a map, and an output that must be `sensitive`.
    - **c-refactor:** `moved`, from `aws_s3_bucket.sales` to `module.team["sales"].aws_s3_bucket.this`. `ops` *after* a plan with nothing to do, so that you see two things apart.
    - **d-share:** make the bucket first. `cidrsubnet("10.60.0.0/16", 8, i)`, `for_each` over the zones, `terraform_remote_state`, a `dynamic "ingress"`, and `validation` with `alltrue`.

    With Terraform 1.6, as in the real one, you need `dynamodb_table` in place of `use_lockfile`, and `terraform` for `tofu`.
