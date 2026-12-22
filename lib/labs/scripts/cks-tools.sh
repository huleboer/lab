# cks-tools.sh - CKS tooling from the projects' official package repos.
#   TOOLS  any of: apparmor falco gvisor trivy kube-bench
#   KUBE_BENCH_VERSION  e.g. 0.17.0 (a .deb from the project's GitHub release)
export DEBIAN_FRONTEND=noninteractive
for t in $TOOLS; do
    case $t in
        apparmor)
            retry 3 apt-get -qq install -y apparmor-utils ;;
        falco)
            dpkg -s falco &>/dev/null && continue
            log "Falco (download.falco.org, modern eBPF driver)"
            retry 3 curl -fsSL https://falco.org/repo/falcosecurity-packages.asc \
                | gpg --batch --yes --dearmor -o /usr/share/keyrings/falco-archive-keyring.gpg
            echo "deb [signed-by=/usr/share/keyrings/falco-archive-keyring.gpg] https://download.falco.org/packages/deb stable main" \
                > /etc/apt/sources.list.d/falcosecurity.list
            retry 3 apt-get -qq update
            FALCO_FRONTEND=noninteractive FALCO_DRIVER_CHOICE=modern_ebpf retry 3 apt-get -qq install -y falco
            systemctl enable -q --now falco-modern-bpf.service 2>/dev/null || true
            ;;
        gvisor)
            if ! dpkg -s runsc &>/dev/null; then
                log "gVisor (runsc) for a RuntimeClass"
                retry 3 curl -fsSL https://gvisor.dev/archive.key | gpg --batch --yes --dearmor -o /usr/share/keyrings/gvisor-archive-keyring.gpg
                echo "deb [signed-by=/usr/share/keyrings/gvisor-archive-keyring.gpg] https://storage.googleapis.com/gvisor/releases release main" \
                    > /etc/apt/sources.list.d/gvisor.list
                retry 3 apt-get -qq update && retry 3 apt-get -qq install -y runsc
            fi
            # containerd: a runsc runtime next to runc (config v3 = containerd 2.x, else v2)
            c=/etc/containerd/config.toml
            if ! grep -q 'runtimes.runsc' $c; then
                if grep -q "io.containerd.cri.v1.runtime" $c; then
                    printf "\n[plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runsc]\n  runtime_type = 'io.containerd.runsc.v1'\n" >> $c
                else
                    printf '\n[plugins."io.containerd.grpc.v1.cri".containerd.runtimes.runsc]\n  runtime_type = "io.containerd.runsc.v1"\n' >> $c
                fi
                systemctl restart containerd
            fi
            ;;
        trivy)
            command -v trivy >/dev/null && continue
            log "Trivy (get.trivy.dev)"
            retry 3 curl -fsSL https://get.trivy.dev/deb/public.key | gpg --batch --yes --dearmor -o /usr/share/keyrings/trivy.gpg
            echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://get.trivy.dev/deb generic main" > /etc/apt/sources.list.d/trivy.list
            retry 3 apt-get -qq update && retry 3 apt-get -qq install -y trivy
            ;;
        kube-bench)
            command -v kube-bench >/dev/null && continue
            log "kube-bench $KUBE_BENCH_VERSION (.deb from the project's release)"
            retry 3 curl -fsSL -o /tmp/kube-bench.deb \
                "https://github.com/aquasecurity/kube-bench/releases/download/v$KUBE_BENCH_VERSION/kube-bench_${KUBE_BENCH_VERSION}_linux_amd64.deb"
            apt-get -qq install -y /tmp/kube-bench.deb
            ;;
        *) fail "unknown tool $t" ;;
    esac
done
log "tools: $TOOLS"
