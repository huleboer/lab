# cgroup-v2.sh - boot with cgroup v2. RHEL 8 starts with cgroup v1, and the kubelet of
# Kubernetes 1.35 and later refuses to run on v1. Takes effect at the next boot: the lab
# reboots the VMs that still run v1 (rhel_cgroup2 in include/rhel.sh).
if [[ $(stat -fc %T /sys/fs/cgroup) == cgroup2fs ]]; then log "cgroup v2 already"; exit 0; fi
arg=systemd.unified_cgroup_hierarchy=1
grubby --update-kernel=ALL --args="$arg"
# for kernels installed later
grep -q "$arg" /etc/default/grub || sed -i "s/^GRUB_CMDLINE_LINUX=\"/&$arg /" /etc/default/grub
log "cgroup v2 from the next boot"
