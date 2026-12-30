# 8. Google Cloud: projects and a global network

> **Estimate:** Read: ~15 min | Exercises: ~2.5 h | Total: ~3 h

## What this means

### What is different

- **The project is everything**: rights, quotas, the bill and the APIs hang on it. Use one for each thing you try, and delete the project afterwards. The *project ID* is unique in the world and can't be changed.
- **APIs are off until you switch them on**, for each project: `gcloud services enable compute.googleapis.com`. The message `… API has not been used in project … before or it is disabled` is the first thing everybody meets.
- **The network is global**, the subnets belong to a region. Machines in Finland and in Iowa can talk on private addresses without anything more.
- **Firewall rules belong to the network** and point at machines by *tag* or, better, by *service account*. A tag can be changed by anybody who can edit the machine.
- **A new project has a network called `default`** that lets SSH in from everywhere. Delete it, or don't use it.
- **IAM** goes from organisation to folder to project to resource, and is inherited downwards. The *basic* roles Owner, Editor and Viewer are too wide: use *predefined* ones such as `roles/storage.objectViewer`.
- **Three resources for rights in OpenTofu**, and it matters which: `_iam_member` adds one person to one role, `_iam_binding` decides *everybody* who has the role, and `_iam_policy` decides *everything*. The last one on a project can lock you out.

### Logging in

`gcloud auth login` is for the `gcloud` command. **`gcloud auth application-default login`** is for programs, OpenTofu among them. When `gcloud` works and `tofu` says no, this is why. Don't download keys for service accounts: use *impersonation* or workload identity federation.

## Exercises

Work in `~/cloud/08-gcp`. The finished version: `~/cloud/solutions/08-gcp`.

1. **A network** without automatic subnets, and two subnets, `web` and `data`, in the same region.
2. **A firewall rule** that lets HTTP in to machines with the tag `web`.
3. **A service account**, and a bucket with a page that *only* it may read. Use `_iam_member`.
4. **Look at it** with `curl` against the emulator: the list of buckets, and the page.
5. **Side by side.** Make a table of three columns with the resources you used in modules 6, 7 and 8 for the same thing. What is missing in one of them?
6. **On paper:** `tofu apply` in a new project says `Compute Engine API has not been used in project`. Three ways to solve it, please, and which is best?
7. **On paper:** a colleague used `google_project_iam_binding` for `roles/editor` with only themselves in it. Who lost what?
8. **Real Google Cloud, if you want** (module 10 first): a new project, `-var target=real -var project=…`, and then delete the project.

## How to solve

1. `auto_create_subnetworks = false`. Otherwise you get one in every region, with addresses you didn't choose, which will collide with something later.
2. `google_compute_firewall` with `target_tags = ["web"]`. Without a target, the rule goes for every machine in the network.
3. `google_storage_bucket_iam_member` with `member = "serviceAccount:${google_service_account.web.email}"`. `uniform_bucket_level_access = true` switches off the old rights on each file, so there is only one place to look.
4. ```bash
   curl -s 'http://localhost:4588/storage/v1/b?project=course-local' | jq -r '.items[].name'
   curl -s 'http://localhost:4588/storage/v1/b/course-local-pages/o/index.html?alt=media'
   ```
   It answers without a login. The real one wouldn't: the emulator doesn't check rights, so exercise 3 is only *tested* in the real cloud.
5. AWS needs an internet gateway, a route table and its connections; Azure needs a resource group and the connection between the security group and the subnet; Google needs neither, but needs the APIs switched on.
6. In the console, with `gcloud services enable`, or with `google_project_service` in the text (`disable_on_destroy = false`). The last one, because then it also works for the next person. It can take a minute before the API answers.
7. Everybody else with `roles/editor` lost it, Google's own service accounts among them, so things that have nothing to do with the matter stop working. Give it back in the console, and use `_iam_member`.
8. `gcloud projects delete ID`. It is gone for you at once, and for good after 30 days.
