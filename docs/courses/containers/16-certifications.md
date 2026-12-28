# 16. Certifications

Checked on 2026-12-26 at the vendors' own pages. Prices without a link weren't shown there: look them up where you book.

| | Form | Fits this course | Worth it? |
|---|---|---|---|
| **[EX188](https://www.redhat.com/en/services/training/ex188-red-hat-certified-specialist-containers-exam)**, Red Hat Certified Developer in Cloud-native Applications (was "Specialist in Containers") | **hands-on**, 2.5 hours, Podman v5 | nearly all of it: see the table below | **The one that shows you can.** The natural next step after this course |
| **[DCA](https://training.mirantis.com/certification/dca-certification-exam/)**, Docker Certified Associate (Mirantis) | 55 questions in 90 minutes: 13 multiple choice, 42 yes/no one at a time; US$199 or €200; valid 2 years | most of it; a quarter is swarm | Known name, but theory, and the study guide (v1.5, January 2025) still asks about Docker Enterprise parts (UCP, DTR) |
| **[Docker Foundations](https://www.linkedin.com/learning/paths/docker-foundations-professional-certificate)** (Docker and LinkedIn Learning) | three video courses and an exam; needs a LinkedIn Learning subscription | modules 1–6, 10 | a course certificate, for beginners |
| **[CKAD](https://training.linuxfoundation.org/certification/certified-kubernetes-application-developer-ckad/)**, **CKA**, **CKS** | hands-on, Kubernetes | building images, limits, probes, several containers in a pod | where most employers look. Labs `ckad`, `cka`, `cks`; [CKAD guide](../../certs/ckad.md) |
| **KCNA** | multiple choice | the ideas | a gentle start on Kubernetes; [guide](../../certs/kcna.md) |
| **[LFCS](https://training.linuxfoundation.org/certification/linux-foundation-certified-sysadmin-lfcs/)** | hands-on, Linux | running containers is one of the objectives | if you want Linux broadly; [guide](../../certs/lfcs.md) |
| **[LPIC-3 305](https://www.lpi.org/our-certifications/exam-305-objectives/)**, Virtualization and Containerization | multiple choice and fill-in; needs LPIC-2 | container concepts, Docker, LXC, orchestration are 25 of 60 points | if you are on the LPI road already |
| **[LPI DevOps Tools Engineer](https://www.lpi.org/our-certifications/exam-701-objectives/)** (701, version 2.0) | multiple choice and fill-in | container management, building, orchestration: 13 points, Docker *and* Podman | broad: git, CI/CD, Kubernetes, monitoring |

### How much is covered here?

Estimates from 2026-12-28, by Claude: how much of each topic area the modules cover, weighted with the exam's own percentages where it has them. Count on 10 points either way, and on having done the exercises. It isn't the chance of passing.

| Exam | Covered by this course | What is missing |
|---|---|---|
| **EX188** | **85%** (no public weights) | SELinux and Red Hat's images in practice, and speed: do the trial exam below |
| **DCA** | **70%** | swarm in depth (a quarter of the exam), Kubernetes, Mirantis' own products, client certificates |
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
| **Implement images with Podman and Containerfile**: base image, adding content, user, working directory, commands, ports, variables and arguments, volumes, host and network permissions, life cycles | 4, 5, 12 |
| **Manage images**: private registry security, different registries, tags, push and pull, back up an image with its layers and metadata *or* a container's state | 3, 8 |
| **Run containers locally with Podman**: logs, events, inspect, environment, publishing, inspecting applications | 2, 6, 11 |
| **Run multi-container applications**: stacks, dependencies, environment, secrets, volumes, configuration | 10, 11 |
| **Troubleshoot**: resources, logs, inspecting, connecting to running containers | 7, 9, 13 |

"Image *or* container state" is `podman save` against `podman commit`/`export` (module 3). Practise on Red Hat's own images too (`registry.access.redhat.com/ubi10/ubi`), with SELinux (`:Z`, module 5): this lab is Ubuntu and has none. The lab `rhel` does.

**A trial exam, 2½ hours, Podman only, no notes** (`podman --help` and the manual pages are allowed):

1. Build an image from UBI with a web server that runs as an ordinary user on 8080, takes the page's text as a *build argument*, and has the working directory `/srv`.
2. Push it to a registry with login and a home-made certificate, with two tags.
3. Run it with a volume for the pages; change a page from the outside.
4. Save the image to a file; delete it; load it again. Do the same with a *changed container*.
5. Network, database with a volume and a password as a secret, and an app that finds it by name.
6. The same as a Quadlet, up after a reboot.
7. Somebody else (or `./broken`, translated to Podman) has broken three containers. Repair them.

## DCA, domain by domain

From Mirantis' study guide: Orchestration 25 % (module 14), Images and registry 20 % (3, 4, 8), Installation and configuration 15 % (14, and the lab's `containers.sh`), Networking 15 % (6, 7), Security 15 % (12), Storage and volumes 10 % (5).
Not here: Mirantis' own products (UCP/MKE, DTR/MSR), and certificates between client and daemon. For Kubernetes in it, the lab `ckad`.
