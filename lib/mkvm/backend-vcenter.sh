# shellcheck shell=bash
# backend-vcenter.sh - mklab backend for VMware vCenter (priority 3): not written yet.
# Implement the functions listed in backend-kvm.sh, with a mkvm for this
# hypervisor (same options as bin/mkvm) behind be_vm_create. See AGENTS.md.

be_check() { die "the vcenter backend is not written yet (see lib/mkvm/backend-kvm.sh and AGENTS.md)"; }
