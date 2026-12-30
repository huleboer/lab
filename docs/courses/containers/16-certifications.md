# 16. Certifications

> **Estimate:** Read: ~25 min | Exercises: none | Total: ~25 min

Checked on 2026-12-26 at the vendors' own pages. Prices without a link weren't shown there: look them up where you book.

| | Form | Fits this course | Worth it? |
|---|---|---|---|
| **[EX188](https://www.redhat.com/en/services/training/ex188-red-hat-certified-specialist-containers-exam)**, Red Hat Certified Developer in Cloud-native Applications (was "Specialist in Containers") | **hands-on**, 2.5 hours, Podman v5 | all of it, with module 11b | **The one that shows you can.** The natural next step after this course |
| **[DCA](https://training.mirantis.com/certification/dca-certification-exam/)**, Docker Certified Associate (Mirantis) | 55 questions in 90 minutes: 13 multiple choice, 42 yes/no one at a time; US$199 or €200; valid 2 years | all of it, with module 14b; a quarter is swarm | Known name, but theory, and the study guide (v1.5, January 2025) still asks about Docker Enterprise parts (UCP, DTR) |
| **[Docker Foundations](https://www.linkedin.com/learning/paths/docker-foundations-professional-certificate)** (Docker and LinkedIn Learning) | three video courses and an exam; needs a LinkedIn Learning subscription | modules 1–6, 10 | a course certificate, for beginners |
| **[CKAD](https://training.linuxfoundation.org/certification/certified-kubernetes-application-developer-ckad/)**, **CKA**, **CKS** | hands-on, Kubernetes | building images, limits, probes, several containers in a pod | where most employers look. Labs `ckad`, `cka`, `cks`; [CKAD guide](../../certs/ckad.md) |
| **KCNA** | multiple choice | the ideas | a gentle start on Kubernetes; [guide](../../certs/kcna.md) |
| **[LFCS](https://training.linuxfoundation.org/certification/linux-foundation-certified-sysadmin-lfcs/)** | hands-on, Linux | running containers is one of the objectives | if you want Linux broadly; [guide](../../certs/lfcs.md) |
| **[LPIC-3 305](https://www.lpi.org/our-certifications/exam-305-objectives/)**, Virtualization and Containerization | multiple choice and fill-in; needs LPIC-2 | container concepts, Docker, LXC, orchestration are 25 of 60 points | if you are on the LPI road already |
| **[LPI DevOps Tools Engineer](https://www.lpi.org/our-certifications/exam-701-objectives/)** (701, version 2.0) | multiple choice and fill-in | container management, building, orchestration: 13 points, Docker *and* Podman | broad: git, CI/CD, Kubernetes, monitoring |

### How much is covered here?

The course is made for the first two. The others are about other things, and this repo has guides and labs for some of them.

Estimates from 2026-12-28, by Claude: how much of each topic area the modules cover, weighted with the exam's own percentages where it has them. Count on 10 points either way, and on having done the exercises. It isn't the chance of passing.

| Exam | Covered by this course | What is missing |
|---|---|---|
| **EX188** | **about 100%** of the objectives (no public weights) | speed: do the trial exam below until you have half an hour left |
| **DCA** | **about 100%** of the study guide, but Mirantis' own products (MKE, MSR) only as reading | trying MKE and MSR yourself |
| **LPIC-3 305** | **30%** | virtualization: KVM, Xen, libvirt, cloud tools |
| **KCNA** | **20%** | Kubernetes itself. The [guide](../../certs/kcna.md) covers that |
| **CKAD** | **15%** | Kubernetes itself: [guide](../../certs/ckad.md) and the lab `ckad` |
| **LPI DevOps Tools Engineer** | **15%** | git, CI/CD, Kubernetes, monitoring. Module 16c of the [AI course](../ai/16c-cicd-github.md) helps a little |

LFCS has containers as one objective among many. CKA and CKS assume that you know what is here, but hardly ask about it. Docker Foundations isn't estimated: we found no list of topics with weights.

**Suggestion for somebody in operations:** EX188 if your employer runs Red Hat or you want proof of hands-on container skills; otherwise straight on to CKA. DCA only if a job advertisement asks for it.

## EX188, objective by objective

The objectives as they stood on Red Hat's page on 2026-12-26, and where they are here. *On the exam everything must still work after a reboot*, and it is Podman: do the exercises with `podman`.

| Objective | Module |
|---|---|
| **Implement images with Podman and Containerfile**: base image, adding content, user, working directory, commands, ports, variables and arguments, volumes, host and network permissions, life cycles | 4, 5, 11b, 12 |
| **Manage images**: private registry security, different registries, tags, push and pull, back up an image with its layers and metadata *or* a container's state | 3, 8, 11b |
| **Run containers locally with Podman**: logs, events, inspect, environment, publishing, inspecting applications | 2, 6, 11 |
| **Run multi-container applications**: stacks, dependencies, environment, secrets, volumes, configuration | 10, 11, 11b |
| **Troubleshoot**: resources, logs, inspecting, connecting to running containers | 7, 9, 13 |

"Image *or* container state" is `podman save` against `podman commit`/`export` (modules 3 and 11b). Practise on a machine with SELinux and with Red Hat's own images: [module 11b](11b-red-hat.md) says how to get one.

**A trial exam, 2½ hours, Podman only, no notes** (`podman --help` and the manual pages are allowed):

1. Build an image from UBI with a web server that runs as an ordinary user on 8080, takes the page's text as a *build argument*, and has the working directory `/srv`.
2. Push it to a registry with login and a home-made certificate, with two tags.
3. Run it with a volume for the pages; change a page from the outside.
4. Save the image to a file; delete it; load it again. Do the same with a *changed container*.
5. Network, database with a volume and a password as a secret, and an app that finds it by name.
6. The same as a Quadlet, up after a reboot.
7. Somebody else (or `./broken`, translated to Podman) has broken three containers. Repair them.

Solutions to 1–6 are in [module 11b](11b-red-hat.md#how-to-solve).

## DCA, domain by domain

The weights are from [Mirantis' study guide](https://a.storyblok.com/f/146871/x/2001ce939c/docker-study-guide_v1-5-jan-2025.pdf) (v1.5, January 2025).

| Domain | Weight | Module |
|---|---|---|
| Orchestration: swarm, stacks, services, first Kubernetes | 25% | 14, 14b |
| Images: building, managing, registry | 20% | 3, 4, 8 |
| Installation and configuration: storage drivers, logs, backup, certificates, UCP and DTR | 15% | 14, 14b, and the lab's `containers.sh` |
| Networking | 15% | 6, 7, 14b |
| Security: signing, scanning, secrets, mTLS, roles | 15% | 12, 14b |
| Storage and volumes, also in Kubernetes | 10% | 5, 14b |

Two things in the guide no longer exist, Content Trust and devicemapper. Learn the answers all the same: 14b, *Only for the exam*. Most questions show one statement at a time: exercise 10 there is for practice.
