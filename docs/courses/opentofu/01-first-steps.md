# 1. First steps, without a cloud

> **Estimate:** Read: ~15 min | Exercises: ~1.5 h | Total: ~2 h

## What this means

You write what you want. OpenTofu finds out what is missing and does that. Run it twice, and the second time nothing happens.

| Word | Means |
|---|---|
| **provider** | the plugin that knows an API: `aws`, `azurerm`, `google`, `docker`, `local` … Found in the [registry](https://search.opentofu.org/) |
| **resource** | something OpenTofu makes and owns |
| **data source** | something that exists already, and you only read |
| **variable**, **local**, **output** | what comes in, what you work out, what comes out |
| **state** | the file where OpenTofu remembers what it made (module 2) |
| **plan** | what it intends to do. **Read it.** |

### Why OpenTofu

[OpenTofu](https://opentofu.org/docs/) is the open continuation of Terraform, under the Linux Foundation, made when Terraform changed its licence in 2023. The language is the same, nearly all providers work in both, and the command is `tofu` instead of `terraform`.
One language for AWS, Azure, Google, CloudStack, Docker, DNS and GitHub. What it does **not** do is hide the differences: an `aws_instance` doesn't become an `azurerm_linux_virtual_machine`. You still have to know each cloud.

### The rhythm

```
tofu init       # fetches providers, writes .terraform.lock.hcl (commit that one)
tofu fmt        # tidy layout
tofu validate   # does it make sense?
tofu plan       # what would happen?
tofu apply      # shows the plan, asks, does it
tofu destroy    # takes away all it made
```

### Reading a plan

| Sign | Means | Think |
|---|---|---|
| `+` | will be made | |
| `~` | will be changed in place | usually harmless |
| `-` | will be deleted | did I ask for that? |
| `-/+` | **deleted and made again** | for a database this is a disaster. Look for `# forces replacement` |
| `(known after apply)` | the API decides | |

The last line is the one to read first: `Plan: 1 to add, 0 to change, 1 to destroy.`

### Order

You don't say what comes first. When one resource mentions another (`docker_image.nginx.image_id`), OpenTofu sees it and makes them in that order, and the rest at the same time. Use `depends_on` only when there is a connection that doesn't show in the text.

### Versions

`version = "~> 4.7"` means 4.7 or newer, but not 5. The lock file `.terraform.lock.hcl` then says *exactly* which one, with checksums, so everybody gets the same. `tofu init -upgrade` moves it.

## Exercises

Work in `~/opentofu/01-first` in the lab (make the folder), or on your own machine with OpenTofu and Docker. The finished version is in `~/opentofu/solutions/01-first`.

1. **A web server from a file.** Write `main.tf` with the providers `kreuzwerker/docker` and `hashicorp/local`: a local file `site/index.html`, the image `nginx:1.30-alpine`, and a container called `web` that shows the folder on port 8080, on 127.0.0.1 only. Add an output with the address.
2. **Nothing to do.** Run `tofu apply` again. What does it say?
3. **Change the page**, then the port. Read both plans before you say yes. Which one replaces the container?
4. **Somebody else touches it.** `docker rm -f web`, then `tofu plan`. What does it suggest, and how did it know?
5. **Look around.** Try `tofu state list`, `tofu output -raw url`, `tofu graph`, and `tofu console` (type `cidrsubnet("10.0.0.0/16", 8, 3)`).
6. **Clean up**, and check that it is gone.

## How to solve

1. See `solutions/01-first/main.tf`. `path.module` is the folder the file is in, and Docker wants a full path, therefore `abspath`. Then `tofu init && tofu apply && curl http://localhost:8080/`.
2. `No changes. Your infrastructure matches the configuration.` This is the goal: run it every night, and it tells you when somebody has changed something by hand.
3. The text: `local_file.page must be replaced`, and the container stays (it only reads the folder). The port: `docker_container.web must be replaced`, with `# forces replacement` beside `external`. A container can't change its ports, so it has to be made again.
4. `Plan: 1 to add`. Before each plan OpenTofu asks the API about everything in the state, and the container wasn't there. `tofu apply` brings it back.
5. `state list` shows what it owns, `output -raw` is for scripts, `graph` prints the dependencies in DOT format, and `console` is the place to try functions: `10.0.3.0/24`.
6. `tofu destroy`, then `docker ps -a` and `ls site`. The image stays, because of `keep_locally = true`.
