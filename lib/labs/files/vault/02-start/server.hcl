# A practice server of your own, beside the cluster: one node, Shamir keys, no TLS, only on this machine.
#   mkdir -p data && vault server -config=server.hcl > server.log 2>&1 &
disable_mlock = true
api_addr      = "http://127.0.0.1:8300"
cluster_addr  = "http://127.0.0.1:8301"

storage "raft" {
  path    = "data"
  node_id = "practice"
}

listener "tcp" {
  address         = "127.0.0.1:8300"
  cluster_address = "127.0.0.1:8301"
  tls_disable     = true
}
