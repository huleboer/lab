# Trial exam: four tasks, 2 hours

The rules are in module 11 of the course. Start with `. ~/opentofu/11-trial/env.sh`. Everything is on the lab's AWS emulator.
Only the providers' and OpenTofu's (or Terraform's) own documentation is allowed. No AI, no search engine, no `solutions/`.

- **a-import** (30 min). Run `./make.sh` once: somebody has made a security group and a machine by hand. Write the configuration, and take both under
  OpenTofu without changing or replacing anything. Then change the tag `env` of the machine from `test` to `prod`, and nothing else.
- **b-broken** (25 min). The configuration has six faults. Repair them until `apply` works, and a new `plan` says that there is nothing to do. The comments say what was meant.
- **c-refactor** (35 min). Run `tofu init && tofu apply` first. Then make a module `modules/team`, used once with `for_each`. No bucket or role may be made again.
  Add the team `ops` at the end. The last plan before that must say 0 to add, 0 to change, 0 to destroy.
- **d-share** (30 min). Make two configurations, `network` and `app`, each with a state in the bucket `trial-state` (keys `network.tfstate` and `app.tfstate`), with a lock.
  `network` makes a VPC `10.60.0.0/16` and two subnets, worked out with a function, in two zones, and gives out their ids as a map. `app` reads them from the other state,
  and makes a security group called `trial-app` in that VPC, with one rule for each of the ports 80 and 443 from one variable. A port below 80 must be refused at `plan`.

Check: `./check.sh`
