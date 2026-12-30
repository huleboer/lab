# 5. The language in depth

> **Estimate:** Read: ~25 min | Exercises: ~2.5 h | Total: ~3 h

## What this means

Modules 1 to 4 are enough to work. This one is about *reading* what others have written, and saying beforehand what comes out. All three Terraform exams ask for that.

### Types

`string`, `number`, `bool` are the simple ones. The others hold several:

| Type | Example | Remember |
|---|---|---|
| `list(string)` | `["a", "b"]` | in order, found by number: `x[0]` |
| `set(string)` | `toset(["b", "a"])` | no order, no duplicates, no numbers. This is what `for_each` wants |
| `map(number)` | `{ web = 80 }` | found by name: `x["web"]` |
| `object({…})` | `{ name = "a", port = 80 }` | each part has a type of its own; `optional(number, 80)` may be left out |
| `tuple([…])` | `["a", 80]` | rarely written, but it is what `[…]` is until something converts it |

`null` means "as if I hadn't written it", so the provider's own default is used.

### Three ways to make a list out of a list

```hcl
[for s in var.servers : s.name if s.open]            # a list
{ for s in var.servers : s.name => s.port }          # a map. The same key twice is an error
{ for s in var.servers : s.env => s.name... }        # ... gathers them: { prod = ["a", "b"] }
aws_instance.web[*].id                               # the short form, for lists (count), not for maps (for_each)
```

### Functions worth knowing by heart

| For | Functions |
|---|---|
| maps | `merge` (the last one wins), `lookup(map, key, default)`, `keys`, `values`, `zipmap` |
| lists | `concat`, `flatten`, `distinct`, `contains`, `length`, `element` (goes round), `slice`, `setproduct` |
| the first that works | `coalesce` (not null, not empty), `try(a.b.c, "x")`, `can(…)` gives true or false |
| text | `join`, `split`, `format("%02d", 7)`, `replace`, `trimspace`, `templatefile(path, { … })` |
| files | `file`, `fileset`, `filesha256`, `csvdecode`, `yamldecode`, `jsonencode` |
| networks | `cidrsubnet(range, extra bits, number)`, `cidrhost(range, number)` |

You can't write your own in the language (a provider may bring some: `provider::name::function()`). Try them in `tofu console`.

### What stops a mistake, and when

| | Asked | If it is wrong |
|---|---|---|
| `validation` in a variable | first of all | stops |
| `precondition` in a resource or output | before it is made; may look at other resources and data sources | stops |
| `postcondition` | after it is made or read; may use `self` | stops what depends on it. **What was made stays** |
| `check` block with `assert` | last in each plan and apply | only a **warning** |

### `lifecycle`

| Rule | For |
|---|---|
| `create_before_destroy` | the new one first, then the old one away. The names must be able to differ, so use `name_prefix` |
| `prevent_destroy` | databases, state buckets. It doesn't help if you take the whole block out of the text |
| `ignore_changes = [tags]` | when something else is *meant* to change it, such as autoscaling |
| `replace_triggered_by` | make it again when *another* resource changes. `terraform_data` holds a plain value to point at |

### More than one of the same provider

A provider block without `alias` is the default. The others get a name, and a resource chooses with `provider = aws.us`. A module gets them through `providers = { aws.copy = aws.us }`, and says what it needs with `configuration_aliases`.

### The last resort

A `provisioner` (`local-exec`, `remote-exec`, `file`) runs a command when a resource is made. OpenTofu doesn't know what it did: it isn't in the plan, and if it fails, the resource is *tainted* and made again next time. Use cloud-init, an image, or Ansible.

## Exercises

Work in `~/opentofu/05-language`, where `servers.csv` is.

1. **Say it first, then try.** Write down your answers, and then look in `tofu console`:

   ```hcl
   merge({ a = 1, b = 2 }, { b = 3 })
   lookup({ a = 1 }, "b", 0)
   element(["a", "b", "c"], 4)
   flatten([["a"], [], ["b", "c"]])
   coalesce("", null, "x")
   try(tonumber("ten"), 10)
   cidrsubnet("10.0.0.0/16", 8, 2)
   cidrhost("10.0.2.0/24", 5)
   [for k, v in { b = 1, a = 2 } : "${k}${v}"]
   toset(["b", "a", "b"])
   format("web-%02d", 7)
   setproduct(["dev", "prod"], ["a", "b"])
   ```

2. **From a table.** Read `servers.csv`. Make a map with the name as key, one with the names gathered for each `env`, and a list of the ports in prod.
3. **One block for each.** Make a container `gateway` that publishes a port for each server where `open` is true, with a `dynamic` block.
4. **Conditions.** Make the plan stop when no server is open. Make a *check* that warns when two servers have the same port. Try both, by changing the table.
5. **Again, please.** Make the container be replaced when `var.release` goes up, and only then.
6. **Two regions.** Write a module that makes one bucket in each of two regions, and gets both providers from outside. Use the lab's AWS emulator.
7. **Read this**, without running it. What are the addresses of what is made when `var.names` is `["a", "b"]`? What happens to them when it becomes `["b"]`?

   ```hcl
   resource "aws_sqs_queue" "one" {
     count = length(var.names)
     name  = var.names[count.index]
   }
   resource "aws_sqs_queue" "two" {
     for_each = toset(var.names)
     name     = each.key
   }
   ```

## How to solve

1. In order: `{a = 1, b = 3}` · `0` · `"b"` (4 goes round: 4 − 3 = 1) · `["a", "b", "c"]` · `"x"` · `10` · `"10.0.2.0/24"` · `"10.0.2.5"` · `["a2", "b1"]` (a map is always gone through in alphabetical order) · a set of `"a"` and `"b"` · `"web-07"` · the four pairs.
2. The top of `solutions/05-language/main.tf`. Everything from a CSV file is text, therefore `tonumber` and `tobool`. Without the `...` it stops: `Duplicate object key`.
3. `dynamic "ports"` in the solution. Inside `content` it is called `ports.value`, after the block, not `each.value`. Run `plan` again afterwards. If it wants to swap two ports for ever, the order is the reason: a map goes by its keys, here the names, while the provider sorts by port. The solution therefore uses the port as key. Use `dynamic` seldom: ten written lines are easier to read than one clever loop.
4. With only `false` in the column `open`: `Error: Resource precondition failed`, and your own text. With the same port twice: `Warning: Check block assertion failed`, and the plan goes on.
5. `replace_triggered_by` can only point at resources, so the number goes through `terraform_data`. `tofu apply -var release=2`: the plan says `# docker_container.gateway will be replaced due to changes in replace_triggered_by`.
6. `solutions/05-language/regional` and the end of `main.tf`. First, for the emulator: `export AWS_ENDPOINT_URL=http://localhost:4566 AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test`. The output shows both regions.
7. `aws_sqs_queue.one[0]` and `[1]`, `aws_sqs_queue.two["a"]` and `["b"]`. Afterwards: `one[0]` becomes `b`, that is, it is replaced since the name can't be changed, and `one[1]` is deleted. Of the others, only `two["a"]` is deleted. This is asked in some form in every exam.
