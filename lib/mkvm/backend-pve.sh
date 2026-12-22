# shellcheck shell=bash
# backend-pve.sh - mklab backend for Proxmox VE (priority 2): not written yet.
# Implement the functions listed in backend-kvm.sh, with a mkvm for this
# hypervisor (same options as bin/mkvm) behind be_vm_create. See AGENTS.md.

be_check() { die "the pve backend is not written yet (see lib/mkvm/backend-kvm.sh and AGENTS.md)"; }
