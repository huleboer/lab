# 3. Variables, loops and modules

> **Estimate:** Read: ~15 min | Exercises: ~2 h | Total: ~2.5 h

## What this means

### Where values come from

The last one wins: `default` in the variable → `TF_VAR_name` in the environment → `terraform.tfvars` → `*.auto.tfvars` → `-var` and `-var-file` on the command line. No value anywhere: it asks. In a pipeline use `-input=false`, so that it stops instead.

Give each variable a `type`, a `description`, and a `validation` when a wrong value would hurt. An error before the plan costs nothing.

### Several of the same

| | Use it for | Beware |
|---|---|---|
| `count = 3` | on or off (`count = var.monitoring ? 1 : 0`) | they are numbered. Take away the first of three, and the other two are *renumbered*, that is, replaced |
| `for_each = { … }` | everything else | they are named by key, so the others are left alone. The keys must be known before `apply` |

`{ for k, v in x : k => v.port if v.open }` makes a new map, `[for …]` a list, and a `dynamic` block repeats a block inside a resource.

### Modules

A module is a folder with `.tf` files. Variables in, outputs out. You already have one: the folder you are in is the *root module*.

```hcl
module "site" {
  source = "./modules/site"                                       # a folder
  # source  = "terraform-aws-modules/vpc/aws"                     # the registry, with version = "~> 6.0"
  # source  = "git::https://git.example.com/net.git?ref=v1.4.0"   # git, with a tag
}
```

- **Make one when you have done the same thing three times**, not before.
- **Few variables.** A module with sixty of them is only the provider with extra steps.
- **No `provider` block in it**, only `required_providers`. The root decides where.
- **Always a version** on what comes from outside. It runs with your rights: read it first, as you would any script.

### dev, test and prod

One folder for each, all calling the same modules, with a state each. That is clear and dull. `tofu workspace` gives several states for the same folder, which is good for short-lived copies, but it is too easy to be standing in the wrong one for `prod`.

## Exercises

Work in `~/opentofu/03-modules`.

1. **A module.** Turn the web server into `modules/site` with `name`, `port`, `text` and `memory`. The name may only hold small letters, digits and hyphens; the port must be 1024 or higher. Output: the address.
2. **Three sites** from one map with `for_each`: dev, test and prod, where only prod has more memory. Output all three addresses.
3. **Take away dev** from the map, and read the plan. Do the same with a copy that uses `count`. What is the difference?
4. **A wrong value.** Set the port to 80. When do you hear about it?
5. **A file for each environment.** Put the map in `lab.tfvars` instead, and use it.
6. **Somebody else's module.** Look up [terraform-aws-modules/vpc](https://github.com/terraform-aws-modules/terraform-aws-vpc). How many variables does it have? Would you use it for the network in [the cloud course](../cloud/02-aws.md)?

## How to solve

1. `solutions/03-modules/modules/site/main.tf`. `can(regex(…))` turns an error into `false`.
2. `solutions/03-modules/main.tf`. `optional(string, "Hello")` in the type gives each site a default, so the map can be short.
3. With `for_each`: `2 to destroy`, dev's container and its image resource (the image itself stays, because of `keep_locally`), and the others aren't mentioned. With `count`: site 0 becomes what was site 1, and so on, so all of them are replaced to get rid of one.
4. At `tofu plan`, with your own error message, before anything is touched. `tofu validate` doesn't see it, because it doesn't have the values.
5. `tofu apply -var-file=lab.tfvars`. Commit files without secrets. `.gitignore` in `~/opentofu` keeps out `*.auto.tfvars`, for the ones with.
6. Over two hundred. It is good, and used by thousands. But write the network by hand once, as there, or you won't understand what it made when it goes wrong.
