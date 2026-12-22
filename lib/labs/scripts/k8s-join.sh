# k8s-join.sh - join a worker: JOIN is the command from 'kubeadm token create --print-join-command'
if [[ -f /etc/kubernetes/kubelet.conf ]]; then log "joined already"; exit 0; fi
log "joining the cluster"
$JOIN --node-name "$(hostname -s)"
