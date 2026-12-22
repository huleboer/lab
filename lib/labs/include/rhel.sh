# shellcheck shell=bash
# include/rhel.sh - package repos for RHEL labs: the install DVD (VMs made with -D), or
# Red Hat's repos when RHSM_ORG + RHSM_ACTIVATION_KEY (or RHSM_USER + RHSM_PASSWORD)
# are set in ~/etc/mkvm.local.conf.
# rhel_repos "<vms>" [NEED_RHSM=1]
# rhel_cgroup2 "<vms>": cgroup v2 (RHEL 8 boots with v1, which the kubelet of Kubernetes
# 1.35+ refuses), rebooting the VMs that still run v1.
rhel_cgroup2() {
    local vm need=()
    lab_scripts "$1" cgroup-v2.sh
    for vm in $1; do
        [[ $(lab_ssh "$vm" stat -fc %T /sys/fs/cgroup) == cgroup2fs ]] || need+=("$vm")
    done
    if [[ ${#need[@]} -gt 0 ]]; then lab_reboot "${need[*]}"; fi
}
rhel_repos() { lab_scripts "$1" rhel-repos.sh RHSM_ORG RHSM_ACTIVATION_KEY RHSM_USER RHSM_PASSWORD "${@:2}"; }
