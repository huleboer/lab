# 9. Your own cloud: Apache CloudStack

> **Estimate:** Read: ~20 min | Exercises: ~4 h | Total: ~4.5 h, plus an hour while the lab installs

## What this means

[Apache CloudStack](https://cloudstack.apache.org/) makes a cloud of your own machines: web console, API, users, networks and bills, with KVM, VMware or XenServer underneath. It is what some hosting companies sell under their own name. Here it is worth learning for a different reason: **you see the inside** of what the big ones hide.

| CloudStack | Means | Like |
|---|---|---|
| **zone** | a data centre | a region with one zone |
| **pod** | a rack | (hidden) |
| **cluster** | hosts of the same kind, with shared storage | (hidden) |
| **primary storage** | the disks of the running machines | EBS |
| **secondary storage** | templates, ISOs and snapshots | S3, where AMIs live |
| **system VMs** | console proxy and secondary storage VM, which CloudStack makes itself | (hidden) |
| **virtual router** | a small VM for each network: DHCP, DNS, NAT, firewall, load balancer, VPN | VPC router, NAT gateway, load balancer |
| **offering** | what a user may choose: size, disk, network | instance type |
| **domain, account, project** | who owns, and who pays | organisation, account, project |

### Four kinds of traffic

*Management* (the server to the hosts), *storage*, *guest* (between the users' machines, one VLAN for each network) and *public* (the way out). In the lab they share one bridge, `cloudbr0`. In a real installation they are apart.

### The lab

```
mklab up cloudstack          # a management server and KVM hosts, nested; needs about 15 GB of free memory
mklab info cloudstack        # addresses, how to read the password
```

A machine in your cloud is then a VM (in a KVM host that is a VM) in a VM. It is slow, but everything is real. Sizes and pitfalls: [docs/labs.md](../../labs.md).

## Exercises

1. **Look around.** Log in to the console. Find the zone, the hosts, the two system VMs and the storage. What does each system VM do?
2. **The first machine, by clicking.** Register Ubuntu's small cloud image as a template, add your SSH key, and make an isolated network, a machine, a public address, a firewall rule and a port forward for SSH. Log in to it as `ubuntu`.
3. **The same on the command line**, with `cmk`. Find the calls the console made in the browser's developer tools.
4. **The same with OpenTofu.** Make an API key for your user, and use `~/cloud/09-cloudstack` from the `cloud` lab, or `tofu` on your own machine.
5. **Look inside.** On the KVM host: `virsh list`. Which machine is the virtual router? Log in to it and find the DHCP and the firewall.
6. **Snapshots and templates.** Take a snapshot of a disk, make a template from it, and start a machine from that. What is this called in AWS?
7. **Another customer.** Make a domain with an account, and limits: 2 machines, 4 GB. Log in as that user. What can't you see?
8. **Break it.** Stop the agent on a host with a machine on it. What does CloudStack say after some minutes, and what happens to the machine?
9. **Make the zone yourself.** `CLOUDSTACK_ZONE=0` in `~/etc/mkvm.local.conf`, a new lab, and the wizard in the console.

## How to solve

**"No destination found for a deployment"** is the error you are most likely to meet: no host has room, or none fits. *Infrastructure → Summary* shows how much is promised away. The system VMs and a router take 2 GB
of a host by themselves, so the lab lets the cluster promise twice the memory it has (`mem.overprovisioning.factor`).


1. *Infrastructure*. The *console proxy* (`v-…-VM`) gives you the screen of a machine in the browser; the *secondary storage VM* (`s-…-VM`) fetches and hands out templates and ISOs. If it isn't *Up* with its agent connected, no template will ever become *Ready*, which is the most common first fault.
2. The template that comes with it is a CentOS from 2010: useless today. *Images → Templates → Register template from URL*: `https://cloud-images.ubuntu.com/minimal/releases/resolute/release/ubuntu-26.04-minimal-cloudimg-amd64.img`, KVM, QCOW2. The secondary storage VM fetches it, and it is *Ready* after a minute or more. (Debian's address answers with a redirect, and CloudStack says "Failed to download ... due to redirection" unless you turn on the setting `store.download.follow.redirects`.) The network is made on *Network → Guest networks*, with the offering for source NAT. It isn't really made until the first machine starts in it: then the virtual router comes. Traffic *out* is closed until you open it under *Egress rules*.
3. ```bash
   cmk list zones filter=name,allocationstate
   cmk list virtualmachines filter=name,state,hostname
   cmk list systemvms filter=name,systemvmtype,state,agentstate
   ```
   Every button in the console is such a call; `cmk` even has the same names.
4. In the console: your user (top right) → *Profile* → *Generate keys*. Then:

   ```bash
   export CLOUDSTACK_API_URL=http://MANAGEMENT-SERVER:8080/client/api
   read -rs CLOUDSTACK_API_KEY; read -rs CLOUDSTACK_SECRET_KEY; export CLOUDSTACK_API_KEY CLOUDSTACK_SECRET_KEY
   tofu init && tofu apply -var ssh_public_key="$(cat ~/.ssh/id_ed25519.pub)"
   ```

   The finished text is `solutions/09-cloudstack/main.tf`. The two labs have a network each: from `cloud1` the management server can only be reached if your host lets traffic pass between the lab networks. libvirt's NAT networks don't. The simplest is to run `tofu` on `mgmt1` itself, or on your host.
5. It is called `r-…-VM`. From the host: `ssh -i /root/.ssh/id_rsa.cloud -p 3922 root@LINK-LOCAL-ADDRESS`, with the address from `cmk list routers`. `iptables -S`, `cat /etc/dhcphosts.txt` and `ps ax | grep dnsmasq`: nothing magic, just Linux.
6. An EBS snapshot, and an AMI made from it.
7. The hosts, the storage, the system VMs, and everybody else's machines. An ordinary customer sees a cloud, not a data centre.
8. The host goes to *Alert* or *Disconnected*. The machine goes on running, since the agent only takes orders. CloudStack doesn't start it on another host until it is sure that it is dead there, which needs *Host HA* with out-of-band management: otherwise two copies could write to the same disk.
9. The wizard asks for the same as `lib/labs/scripts/cloudstack-zone.sh` does with `cmk`. Read that one beside it.
